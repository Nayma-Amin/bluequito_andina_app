import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/async_content.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/loading_shape.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/auth/model/app_user.dart';
import 'package:bluequito_andina_app/features/auth/widgets/guest_prompt.dart';
import 'package:bluequito_andina_app/features/cart/model/cart.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/cart/presentation/widgets/order_totals.dart';
import 'package:bluequito_andina_app/features/checkout/presentation/widgets/address_card.dart';
import 'package:bluequito_andina_app/features/checkout/presentation/widgets/card_fields.dart';
import 'package:bluequito_andina_app/features/checkout/presentation/widgets/payment_card.dart';
import 'package:bluequito_andina_app/features/profile/presentation/widgets/edit_sheet.dart';

/// Screen 7. Checkout.
class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    // The login can end while this screen is open.
    if (user == null) return const _LoginAgain();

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
              loading: ListView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
                children: const [
                  LoadingShape(height: 90),
                  SizedBox(height: 24),
                  LoadingShape(height: 200),
                ],
              ),
              builder: (cart) => _Payment(user: user, cart: cart),
            ),
          ),
        ],
      ),
    );
  }
}

class _Payment extends ConsumerWidget {
  const _Payment({required this.user, required this.cart});

  final AppUser user;
  final Cart cart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bottomInset = math.max(
      20.0,
      MediaQuery.paddingOf(context).bottom + 8,
    );
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
            children: [
              Text('Entrega', style: AppTextStyles.section),
              const SizedBox(height: 10),
              AddressCard(
                user: user,
                onEdit: () => showAddressSheet(context, ref),
              ),
              const SizedBox(height: 24),
              Text('Pago con tarjeta', style: AppTextStyles.section),
              const SizedBox(height: 10),
              PaymentCard(holder: user.name),
              const SizedBox(height: 16),
              const CardFields(),
              const SizedBox(height: 20),
              OrderTotals(cart: cart),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, bottomInset),
          child: PrimaryButton(
            label: 'Pagar ${Formatters.price(cart.total)}',
            // TODO(payment): charge the card first. For now it opens a
            // sample order.
            onTap: cart.canBeBought
                ? () => context.go(Routes.orderStatus('1042'))
                : null,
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
