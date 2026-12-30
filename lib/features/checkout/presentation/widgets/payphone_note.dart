import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/app_icon.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';

/// Says where the card is typed.
class PayphoneNote extends StatelessWidget {
  const PayphoneNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppIcon(AssetConst.shield),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Al tocar "Pagar" se abre la página segura de Payphone. Ahí '
            'escribes tu tarjeta. andina no la ve ni la guarda.',
            style: AppTextStyles.bodyMedium,
          ),
        ),
      ],
    );
  }
}
