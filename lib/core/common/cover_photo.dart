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
    this.shaded = false,
  });

  final CoverCurve curve;

  /// Gold strip in the middle. Use 0 to show only the photo.
  final double thickness;

  /// Part of the photo that is shown.
  final Alignment alignment;

  /// Navy shade at the bottom, so a white title can be read.
  final bool shaded;

  double get height => curve.lowest + thickness;

  static const _shade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00003756), Color(0x80003756)],
    stops: [.2, .75],
  );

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
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(gradient: shaded ? _shade : null),
                child: Image.asset(
                  AssetConst.cover,
                  fit: BoxFit.cover,
                  alignment: alignment,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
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

/// Cover photo at the top of a tab, with a white title.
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
        CoverPhoto(curve: curveOf(context), shaded: title != null),
        if (title != null)
          Positioned(
            left: 0,
            right: 0,
            top: topInset - 10,
            height: 108,
            child: Center(
              child: Text(
                title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.display.copyWith(
                  color: Colors.white,
                  shadows: const [
                    Shadow(color: Color(0x99003756), blurRadius: 10),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
