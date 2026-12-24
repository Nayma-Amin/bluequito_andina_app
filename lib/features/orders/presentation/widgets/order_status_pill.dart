import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';

class OrderStatusPill extends StatelessWidget {
  const OrderStatusPill({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: status == OrderStatus.delivered
            ? AppTheme.aqua
            : AppTheme.yellow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(status.label, style: AppTextStyles.labelSmall),
    );
  }
}
