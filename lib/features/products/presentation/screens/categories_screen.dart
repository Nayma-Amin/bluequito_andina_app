import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';
import 'package:bluequito_andina_app/features/products/presentation/providers/products_provider.dart';
import 'package:bluequito_andina_app/features/products/presentation/widgets/category_card.dart';

/// Screen 3. Cover photo on top and one card per category.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            const CoverHeader(title: 'Categorías'),
            Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                14,
                18,
                BottomNavBar.spaceBelow(context),
              ),
              child: Column(
                children: [
                  for (final category in ProductCategory.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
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
