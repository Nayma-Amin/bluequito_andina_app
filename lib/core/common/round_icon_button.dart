import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/app_icon.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.background = AppTheme.paleNavy,
    this.color = AppTheme.navy,
    this.size = 46,
    this.iconSize = 22,
  });

  final String icon;

  /// Read aloud by screen readers.
  final String label;
  final VoidCallback? onTap;
  final Color background;
  final Color color;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: AppIcon(icon, size: iconSize, color: color),
            ),
          ),
        ),
      ),
    );
  }
}
