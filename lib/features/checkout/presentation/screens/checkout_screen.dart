import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/auth/widgets/guest_prompt.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';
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
    final items = ref.watch(cartProvider);
    final user = ref.watch(authProvider);
    // The login can end while this screen is open.
    if (user == null) return const _LoginAgain();

    final bottomInset = math.max(
      20.0,
      MediaQuery.paddingOf(context).bottom + 8,
    );

    return Scaffold(
      body: Column(
        children: [
          const SafeArea(
            bottom: false,
            child: CustomAppBar(title: 'Finalizar compra'),
          ),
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
                OrderTotals(items: items),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, bottomInset),
            child: PrimaryButton(
              label: 'Pagar ${Formatters.price(items.total)}',
              // TODO(payment): charge the card first. For now it opens a
              // sample order.
              onTap: () => context.go(Routes.orderStatus('1042')),
            ),
          ),
        ],
      ),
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
