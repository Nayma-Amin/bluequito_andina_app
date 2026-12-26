import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/andes_photo.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';
import 'package:bluequito_andina_app/features/products/presentation/providers/products_provider.dart';
import 'package:bluequito_andina_app/features/products/presentation/widgets/category_card.dart';

/// Screen 3. Mountain photo on top and one card per category.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            SizedBox(
              height: topInset + 204,
              child: Stack(
                children: [
                  // Starts below the status bar so the title is over the sky.
                  Positioned.fill(
                    top: topInset + 24,
                    child: const AndesPhoto(
                      alignment: Alignment.topCenter,
                      fadeTop: .4,
                      fadeBottom: .2,
                    ),
                  ),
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
                          style: AppTextStyles.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                10,
                16,
                BottomNavBar.spaceBelow(context),
              ),
              child: Column(
                children: [
                  for (final category in ProductCategory.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CategoryCard(
                        category: category,
                        count: ref.watch(categoryCountProvider(category)),
                        onTap: () =>
                            context.go(Routes.categoryProducts(category.name)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
