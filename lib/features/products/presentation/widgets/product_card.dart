import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/mountain_background.dart';
import 'package:bluequito_andina_app/core/common/price_text.dart';
import 'package:bluequito_andina_app/core/common/product_image.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';

class ProductCard extends ConsumerWidget {
  const ProductCard({super.key, required this.product});

  final Product product;

  void _addToCart(WidgetRef ref) {
    ref.read(cartProvider.notifier).add(product);
    ToastManager.show('${product.name} está en tu carrito');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Material(
        color: product.tint,
        child: InkWell(
          onTap: () => context.push(Routes.productDetail(product.id)),
          child: MountainBackground(
            layers: const [
              RidgeLayer(
                top: 90,
                amplitude: 70,
                color: Color(0x55FFFFFF),
                shape: RidgeShape.hills,
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ProductImage(product.image, height: 150),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 8, 6, 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(19),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSmall,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: product.isAvailable
                                  ? PriceText(
                                      price: product.price,
                                      oldPrice: product.oldPrice,
                                      style: AppTextStyles.label,
                                    )
                                  : Text(
                                      'Agotado',
                                      style: AppTextStyles.bodySmall,
                                    ),
                            ),
                            if (product.isAvailable)
                              RoundIconButton(
                                icon: AssetConst.plus,
                                label: 'Agregar ${product.name} al carrito',
                                size: 36,
                                iconSize: 17,
                                background: AppTheme.yellow,
                                onTap: () => _addToCart(ref),
                              )
                            else
                              const SizedBox(height: 36),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
