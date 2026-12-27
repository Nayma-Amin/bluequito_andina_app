import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/app_icon.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/auth/model/app_user.dart';

class AddressCard extends StatelessWidget {
  const AddressCard({super.key, required this.user, required this.onEdit});

  final AppUser user;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
      decoration: BoxDecoration(
        color: AppTheme.paleNavy,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppTheme.navy,
              shape: BoxShape.circle,
            ),
            child: const AppIcon(AssetConst.pin, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: user.hasAddress
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.street, style: AppTextStyles.label),
                      Text(user.city, style: AppTextStyles.bodyMedium),
                      Text('Ecuador', style: AppTextStyles.bodyMedium),
                    ],
                  )
                : Text(
                    'Agrega tu dirección de entrega',
                    style: AppTextStyles.label,
                  ),
          ),
          TextButton(
            onPressed: onEdit,
            child: Text(
              user.hasAddress ? 'Cambiar' : 'Agregar',
              style: AppTextStyles.link,
            ),
          ),
        ],
      ),
    );
  }
}
