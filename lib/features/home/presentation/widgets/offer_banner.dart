import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/andes_photo.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/common/product_image.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';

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
                child: const Stack(
                  fit: StackFit.expand,
                  children: [
                    AndesPhoto(alignment: Alignment(0, .1), fadeTop: 0),
                    // Keeps the text readable over the photo.
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xF2FFFFFF), Color(0x00FFFFFF)],
                          stops: [.3, .72],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Positioned(
              right: 22,
              top: 6,
              child: ProductImage(AssetConst.heartSupport, height: 214),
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
                        '20% menos\nen Corazón\nSaludable',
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
