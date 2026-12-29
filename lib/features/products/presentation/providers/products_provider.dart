import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:bluequito_andina_app/features/products/data/product_repository.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';
import 'package:bluequito_andina_app/features/products/model/product_filter.dart';

final categoriesProvider = FutureProvider<List<ProductCategory>>(
  (ref) => ref.watch(productRepositoryProvider).categories(),
);

final productProvider = FutureProvider.autoDispose.family<Product, String>(
  (ref, id) => ref.watch(productRepositoryProvider).get(id),
);

/// The results loaded so far.
class ProductListState {
  const ProductListState({
    this.products = const [],
    this.total = 0,
    this.isLoading = false,
    this.error,
  });

  final List<Product> products;

  /// All the results, also the ones that aren't loaded yet.
  final int total;
  final bool isLoading;
  final Object? error;

  bool get hasMore => products.length < total;
}

/// The results of one search, 20 at a time.
class ProductListNotifier extends StateNotifier<ProductListState> {
  ProductListNotifier(this._repository, this._filter)
    : super(const ProductListState()) {
    loadMore();
  }

  final ProductRepository _repository;
  final ProductFilter _filter;
  int _lastPage = 0;

  Future<void> loadMore() async {
    final before = state;
    if (before.isLoading || (_lastPage > 0 && !before.hasMore)) return;
    state = ProductListState(
      products: before.products,
      total: before.total,
      isLoading: true,
    );
    try {
      final page = await _repository.search(_filter, page: _lastPage + 1);
      if (!mounted) return;
      _lastPage++;
      // A product added in the panel meanwhile moves the others one place
      final known = {for (final product in before.products) product.id};
      final products = [
        ...before.products,
        for (final product in page.products)
          if (!known.contains(product.id)) product,
      ];
      state = ProductListState(
        products: products,
        // An empty page is the end, whatever the total was before
        total: page.products.isEmpty ? products.length : page.total,
      );
    } catch (error) {
      if (!mounted) return;
      state = ProductListState(
        products: before.products,
        total: before.total,
        error: error,
      );
    }
  }
}

final productListProvider = StateNotifierProvider.autoDispose
    .family<ProductListNotifier, ProductListState, ProductFilter>(
      (ref, filter) =>
          ProductListNotifier(ref.watch(productRepositoryProvider), filter),
    );
