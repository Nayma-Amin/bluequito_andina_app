import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/mountain_background.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';
import 'package:bluequito_andina_app/features/products/presentation/providers/products_provider.dart';
import 'package:bluequito_andina_app/features/products/presentation/widgets/category_layer.dart';

/// Screen 3. Every category is one layer of the mountain.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  static const _headerHeight = 96.0;
  static const _minLayerHeight = 116.0;

  /// The outline of a layer starts above its text.
  static const _ridgeHeight = 62.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const categories = ProductCategory.values;
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomSpace = BottomNavBar.spaceBelow(context);

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final top = topInset + _headerHeight;
          final layerHeight = math.max(
            _minLayerHeight,
            (constraints.maxHeight - top - _ridgeHeight / 2 - bottomSpace) /
                categories.length,
          );
          final height =
              top +
              _ridgeHeight / 2 +
              layerHeight * categories.length +
              bottomSpace;

          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: SizedBox(
              height: height,
              child: Stack(
                children: [
                  Positioned(
                    left: 22,
                    right: 22,
                    top: topInset + 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Categorías', style: AppTextStyles.display),
                        const SizedBox(height: 4),
                        Text(
                          'Elige una y explora',
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (final (i, category) in categories.indexed)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: top + i * layerHeight,
                      bottom: 0,
                      child: IgnorePointer(
                        child: MountainBackground(
                          layers: [
                            RidgeLayer(
                              top: 0,
                              amplitude: _ridgeHeight,
                              color: category.layerColor,
                              shape: category.shape,
                            ),
                          ],
                        ),
                      ),
                    ),
                  for (final (i, category) in categories.indexed)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: top + _ridgeHeight / 2 + i * layerHeight,
                      height: layerHeight,
                      child: CategoryLayer(
                        category: category,
                        count: ref.watch(categoryCountProvider(category)),
                        imageOnRight: i.isEven,
                        onTap: () =>
                            context.go(Routes.categoryProducts(category.name)),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
