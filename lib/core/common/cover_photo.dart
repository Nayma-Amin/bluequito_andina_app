import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/cover_curve.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';

/// Photo from the catalog cover, cut at the bottom by the gold curve.
class CoverPhoto extends StatelessWidget {
  const CoverPhoto({
    super.key,
    required this.curve,
    this.thickness = 12,
    this.alignment = const Alignment(0, -.67),
  });

  final CoverCurve curve;

  /// Gold strip in the middle. Use 0 to show only the photo.
  final double thickness;

  /// Part of the photo that is shown.
  final Alignment alignment;

  double get height => curve.lowest + thickness;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            bottom: thickness,
            child: ClipPath(
              clipper: _PhotoClipper(curve),
              child: Image.asset(
                AssetConst.cover,
                fit: BoxFit.cover,
                alignment: alignment,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
            ),
          ),
          if (thickness > 0)
            Positioned.fill(
              child: ClipPath(
                clipper: _RibbonClipper(curve, thickness),
                child: const GoldFoil(),
              ),
            ),
        ],
      ),
    );
  }
}

class _PhotoClipper extends CustomClipper<Path> {
  const _PhotoClipper(this.curve);

  final CoverCurve curve;

  @override
  Path getClip(Size size) => curve.above(size.width);

  @override
  bool shouldReclip(_PhotoClipper oldClipper) => oldClipper.curve != curve;
}

class _RibbonClipper extends CustomClipper<Path> {
  const _RibbonClipper(this.curve, this.thickness);

  final CoverCurve curve;
  final double thickness;

  @override
  Path getClip(Size size) => curve.ribbon(size.width, thickness);

  @override
  bool shouldReclip(_RibbonClipper oldClipper) =>
      oldClipper.curve != curve || oldClipper.thickness != thickness;
}

/// Gold texture from the catalog cover.
class GoldFoil extends StatelessWidget {
  const GoldFoil({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AssetConst.goldFoil,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    );
  }
}

/// Cover photo at the top of a tab, with the title over a white glow.
class CoverHeader extends StatelessWidget {
  const CoverHeader({super.key, this.title});

  final String? title;

  /// Same curve on every tab.
  static CoverCurve curveOf(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return CoverCurve(edge: topInset + 78, lowest: topInset + 122);
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        CoverPhoto(curve: curveOf(context)),
        if (title != null)
          Positioned(
            left: 0,
            right: 0,
            top: topInset - 10,
            height: 108,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.scale(
                  scaleX: 3.1,
                  child: const SizedBox.square(
                    dimension: 108,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [Color(0xF5FFFFFF), Color(0x00FFFFFF)],
                          stops: [.35, 1],
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  title!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.display,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
