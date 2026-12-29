import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// White ribbon with the logo. It hangs from the top of the screen.
class LogoRibbon extends StatelessWidget {
  const LogoRibbon({super.key, this.width = 84});

  /// On the splash screen, and where Welcome starts from.
  static const splashWidth = 160.0;

  final double width;

  /// Height of the logo compared to its width.
  static const double _logoRatio = 1.0955;

  @override
  Widget build(BuildContext context) {
    // The logo stays below the status bar and the camera cutout.
    final topInset = MediaQuery.paddingOf(context).top;
    final logoWidth = width * .66;
    return SizedBox(
      width: width,
      child: CustomPaint(
        painter: const _RibbonPainter(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            width * .17,
            topInset + 6,
            width * .17,
            width * .26,
          ),
          child: SvgPicture.asset(
            AssetConst.appLogo,
            width: logoWidth,
            height: logoWidth * _logoRatio,
            semanticsLabel: 'andina',
          ),
        ),
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  const _RibbonPainter();

  /// White shape that ends in a point, [gap] above the bottom.
  Path _shape(Size size, double gap) {
    final bottom = size.height - gap;
    final sides = bottom - size.width * .16;
    return Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width, sides)
      ..lineTo(size.width / 2, bottom)
      ..lineTo(0, sides)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawShadow(_shape(size, 0), AppTheme.navy, 5, false);
    final paint = Paint()..isAntiAlias = true;
    canvas.drawPath(_shape(size, 0), paint..color = AppTheme.gold);
    canvas.drawPath(_shape(size, 3.5), paint..color = Colors.white);
  }

  @override
  bool shouldRepaint(_RibbonPainter oldDelegate) => false;
}
