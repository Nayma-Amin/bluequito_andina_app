import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Product cut-out with a soft shadow on the ground.
class ProductImage extends StatelessWidget {
  const ProductImage(this.path, {super.key, required this.height, this.angle = 0});

  final String path;
  final double height;

  /// Tilt in degrees.
  final double angle;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      path,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    return Transform.rotate(angle: angle * 3.1415927 / 180, child: image);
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

  final String path;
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
