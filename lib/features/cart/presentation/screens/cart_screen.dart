import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/async_content.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/loading_shape.dart';
import 'package:bluequito_andina_app/core/common/mountain_background.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/cart/model/cart.dart';
import 'package:bluequito_andina_app/features/cart/presentation/open_checkout.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/cart/presentation/widgets/cart_item_tile.dart';
import 'package:bluequito_andina_app/features/cart/presentation/widgets/order_totals.dart';

/// Screen 6. Shopping cart.
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  late CartNotifier _notifier;

  @override
  void initState() {
    super.initState();
    ref.read(cartProvider.notifier).refresh();
  }

  @override
  void dispose() {
    // After this screen closes, because other screens show the cart too
    Future(_notifier.noticesSeen);
    super.dispose();
  }

  void _continue(Cart cart) {
    if (checkCanBeBought(cart)) openCheckout(context, ref);
  }

  @override
  Widget build(BuildContext context) {
    _notifier = ref.watch(cartProvider.notifier);
    final state = ref.watch(cartProvider);
    final units = state.value?.units ?? 0;

    return Scaffold(
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: CustomAppBar(
              title: 'Tu carrito',
              trailing: units == 0
                  ? null
                  : Text(
                      Formatters.items(units),
                      style: AppTextStyles.bodyMedium,
                    ),
            ),
          ),
          Expanded(
            child: AsyncContent(
              state: state,
              onRetry: _notifier.retry,
              loading: const _Loading(),
              builder: (cart) =>
                  cart.items.isEmpty ? const _EmptyCart() : _products(cart),
            ),
          ),
        ],
      ),
    );
  }

  Widget _products(Cart cart) {
    final bottomInset = math.max(
      20.0,
      MediaQuery.paddingOf(context).bottom + 8,
    );
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
            children: [
              for (final item in cart.items)
                CartItemTile(
                  key: ValueKey(item.product.id),
                  item: item,
                  onQuantity: (value) =>
                      _notifier.setQuantity(item.product.id, value),
                  onRemove: () => _notifier.remove(item.product.id),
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
                  child: OrderTotals(cart: cart, color: Colors.white),
                ),
                const SizedBox(height: 6),
                PrimaryButton(label: 'Continuar', onTap: () => _continue(cart)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
      children: const [
        LoadingShape(height: 116),
        SizedBox(height: 14),
        LoadingShape(height: 116),
      ],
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
