import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';

/// Search text and filter chips on the product list.
class ProductFilter {
  const ProductFilter({
    this.query = '',
    this.category,
    this.upTo30 = false,
    this.availableOnly = false,
    this.offersOnly = false,
  });

  final String query;
  final ProductCategory? category;
  final bool upTo30;
  final bool availableOnly;
  final bool offersOnly;

  ProductFilter copyWith({
    String? query,
    bool? upTo30,
    bool? availableOnly,
    bool? offersOnly,
  }) {
    return ProductFilter(
      query: query ?? this.query,
      category: category,
      upTo30: upTo30 ?? this.upTo30,
      availableOnly: availableOnly ?? this.availableOnly,
      offersOnly: offersOnly ?? this.offersOnly,
    );
  }

  /// Unlike [copyWith], this can also clear the category.
  ProductFilter withCategory(ProductCategory? value) {
    return ProductFilter(
      query: query,
      category: value,
      upTo30: upTo30,
      availableOnly: availableOnly,
      offersOnly: offersOnly,
    );
  }

  List<Product> apply(List<Product> products) {
    final text = _plain(query);
    return products.where((p) {
      if (category != null && p.category != category) return false;
      if (upTo30 && p.price > 30) return false;
      if (availableOnly && !p.isAvailable) return false;
      if (offersOnly && !p.isOnOffer) return false;
      return text.isEmpty || _plain(p.name).contains(text);
    }).toList();
  }

  /// Lower case without accents, so "cafe" finds "Café".
  static String _plain(String value) {
    const from = 'áéíóúüñ';
    const to = 'aeiouun';
    var result = value.trim().toLowerCase();
    for (var i = 0; i < from.length; i++) {
      result = result.replaceAll(from[i], to[i]);
    }
    return result;
  }
}
