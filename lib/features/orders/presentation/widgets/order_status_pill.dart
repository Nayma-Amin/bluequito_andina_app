import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';

class OrderStatusPill extends StatelessWidget {
  const OrderStatusPill({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final (label, background, color) = order.isCancelled
        ? ('Cancelado', AppTheme.dangerSoft, AppTheme.danger)
        : order.status == OrderStatus.delivered
        ? (order.status.label, AppTheme.paleNavy, AppTheme.navy)
        : (order.status.label, AppTheme.gold, AppTheme.navy);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(color: color),
      ),
    );
  }
}
