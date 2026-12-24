import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';

/// Price, with the old price struck through when there is an offer.
class PriceText extends StatelessWidget {
  const PriceText({super.key, required this.price, this.oldPrice, this.style});

  final double price;
  final double? oldPrice;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          if (oldPrice != null)
            TextSpan(
              text: '${Formatters.price(oldPrice!)} ',
              style: AppTextStyles.bodySmall.copyWith(
                decoration: TextDecoration.lineThrough,
                decorationColor: AppTheme.textSecondary,
              ),
            ),
          TextSpan(
            text: Formatters.price(price),
            style: style ?? AppTextStyles.labelLarge,
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
