import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/common/product_image.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/home/model/home_content.dart';

/// The active banner of the panel. The product stands on a light background,
/// so the dark ones are easy to see. The gold curve from the catalog separates
/// it from the mountains, behind the text.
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
                // Where the round light background starts, from the left.
                final lightLeft = constraints.maxWidth * .47;
                return Stack(
                  children: [
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: lightLeft + 60,
                      child: const _Mountains(),
                    ),
                    _circle(lightLeft - 8, const GoldFoil()),
                    _circle(lightLeft, const _Light()),
                    Positioned(
                      left: lightLeft + 18,
                      right: 8,
                      top: 10,
                      bottom: 14,
                      child: _Product(banner.product.image),
                    ),
                    Positioned(
                      left: 18,
                      top: 18,
                      bottom: 18,
                      width: lightLeft - 26,
                      child: _text(lightLeft - 26),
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

/// Darker on the left, where the text is.
class _Mountains extends StatelessWidget {
  const _Mountains();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.navy.withValues(alpha: .93),
            AppTheme.navy.withValues(alpha: .8),
            AppTheme.navy.withValues(alpha: .38),
          ],
          stops: const [0, .55, 1],
        ),
      ),
      child: Image.asset(
        AssetConst.cover,
        fit: BoxFit.cover,
        alignment: const Alignment(0, -.76),
        excludeFromSemantics: true,
      ),
    );
  }
}

/// White behind the product, and gold at the edges, where the page is white.
class _Light extends StatelessWidget {
  const _Light();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-.32, 0),
          radius: .57,
          colors: [Colors.white, AppTheme.paleGold, AppTheme.gold],
          stops: [.15, .7, 1],
        ),
      ),
    );
  }
}

/// The product, with a soft shadow on the floor.
class _Product extends StatelessWidget {
  const _Product(this.image);

  final String? image;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          width: 96,
          height: 10,
          margin: const EdgeInsets.only(bottom: 2),
          decoration: BoxDecoration(
            color: AppTheme.navy.withValues(alpha: .25),
            borderRadius: const BorderRadius.all(Radius.elliptical(48, 5)),
            boxShadow: [
              BoxShadow(
                color: AppTheme.navy.withValues(alpha: .5),
                blurRadius: 12,
                spreadRadius: 2,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        ProductImage(image, height: 160),
      ],
    );
  }
}
