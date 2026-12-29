import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/common/product_image.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/home/model/home_content.dart';

/// The active banner of the panel. The photo ends in the gold curve from the
/// catalog.
class OfferBanner extends StatelessWidget {
  const OfferBanner({super.key, required this.banner, required this.onTap});

  final HomeBanner banner;
  final VoidCallback onTap;

  static const double height = 184;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: ColoredBox(
          color: AppTheme.navy,
          child: SizedBox(
            height: height,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Where the round photo starts, from the left.
                final photoLeft = constraints.maxWidth * .47;
                return Stack(
                  children: [
                    _circle(photoLeft - 8, const GoldFoil()),
                    _circle(
                      photoLeft,
                      Image.asset(
                        AssetConst.cover,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -.5),
                        excludeFromSemantics: true,
                      ),
                    ),
                    Positioned(
                      left: photoLeft + 20,
                      right: 12,
                      top: 14,
                      child: Center(
                        child: ProductImage(banner.product.image, height: 156),
                      ),
                    ),
                    Positioned(
                      left: 18,
                      top: 18,
                      bottom: 18,
                      width: photoLeft - 26,
                      child: _text(photoLeft - 26),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _circle(double left, Widget child) {
    return Positioned(
      left: left,
      top: -70,
      width: 290,
      height: height + 140,
      child: ClipOval(child: child),
    );
  }

  Widget _text(double width) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            // Long texts use more lines, and then get smaller to fit
            child: SizedBox(
              width: width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (banner.subtitle.isNotEmpty) ...[
                    Text(
                      banner.subtitle,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                  ],
                  Text(
                    banner.title,
                    style: AppTextStyles.section.copyWith(color: AppTheme.gold),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        PrimaryButton(label: 'Ver oferta', height: 44, onTap: onTap),
      ],
    );
  }
}
