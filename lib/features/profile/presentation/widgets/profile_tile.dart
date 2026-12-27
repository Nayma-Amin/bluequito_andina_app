import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/app_icon.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

class ProfileTile extends StatelessWidget {
  const ProfileTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.value,
    this.onChanged,
    this.isDanger = false,
  });

  final String icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  /// When set, the tile shows a switch instead of an arrow.
  final bool? value;
  final ValueChanged<bool>? onChanged;

  /// Shown in red, for deleting the account.
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final isOn = value;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: isOn == null ? onTap : () => onChanged?.call(!isOn),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isDanger ? AppTheme.dangerSoft : AppTheme.paleNavy,
                shape: BoxShape.circle,
              ),
              child: AppIcon(
                icon,
                color: isDanger ? AppTheme.danger : AppTheme.navy,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.label.copyWith(
                      color: isDanger ? AppTheme.danger : null,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall,
                    ),
                ],
              ),
            ),
            if (isOn != null)
              Switch(
                value: isOn,
                onChanged: onChanged,
                activeTrackColor: AppTheme.navy,
                activeThumbColor: AppTheme.gold,
                inactiveTrackColor: AppTheme.switchOff,
                inactiveThumbColor: Colors.white,
                trackOutlineColor: const WidgetStatePropertyAll(
                  Colors.transparent,
                ),
              )
            else if (subtitle != null)
              const AppIcon(
                AssetConst.next,
                size: 18,
                color: AppTheme.textSecondary,
              ),
          ],
        ),
      ),
    );
  }
}
