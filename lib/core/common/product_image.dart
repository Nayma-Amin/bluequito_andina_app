import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/constants/api_urls.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Photo of a product. Its space stays empty while it loads, or without one.
class ProductImage extends StatelessWidget {
  const ProductImage(this.path, {super.key, required this.height});

  final String? path;
  final double height;

  @override
  Widget build(BuildContext context) {
    final path = this.path;
    if (path == null) return SizedBox(height: height);
    // TODO(orders): the sample orders still use photos inside the app.
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        height: height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      );
    }
    return Image.network(
      AppUrls.fileUrl(path),
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      gaplessPlayback: true,
      // Keeps in memory only the size that is shown
      cacheHeight: (height * MediaQuery.devicePixelRatioOf(context)).round(),
      frameBuilder: (_, child, frame, loadedAtOnce) => loadedAtOnce
          ? child
          : AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 200),
              child: child,
            ),
      errorBuilder: (_, _, _) => SizedBox(height: height),
    );
  }
}

/// Rounded tile with a small product image, used in lists.
class ProductThumb extends StatelessWidget {
  const ProductThumb({
    super.key,
    required this.path,
    this.size = 58,
    this.height,
    this.radius = 18,
  });

  final String? path;
  final double size;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final tileHeight = height ?? size;
    return Container(
      width: size,
      height: tileHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppTheme.paleNavy,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: ProductImage(path, height: tileHeight * .82),
    );
  }
}
