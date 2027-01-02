import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/common/async_content.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/common/pull_to_refresh.dart';
import 'package:bluequito_andina_app/core/common/refresh_on_return.dart';
import 'package:bluequito_andina_app/core/common/search_field.dart';
import 'package:bluequito_andina_app/core/common/status_message.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/products/model/product_filter.dart';
import 'package:bluequito_andina_app/features/products/presentation/providers/products_provider.dart';
import 'package:bluequito_andina_app/features/products/presentation/widgets/product_filter_chips.dart';
import 'package:bluequito_andina_app/features/products/presentation/widgets/product_grid.dart';

/// Screen 4. Product list with search and filters.
class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key, this.initialCategoryId});

  final String? initialCategoryId;

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  final _searchCtrl = TextEditingController();
  late ProductFilter _filter = ProductFilter(
    categoryId: widget.initialCategoryId,
  );
  Timer? _typing;

  /// Waits until they stop typing, to not search each letter.
  void _search(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 350), () {
      setState(() => _filter = _filter.copyWith(search: text.trim()));
    });
  }

  void _clear() {
    _typing?.cancel();
    _searchCtrl.clear();
    setState(() => _filter = const ProductFilter());
  }

  void _refresh() {
    refreshOnReturn(ref, categoriesProvider);
    // Without internet, the products they already see stay
    ref.read(productListProvider(_filter).notifier).refresh().ignore();
  }

  @override
  void dispose() {
    _typing?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final category = categories
        .where((c) => c.id == _filter.categoryId)
        .firstOrNull;

    return Scaffold(
      body: RefreshOnReturn(
        onReturn: _refresh,
        child: Column(
          children: [
            NavyAppBar(title: category?.name ?? 'Productos'),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              child: SearchField(
                hint: 'Buscar productos',
                controller: _searchCtrl,
                maxLength: ProductFilter.maxSearchLength,
                onChanged: _search,
              ),
            ),
            ProductFilterChips(
              filter: _filter,
              categories: categories,
              onChanged: (filter) => setState(() => _filter = filter),
            ),
            Expanded(
              child: _Results(
                // A new search starts at the top
                key: ValueKey(_filter),
                filter: _filter,
                onShowAll: _clear,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({super.key, required this.filter, required this.onShowAll});

  final ProductFilter filter;
  final VoidCallback onShowAll;

  /// Loads the next page before the end is reached.
  static const _loadBefore = 600.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = productListProvider(filter);
    final state = ref.watch(provider);
    final products = state.products;
    final notifier = ref.read(provider.notifier);
    final loadMore = notifier.loadMore;
    final refresh = notifier.refresh;

    if (products.isEmpty) {
      if (state.isLoading) {
        return const SingleChildScrollView(
          padding: EdgeInsets.only(top: 40),
          child: LoadingProducts(),
        );
      }
      if (state.error case final error?) {
        return StatusMessage.error(error, onRetry: loadMore);
      }
      return PullToRefresh.filled(
        onRefresh: refresh,
        child: StatusMessage(
          title: 'No encontramos productos',
          message: 'Prueba con otra palabra o quita los filtros.',
          actionLabel: 'Ver todos',
          onAction: onShowAll,
        ),
      );
    }

    final rows = ProductRow.countFor(products);
    return PullToRefresh(
      onRefresh: refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (scroll) {
          if (scroll.metrics.extentAfter < _loadBefore && state.error == null) {
            loadMore();
          }
          return false;
        },
        child: ListView.builder(
          physics: PullToRefresh.physics,
          padding: EdgeInsets.only(
            top: 12,
            bottom: BottomNavBar.spaceBelow(context),
          ),
          itemCount: rows + 2,
          itemBuilder: (_, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                child: Text(
                  state.total == 1
                      ? '1 resultado'
                      : '${state.total} resultados',
                  style: AppTextStyles.bodySmall,
                ),
              );
            }
            if (index <= rows) {
              return ProductRow(products: products, row: index - 1);
            }
            return _ListEnd(state: state, onRetry: loadMore);
          },
        ),
      ),
    );
  }
}

/// Below the products: the next ones are loading, or couldn't be loaded.
class _ListEnd extends StatelessWidget {
  const _ListEnd({required this.state, required this.onRetry});

  final ProductListState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.error != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(40, 8, 40, 20),
        child: Column(
          children: [
            Text(
              'No pudimos mostrar más productos.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 14),
            PrimaryButton(
              label: 'Intentar otra vez',
              height: 50,
              onTap: onRetry,
            ),
          ],
        ),
      );
    }
    return state.hasMore ? const LoadingProducts() : const SizedBox.shrink();
  }
}
