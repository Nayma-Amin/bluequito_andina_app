import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// The discount of a product on offer, e.g. "-20%".
class DiscountBadge extends StatelessWidget {
  const DiscountBadge({super.key, required this.percent, this.fontSize = 13});

  final int percent;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.gold,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        '-$percent%',
        maxLines: 1,
        style: AppTextStyles.label.copyWith(fontSize: fontSize),
      ),
    );
  }
}
