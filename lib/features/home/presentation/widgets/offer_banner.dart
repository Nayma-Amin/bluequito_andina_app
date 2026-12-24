import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/mountain_background.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/common/product_image.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Offer of the week. The product stands out of the top of the card.
// TODO(api): text, picture and link come from the admin panel.
class OfferBanner extends StatelessWidget {
  const OfferBanner({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: SizedBox(
        height: 236,
        child: Stack(
          children: [
            Positioned.fill(
              top: 22,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: const MountainBackground(
                  sky: AppTheme.teal,
                  layers: [
                    RidgeLayer(
                      top: 60,
                      amplitude: 110,
                      color: Color(0xFF31C1D2),
                    ),
                    RidgeLayer(
                      top: 110,
                      amplitude: 90,
                      color: AppTheme.deepTeal,
                      shape: RidgeShape.hills,
                    ),
                    RidgeLayer(
                      top: 150,
                      amplitude: 70,
                      color: AppTheme.navy,
                      shape: RidgeShape.foothills,
                    ),
                  ],
                ),
              ),
            ),
            const Positioned(
              right: 14,
              top: 0,
              child: ProductImage(
                AssetConst.superEnergia,
                height: 222,
                angle: 5,
              ),
            ),
            Positioned(
              left: 22,
              top: 46,
              bottom: 20,
              right: 170,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Oferta de la semana', style: AppTextStyles.labelSmall),
                  const SizedBox(height: 4),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topLeft,
                      child: Text(
                        '20% menos\nen energía',
                        style: AppTextStyles.headline,
                      ),
                    ),
                  ),
                  PrimaryButton(label: 'Ver oferta', height: 48, onTap: onTap),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
