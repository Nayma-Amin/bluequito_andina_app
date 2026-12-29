/// A section of the store. The panel can add and rename them.
class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.name,
    this.productCount = 0,
    this.image,
  });

  factory ProductCategory.fromJson(Map<String, dynamic> json) =>
      ProductCategory(
        id: json['id'] as String,
        name: json['name'] as String,
        productCount: json['productCount'] as int? ?? 0,
        image: json['image'] as String?,
      );

  final String id;
  final String name;

  /// Only the products that can be seen in the app.
  final int productCount;

  /// Photo of its first product. Null when it has none.
  final String? image;
}
