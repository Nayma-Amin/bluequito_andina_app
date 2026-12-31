import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/common/product_image.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/home/model/banner_color.dart';
import 'package:bluequito_andina_app/features/home/model/home_content.dart';

/// A banner of the panel. The product stands on a light background, so the dark
/// ones are easy to see. The gold curve from the catalog separates it from the
/// mountains, behind the text. The panel's preview (BannerArt.tsx) has the same
/// sizes.
class OfferBanner extends StatelessWidget {
  const OfferBanner({super.key, required this.banner, required this.onTap});

  final HomeBanner banner;
  final VoidCallback onTap;

  static const double height = 190;
  static const Color _titleColor = Color(0xFFF0CE86);

  @override
  Widget build(BuildContext context) {
    final color = banner.color;
    final discount = banner.product.discount;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: GestureDetector(
        onTap: onTap,
        // Screen readers use the button
        excludeFromSemantics: true,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          child: ColoredBox(
            color: color.dark,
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
                        child: _Mountains(color),
                      ),
                      _circle(lightLeft - 8, const GoldFoil()),
                      _circle(lightLeft, _Light(color)),
                      Positioned(
                        left: lightLeft + 16,
                        right: 13,
                        top: 12,
                        bottom: 9,
                        child: _Product(banner.product.image),
                      ),
                      if (discount > 0)
                        Positioned(
                          right: 9,
                          top: 10,
                          child: _Discount(
                            percent: discount,
                            color: color.dark,
                          ),
                        ),
                      Positioned(
                        left: 18,
                        top: 18,
                        bottom: 17,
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
                        fontSize: 13,
                        height: 1.35,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                  ],
                  Text(
                    banner.title,
                    style: AppTextStyles.section.copyWith(
                      fontSize: 20,
                      height: 1.16,
                      color: _titleColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        PrimaryButton(
          label: banner.product.isOnOffer ? 'Ver oferta' : 'Ver producto',
          height: 42,
          foreground: banner.color.dark,
          onTap: onTap,
        ),
      ],
    );
  }
}

/// Darker on the left, where the text is.
class _Mountains extends StatelessWidget {
  const _Mountains(this.color);

  final BannerColor color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.dark.withValues(alpha: .94),
            color.dark.withValues(alpha: .8),
            color.dark.withValues(alpha: .35),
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

/// White behind the product, with color at the edges, where the page is white.
class _Light extends StatelessWidget {
  const _Light(this.color);

  final BannerColor color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-.32, 0),
          radius: .66,
          colors: [Colors.white, color.light, color.edge],
          stops: const [.136, .515, 1],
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
      children: [
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: 100,
            height: 9,
            decoration: BoxDecoration(
              color: AppTheme.navy.withValues(alpha: .2),
              borderRadius: const BorderRadius.all(Radius.elliptical(50, 4.5)),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.navy.withValues(alpha: .4),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ProductImage(image, height: 166),
        ),
      ],
    );
  }
}

/// How much less the product costs now.
class _Discount extends StatelessWidget {
  const _Discount({required this.percent, required this.color});

  final int percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .2),
            blurRadius: 7,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '-$percent%',
          style: AppTextStyles.label.copyWith(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
