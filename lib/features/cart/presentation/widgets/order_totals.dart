import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/cart/model/cart.dart';

/// Subtotal, delivery and total. Used in the cart and at checkout.
class OrderTotals extends StatelessWidget {
  const OrderTotals({
    super.key,
    required this.cart,
    this.color = AppTheme.navy,
  });

  final Cart cart;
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
        _row('Subtotal', cart.subtotal, AppTextStyles.bodyLarge),
        _row('Envío', cart.deliveryCost, AppTextStyles.bodyLarge),
        _row('Total', cart.total, AppTextStyles.title),
      ],
    );
  }
}
