import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
    return Material(
      color: AppTheme.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: const BorderSide(color: AppTheme.outline, width: 1.4),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.productDetail(product.id)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 18, 10, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(child: ProductImage(product.image, height: 150)),
              const SizedBox(height: 14),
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
                        : Text('Agotado', style: AppTextStyles.bodySmall),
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
      ),
    );
  }
}
