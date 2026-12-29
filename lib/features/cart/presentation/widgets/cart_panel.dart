import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/async_content.dart';
import 'package:bluequito_andina_app/core/common/loading_shape.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/common/status_message.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/cart/model/cart.dart';
import 'package:bluequito_andina_app/features/cart/presentation/open_checkout.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/cart/presentation/widgets/cart_item_tile.dart';

enum _Next { cart, checkout, products }

/// The cart, coming in from the right over the current screen. [message] is
/// shown above the products.
Future<void> showCartPanel(
  BuildContext context,
  WidgetRef ref, {
  String? message,
}) async {
  final next = await showGeneralDialog<_Next>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Cerrar el carrito',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (_, _, _) => _CartPanel(message: message),
    transitionBuilder: (_, animation, _, child) => SlideTransition(
      position: animation.drive(
        Tween(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
      ),
      child: child,
    ),
  );
  if (!context.mounted) return;
  // The cart screen shows again what changed
  if (next != _Next.cart) ref.read(cartProvider.notifier).noticesSeen();
  switch (next) {
    case _Next.cart:
      context.push(Routes.cart);
    case _Next.checkout:
      openCheckout(context, ref);
    case _Next.products:
      context.go(Routes.productList);
    case null:
      break;
  }
}

class _CartPanel extends ConsumerStatefulWidget {
  const _CartPanel({this.message});

  final String? message;

  @override
  ConsumerState<_CartPanel> createState() => _CartPanelState();
}

class _CartPanelState extends ConsumerState<_CartPanel> {
  @override
  void initState() {
    super.initState();
    ref.read(cartProvider.notifier).refresh();
  }

  void _close([_Next? next]) => Navigator.of(context).pop(next);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cartProvider);
    final units = state.value?.units ?? 0;
    return Align(
      alignment: Alignment.centerRight,
      child: SizedBox(
        width: math.min(MediaQuery.sizeOf(context).width * .88, 420),
        child: ClipRRect(
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(AppTheme.sheetRadius),
          ),
          child: Scaffold(
            body: Column(
              children: [
                SafeArea(
                  left: false,
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    child: Row(
                      children: [
                        RoundIconButton(
                          icon: AssetConst.close,
                          label: 'Cerrar el carrito',
                          size: 40,
                          iconSize: 20,
                          onTap: _close,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Tu carrito',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.section,
                          ),
                        ),
                        if (units > 0)
                          Text(
                            Formatters.items(units),
                            style: AppTextStyles.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: AsyncContent(
                    state: state,
                    onRetry: ref.read(cartProvider.notifier).retry,
                    loading: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                      children: const [
                        LoadingShape(height: 86),
                        SizedBox(height: 14),
                        LoadingShape(height: 86),
                      ],
                    ),
                    builder: (cart) => cart.items.isEmpty
                        ? StatusMessage(
                            title: 'Tu carrito está vacío',
                            message: 'Agrega productos y los verás aquí.',
                            actionLabel: 'Ver productos',
                            onAction: () => _close(_Next.products),
                          )
                        : _products(cart),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _products(Cart cart) {
    final notifier = ref.read(cartProvider.notifier);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            children: [
              if (widget.message case final message?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Text(
                    message,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppTheme.danger,
                    ),
                  ),
                ),
              for (final item in cart.items)
                CartItemTile(
                  key: ValueKey(item.product.id),
                  item: item,
                  isCompact: true,
                  onQuantity: (value) =>
                      notifier.setQuantity(item.product.id, value),
                  onRemove: () => notifier.remove(item.product.id),
                ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(
            16,
            14,
            16,
            math.max(20, MediaQuery.paddingOf(context).bottom + 8),
          ),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppTheme.outline)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Subtotal', style: AppTextStyles.bodyLarge),
                  Text(
                    Formatters.price(cart.subtotal),
                    style: AppTextStyles.labelLarge,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                label: 'Finalizar compra',
                height: 50,
                onTap: () {
                  if (checkCanBeBought(cart)) _close(_Next.checkout);
                },
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'Ver carrito',
                height: 50,
                background: AppTheme.paleNavy,
                onTap: () => _close(_Next.cart),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
