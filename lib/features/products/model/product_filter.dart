/// Search text and filter chips on the product list. The API does the search.
class ProductFilter {
  const ProductFilter({
    this.search = '',
    this.categoryId,
    this.upTo30 = false,
    this.availableOnly = false,
    this.offersOnly = false,
  });

  final String search;
  final String? categoryId;
  final bool upTo30;
  final bool availableOnly;
  final bool offersOnly;

  /// The longest text the API accepts.
  static const maxSearchLength = 80;

  ProductFilter copyWith({
    String? search,
    bool? upTo30,
    bool? availableOnly,
    bool? offersOnly,
  }) {
    return ProductFilter(
      search: search ?? this.search,
      categoryId: categoryId,
      upTo30: upTo30 ?? this.upTo30,
      availableOnly: availableOnly ?? this.availableOnly,
      offersOnly: offersOnly ?? this.offersOnly,
    );
  }

  /// Unlike [copyWith], this can also clear the category.
  ProductFilter withCategory(String? id) {
    return ProductFilter(
      search: search,
      categoryId: id,
      upTo30: upTo30,
      availableOnly: availableOnly,
      offersOnly: offersOnly,
    );
  }

  Map<String, String> toQuery() => {
    if (search.isNotEmpty) 'search': search,
    'category': ?categoryId,
    if (upTo30) 'maxPrice': '30',
    if (availableOnly) 'available': 'true',
    if (offersOnly) 'onOffer': 'true',
  };

  @override
  bool operator ==(Object other) =>
      other is ProductFilter &&
      other.search == search &&
      other.categoryId == categoryId &&
      other.upTo30 == upTo30 &&
      other.availableOnly == availableOnly &&
      other.offersOnly == offersOnly;

  @override
  int get hashCode =>
      Object.hash(search, categoryId, upTo30, availableOnly, offersOnly);
}
