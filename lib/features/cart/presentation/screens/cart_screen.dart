import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/mountain_background.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/auth/widgets/guest_prompt.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/cart/presentation/widgets/cart_item_tile.dart';
import 'package:bluequito_andina_app/features/cart/presentation/widgets/order_totals.dart';

/// Screen 6. Shopping cart.
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final notifier = ref.read(cartProvider.notifier);
    final bottomInset = math.max(
      20.0,
      MediaQuery.paddingOf(context).bottom + 8,
    );

    return Scaffold(
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: CustomAppBar(
              title: 'Tu carrito',
              trailing: items.isEmpty
                  ? null
                  : Text(
                      Formatters.items(items.units),
                      style: AppTextStyles.bodyMedium,
                    ),
            ),
          ),
          if (items.isEmpty)
            const Expanded(child: _EmptyCart())
          else ...[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
                children: [
                  for (final item in items)
                    CartItemTile(
                      key: ValueKey(item.product.id),
                      item: item,
                      onQuantity: (value) =>
                          notifier.setQuantity(item.product.id, value),
                      onRemove: () => notifier.remove(item.product.id),
                    ),
                ],
              ),
            ),
            MountainBackground(
              layers: const [
                RidgeLayer(
                  top: 0,
                  amplitude: 60,
                  color: AppTheme.gold,
                  shape: RidgeShape.hills,
                ),
                RidgeLayer(top: 24, amplitude: 56, color: AppTheme.navy),
              ],
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 88, 20, bottomInset),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: OrderTotals(items: items, color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    PrimaryButton(
                      label: 'Continuar',
                      onTap: () => ref.read(isGuestProvider)
                          ? showGuestSheet(
                              context,
                              title: 'Ingresa para pagar',
                              message: 'Tu carrito te espera.',
                              next: Routes.checkout,
                            )
                          : context.push(Routes.checkout),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return MountainBackground(
      layers: const [
        RidgeLayer(
          top: 300,
          amplitude: 140,
          color: AppTheme.ridgeMist,
          shape: RidgeShape.peaks,
        ),
        RidgeLayer(
          top: 390,
          amplitude: 110,
          color: AppTheme.navy,
          shape: RidgeShape.hills,
        ),
      ],
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(40, 70, 40, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Tu carrito está vacío',
                textAlign: TextAlign.center,
                style: AppTextStyles.title,
              ),
              const SizedBox(height: 8),
              Text(
                'Agrega productos y los verás aquí.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Ver productos',
                onTap: () => context.go(Routes.productList),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
