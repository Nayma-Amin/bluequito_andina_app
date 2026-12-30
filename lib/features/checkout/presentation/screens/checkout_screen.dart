import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/async_content.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/loading_shape.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/auth/model/app_user.dart';
import 'package:bluequito_andina_app/features/auth/widgets/guest_prompt.dart';
import 'package:bluequito_andina_app/features/cart/model/cart.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/cart/presentation/widgets/order_totals.dart';
import 'package:bluequito_andina_app/features/checkout/model/test_card.dart';
import 'package:bluequito_andina_app/features/checkout/presentation/payment_page.dart';
import 'package:bluequito_andina_app/features/checkout/presentation/providers/checkout_provider.dart';
import 'package:bluequito_andina_app/features/checkout/presentation/widgets/address_card.dart';
import 'package:bluequito_andina_app/features/checkout/presentation/widgets/card_fields.dart';
import 'package:bluequito_andina_app/features/checkout/presentation/widgets/payment_card.dart';
import 'package:bluequito_andina_app/features/checkout/presentation/widgets/payphone_note.dart';
import 'package:bluequito_andina_app/features/profile/presentation/widgets/edit_sheet.dart';

/// Screen 7. Checkout.
class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    // The login can end while this screen is open.
    if (user == null) return const _LoginAgain();

    final loading = ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
      children: const [
        LoadingShape(height: 90),
        SizedBox(height: 24),
        LoadingShape(height: 200),
      ],
    );

    return Scaffold(
      body: Column(
        children: [
          const SafeArea(
            bottom: false,
            child: CustomAppBar(title: 'Finalizar compra'),
          ),
          Expanded(
            // After logging in here, the carts are still being joined
            child: AsyncContent(
              state: ref.watch(cartProvider),
              onRetry: ref.read(cartProvider.notifier).retry,
              loading: loading,
              builder: (cart) => AsyncContent(
                state: ref.watch(isTestPaymentProvider),
                onRetry: () => ref.invalidate(isTestPaymentProvider),
                loading: loading,
                builder: (isTest) =>
                    _Payment(user: user, cart: cart, isTest: isTest),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Payment extends ConsumerStatefulWidget {
  const _Payment({
    required this.user,
    required this.cart,
    required this.isTest,
  });

  final AppUser user;
  final Cart cart;

  /// Without Payphone, the card is typed here and nothing is charged.
  final bool isTest;

  @override
  ConsumerState<_Payment> createState() => _PaymentState();
}

class _PaymentState extends ConsumerState<_Payment> {
  final _cardKey = GlobalKey<CardFieldsState>();
  late final AppLifecycleListener _lifecycle;
  bool _isPaying = false;
  String? _error;

  /// Payphone's page, while they are paying there.
  Uri? _page;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(checkoutProvider).checkNow(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<int> _payAndClosePage(
    Checkout checkout, {
    required bool isApproved,
  }) async {
    final isTest = widget.isTest;
    try {
      return await checkout.pay(
        total: widget.cart.total,
        approved: isApproved,
        openPage: _openPage,
      );
    } finally {
      if (!isTest) await PaymentPage.close();
    }
  }

  Future<bool> _openPage(Uri page) async {
    final isOpen = await PaymentPage.open(page);
    if (isOpen && mounted) setState(() => _page = page);
    return isOpen;
  }

  Future<void> _cancel() async {
    try {
      await ref.read(checkoutProvider).cancel();
    } on ApiException catch (error) {
      ToastManager.show(error.message);
    }
  }

  Future<void> _pay() async {
    if (_isPaying) return;
    FocusScope.of(context).unfocus();
    if (!widget.user.hasAddress) {
      showAddressSheet(context, ref);
      return;
    }
    final card = _cardKey.currentState?.check();
    if (widget.isTest && card == null) return;

    final cartNotifier = ref.read(cartProvider.notifier);
    final checkout = ref.read(checkoutProvider);
    setState(() {
      _isPaying = true;
      _error = null;
    });
    final int number;
    try {
      number = await _payAndClosePage(
        checkout,
        isApproved: card == TestCard.approved,
      );
    } on NotPaidException catch (error) {
      _stop(error.message);
      return;
    } on ApiException catch (error) {
      _showProblem(error, isUnanswered: checkout.hasUnanswered);
      return;
    }

    if (mounted) {
      context.go(Routes.orderStatus('$number'));
    } else {
      ToastManager.show('Tu pago fue aprobado. Pedido #$number');
    }
    cartNotifier.bought();
  }

  void _showProblem(ApiException error, {required bool isUnanswered}) {
    switch (error.code) {
      case 'ADDRESS_MISSING':
        _stop(null);
        if (mounted) showAddressSheet(context, ref);
      case 'PRICE_CHANGED' || 'OUT_OF_STOCK' || 'CART_EMPTY':
        _stop(null);
        ToastManager.show(error.message);
        if (mounted) _returnToCart();
      default:
        _stop(
          isUnanswered
              ? '${error.message} Antes de cobrar, revisaremos si tu pago '
                    'ya se hizo.'
              : error.message,
        );
    }
  }

  /// The cart says which product or price changed.
  void _returnToCart() {
    ref.read(cartProvider.notifier).refresh();
    final isBehind = GoRouter.of(context)
        .routerDelegate
        .currentConfiguration
        .matches
        .any((match) => match.matchedLocation == Routes.cart);
    if (isBehind) {
      context.pop();
    } else {
      context.pushReplacement(Routes.cart);
    }
  }

  void _stop(String? message) {
    if (!mounted) return;
    setState(() {
      _isPaying = false;
      _page = null;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;
    final bottomInset = math.max(
      20.0,
      MediaQuery.paddingOf(context).bottom + 8,
    );
    return Column(
      children: [
        Expanded(
          // Not a lazy list: the card fields keep their text when scrolling
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Entrega', style: AppTextStyles.section),
                const SizedBox(height: 10),
                AddressCard(
                  user: widget.user,
                  onEdit: () => showAddressSheet(context, ref),
                ),
                const SizedBox(height: 24),
                Text('Pago con tarjeta', style: AppTextStyles.section),
                const SizedBox(height: 10),
                PaymentCard(holder: widget.user.name),
                const SizedBox(height: 16),
                if (widget.isTest)
                  CardFields(key: _cardKey)
                else
                  const PayphoneNote(),
                const SizedBox(height: 20),
                OrderTotals(cart: cart),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, bottomInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error case final error?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      error,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppTheme.danger,
                      ),
                    ),
                  ),
                ),
              if (_page case final page?) ...[
                Text(
                  'Termina tu pago en la página de Payphone.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.label,
                ),
                const SizedBox(height: 10),
                PrimaryButton(
                  label: 'Volver a la página de pago',
                  onTap: () => PaymentPage.open(page),
                ),
                TextButton(
                  onPressed: _cancel,
                  child: Text('Cancelar el pago', style: AppTextStyles.link),
                ),
              ] else
                PrimaryButton(
                  label: 'Pagar ${Formatters.price(cart.total)}',
                  isLoading: _isPaying,
                  onTap: cart.canBeBought ? _pay : null,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoginAgain extends StatelessWidget {
  const _LoginAgain();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            CustomAppBar(title: 'Finalizar compra'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(26, 40, 26, 24),
                child: GuestPrompt(
                  title: 'Ingresa para pagar',
                  message: 'Tu carrito te espera.',
                  next: Routes.checkout,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
