import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/app_icon.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.background = AppTheme.gold,
    this.foreground = AppTheme.navy,
    this.height = 56,
    this.isLoading = false,
  });

  final String label;

  /// `null` shows the button as disabled.
  final VoidCallback? onTap;
  final String? icon;
  final Color background;
  final Color foreground;
  final double height;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null || isLoading;
    final textColor = enabled ? foreground : AppTheme.textSecondary;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: enabled ? background : AppTheme.inputFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isLoading ? null : onTap,
          child: Container(
            height: height,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: isLoading
                ? SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.6,
                      color: foreground,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        AppIcon(icon!, color: textColor),
                        const SizedBox(width: 10),
                      ],
                      Flexible(
                        // With large text, the whole label still fits
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            maxLines: 1,
                            style: AppTextStyles.labelLarge.copyWith(
                              color: textColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
