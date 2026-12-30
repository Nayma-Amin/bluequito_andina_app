import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/product_image.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Small photos of a product. Tapping one opens it above.
class PhotoThumbs extends StatelessWidget {
  const PhotoThumbs({
    super.key,
    required this.images,
    required this.current,
    required this.onTap,
  });

  final List<String> images;

  /// The one that is open.
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 2),
      child: Row(
        children: [
          for (final (i, image) in images.indexed)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _Thumb(
                image: image,
                label: 'Foto ${i + 1} de ${images.length}',
                isOpen: i == current,
                onTap: () => onTap(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.image,
    required this.label,
    required this.isOpen,
    required this.onTap,
  });

  final String image;
  final String label;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isOpen,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            border: Border.all(
              color: isOpen ? AppTheme.gold : AppTheme.outline,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: ProductThumb(path: image, size: 56, height: 64, radius: 11),
        ),
      ),
    );
  }
}
