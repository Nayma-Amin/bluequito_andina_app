import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';

/// Subtotal, delivery and total. Used in the cart and at checkout.
class OrderTotals extends StatelessWidget {
  const OrderTotals({
    super.key,
    required this.items,
    this.color = AppTheme.navy,
  });

  final List<CartItem> items;
  final Color color;

  Widget _row(String label, double value, TextStyle style) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style.copyWith(color: color)),
          Text(Formatters.price(value), style: style.copyWith(color: color)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _row('Subtotal', items.subtotal, AppTextStyles.bodyLarge),
        _row('Envío', deliveryCost, AppTextStyles.bodyLarge),
        _row('Total', items.total, AppTextStyles.title),
      ],
    );
  }
}
