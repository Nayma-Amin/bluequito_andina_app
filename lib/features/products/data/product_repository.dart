import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';
import 'package:bluequito_andina_app/features/products/model/product_filter.dart';

/// [total] counts the results of all pages.
typedef ProductPage = ({List<Product> products, int total});

/// Products and categories in the andina API.
class ProductRepository {
  const ProductRepository(this._api);

  final NetworkCaller _api;

  static const _channel = {'channel': 'app'};

  Future<ProductPage> search(ProductFilter filter, {int page = 1}) async {
    final response = await _api.getRequest(
      '/products',
      query: {..._channel, ...filter.toQuery(), 'page': '$page'},
    );
    final products = Product.listFromJson(response.data);
    return (products: products, total: response.total ?? products.length);
  }

  Future<Product> get(String id) async {
    final response = await _api.getRequest('/products/$id', query: _channel);
    return Product.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<ProductCategory>> categories() async {
    final response = await _api.getRequest('/categories', query: _channel);
    return [
      for (final json in response.data as List)
        ProductCategory.fromJson(json as Map<String, dynamic>),
    ];
  }
}

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(ref.watch(networkCallerProvider)),
);
