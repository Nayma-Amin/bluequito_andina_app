import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/discount_badge.dart';
import 'package:bluequito_andina_app/core/common/price_text.dart';
import 'package:bluequito_andina_app/core/common/product_image.dart';
import 'package:bluequito_andina_app/core/common/quantity_stepper.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';

class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.item,
    required this.onQuantity,
    required this.onRemove,
    this.isCompact = false,
  });

  final CartItem item;
  final ValueChanged<int> onQuantity;
  final VoidCallback onRemove;

  /// A smaller photo, for a narrow space.
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    final oldPrice = product.oldPrice;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Stack(
            children: [
              ProductThumb(
                path: product.image,
                size: isCompact ? 74 : 102,
                height: isCompact ? 86 : 116,
              ),
              if (product.isOnOffer)
                Positioned(
                  right: 5,
                  top: 5,
                  child: DiscountBadge(
                    percent: product.discount,
                    fontSize: isCompact ? 11 : 12,
                  ),
                ),
            ],
          ),
          SizedBox(width: isCompact ? 10 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label,
                      ),
                    ),
                    RoundIconButton(
                      icon: AssetConst.trash,
                      label: 'Quitar ${product.name}',
                      size: 40,
                      iconSize: 20,
                      background: Colors.transparent,
                      color: AppTheme.textSecondary,
                      onTap: onRemove,
                    ),
                  ],
                ),
                Text(product.presentation, style: AppTextStyles.bodySmall),
                if (item.isAvailable) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      QuantityStepper(
                        quantity: item.quantity,
                        max: product.stock,
                        compact: true,
                        onChanged: onQuantity,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: PriceText(
                              price: item.total,
                              oldPrice: oldPrice == null
                                  ? null
                                  : oldPrice * item.quantity,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                for (final notice in item.notices)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      notice,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppTheme.danger,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
