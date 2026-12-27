import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';

/// Slanted price label from the catalog. Shows the product [code] in gold
/// when it is given.
class PriceTag extends StatelessWidget {
  const PriceTag({
    super.key,
    required this.price,
    this.code,
    this.fontSize = 14,
  });

  final double price;
  final String? code;
  final double fontSize;

  static const _slant = -.47;

  Widget _part(String text, {required Color background, required Color color}) {
    return ColoredBox(
      color: background,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: fontSize * .9,
          vertical: fontSize * .3,
        ),
        // Undoes the slant, so only the label is slanted and not the text.
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.skewX(-_slant),
          child: Text(
            text,
            maxLines: 1,
            style: AppTextStyles.label.copyWith(
              fontSize: fontSize,
              height: 1.3,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Room for the slanted sides.
      padding: EdgeInsets.symmetric(horizontal: fontSize * .45),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.skewX(_slant),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (code != null)
              _part(
                code!,
                background: AppTheme.gold,
                color: AppTheme.navy,
              ),
            _part(
              Formatters.price(price),
              background: AppTheme.navy,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
