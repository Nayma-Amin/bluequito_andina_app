import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Real photo of the Andes (Quilotoa, Ecuador), used behind headers.
///
/// It fades into the white background at the top, so dark text stays easy to
/// read, and also at the bottom when [fadeBottom] is set.
class AndesPhoto extends StatelessWidget {
  const AndesPhoto({
    super.key,
    this.alignment = Alignment.center,
    this.fadeTop = .5,
    this.fadeBottom = 0,
  });

  /// Size of the picture in pixels.
  static const Size imageSize = Size(2000, 1333);

  final Alignment alignment;

  /// Part of the height covered by each fade, from 0 to 1.
  final double fadeTop;
  final double fadeBottom;

  static const _clear = Color(0x00FFFFFF);

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          AssetConst.andes,
          fit: BoxFit.cover,
          alignment: alignment,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
        if (fadeTop > 0) _fade(Alignment.topCenter, fadeTop),
        if (fadeBottom > 0) _fade(Alignment.bottomCenter, fadeBottom),
      ],
    );
  }

  Widget _fade(Alignment edge, double size) {
    return Align(
      alignment: edge,
      child: FractionallySizedBox(
        widthFactor: 1,
        heightFactor: size,
        // Goes 1 px past the edge, so the photo never shows as a thin line.
        child: Transform.translate(
          offset: Offset(0, edge.y),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: edge,
                end: -edge,
                colors: const [AppTheme.background, _clear],
                stops: const [.03, 1],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
