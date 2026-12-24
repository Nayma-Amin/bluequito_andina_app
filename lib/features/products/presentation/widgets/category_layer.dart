import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/product_image.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';

/// Name, product count and picture on top of one mountain layer.
class CategoryLayer extends StatelessWidget {
  const CategoryLayer({
    super.key,
    required this.category,
    required this.count,
    required this.imageOnRight,
    required this.onTap,
  });

  final ProductCategory category;
  final int count;

  /// Pictures alternate between two positions so they don't stack up.
  final bool imageOnRight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.only(left: 26, right: imageOnRight ? 36 : 96),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.label,
                      style: AppTextStyles.headline.copyWith(
                        color: category.textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Formatters.products(count),
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: category.textColor,
                      ),
                    ),
                  ],
                ),
              ),
              ProductImage(
                category.image,
                height: 98,
                angle: imageOnRight ? 6 : -5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
