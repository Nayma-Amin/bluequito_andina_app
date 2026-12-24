import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/features/products/model/dummy_products.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';

// TODO(api): load from the backend.
final productsProvider = Provider<List<Product>>((ref) => dummyProducts);

final featuredProductsProvider = Provider<List<Product>>(
  (ref) => ref.watch(productsProvider).where((p) => p.isFeatured).toList(),
);

final productProvider = Provider.family<Product?, String>(
  (ref, id) =>
      ref.watch(productsProvider).where((p) => p.id == id).firstOrNull,
);

final categoryCountProvider = Provider.family<int, ProductCategory>(
  (ref, category) =>
      ref.watch(productsProvider).where((p) => p.category == category).length,
);
