import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';

/// "Líder en productos naturales, Desde 1994", placed as the title on the cover
/// of the catalog.
class CatalogTitle extends StatelessWidget {
  const CatalogTitle({super.key});

  /// Height of the title compared to its width.
  static const _ratio = 89.85 / 216.83;

  @override
  Widget build(BuildContext context) {
    final width = math.min(300.0, MediaQuery.sizeOf(context).width * .72);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // White glow behind the letters, so they can be read on the photo.
        Positioned.fill(
          left: -10,
          top: -10,
          right: -10,
          bottom: -10,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: 20,
              sigmaY: 20,
              tileMode: TileMode.decal,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(45),
              ),
            ),
          ),
        ),
        SvgPicture.asset(
          AssetConst.appTitle,
          width: width,
          height: width * _ratio,
          semanticsLabel: 'Líder en productos naturales, desde 1994',
        ),
      ],
    );
  }
}
