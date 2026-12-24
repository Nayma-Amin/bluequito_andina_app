import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/product_image.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';
import 'package:bluequito_andina_app/features/orders/presentation/widgets/order_status_pill.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120C2D69),
            offset: Offset(0, 6),
            blurRadius: 20,
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pedido #${order.id}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelLarge,
                      ),
                    ),
                    OrderStatusPill(status: order.status),
                  ],
                ),
                Text(
                  Formatters.date(order.date),
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: OrderThumbs(items: order.items)),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          Formatters.items(order.items.units),
                          style: AppTextStyles.bodySmall,
                        ),
                        Text(
                          Formatters.price(order.items.total),
                          style: AppTextStyles.labelLarge,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Up to three product pictures, plus how many more there are.
class OrderThumbs extends StatelessWidget {
  const OrderThumbs({super.key, required this.items});

  final List<CartItem> items;

  static const _max = 3;

  @override
  Widget build(BuildContext context) {
    final extra = items.length - _max;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          for (final item in items.take(_max))
            Padding(
              padding: const EdgeInsets.only(right: 7),
              child: ProductThumb(
                path: item.product.image,
                tint: item.product.tint,
              ),
            ),
          if (extra > 0) Text('+$extra', style: AppTextStyles.label),
        ],
      ),
    );
  }
}
