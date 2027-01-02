import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/async_content.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/common/loading_shape.dart';
import 'package:bluequito_andina_app/core/common/pull_to_refresh.dart';
import 'package:bluequito_andina_app/core/common/refresh_on_return.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/products/presentation/providers/products_provider.dart';
import 'package:bluequito_andina_app/features/products/presentation/widgets/category_card.dart';

/// Screen 3. Cover photo on top and one card per category.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  @override
  void initState() {
    super.initState();
    refreshOnOpen(ref, categoriesProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshOnReturn(
        onReturn: () => refreshOnReturn(ref, categoriesProvider),
        child: PullToRefresh(
          edgeOffset: MediaQuery.paddingOf(context).top,
          onRefresh: () => ref.refresh(categoriesProvider.future),
          child: SingleChildScrollView(
            physics: PullToRefresh.physics,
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
                  child: AsyncContent(
                    state: ref.watch(categoriesProvider),
                    onRetry: () => ref.invalidate(categoriesProvider),
                    loading: Column(
                      children: [
                        for (var i = 0; i < 5; i++)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 10),
                            child: LoadingShape(height: CategoryCard.height),
                          ),
                      ],
                    ),
                    builder: (categories) => Column(
                      children: [
                        for (final category in categories)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: CategoryCard(
                              category: category,
                              onTap: () => context.go(
                                Routes.categoryProducts(category.id),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
