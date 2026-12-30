import 'package:bluequito_andina_app/features/products/model/product_category.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.presentation,
    required this.category,
    required this.price,
    required this.images,
    required this.description,
    this.benefits = const [],
    this.usage = '',
    this.code,
    this.oldPrice,
    this.stock = 0,
    this.isFeatured = false,
  });

  /// The API's `price` is the normal one. Here [price] is what they pay.
  factory Product.fromJson(Map<String, dynamic> json) {
    final normalPrice = (json['price'] as num).toDouble();
    final offerPrice = (json['offerPrice'] as num?)?.toDouble();
    final code = json['code'] as String;
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      code: code.isEmpty ? null : code,
      presentation: json['presentation'] as String,
      category: ProductCategory.fromJson(
        json['category'] as Map<String, dynamic>,
      ),
      price: offerPrice ?? normalPrice,
      oldPrice: offerPrice == null ? null : normalPrice,
      images: (json['images'] as List).cast<String>(),
      description: json['description'] as String,
      benefits: _linesOf(json['benefits'] as String? ?? ''),
      usage: json['usage'] as String? ?? '',
      stock: json['stock'] as int,
      isFeatured: json['featured'] as bool,
    );
  }

  static List<Product> listFromJson(dynamic json) => [
    for (final item in json as List)
      Product.fromJson(item as Map<String, dynamic>),
  ];

  /// The panel has one benefit on each line. Some people start them with a
  /// dash.
  static List<String> _linesOf(String text) => [
    for (final line in text.split('\n'))
      if (line.replaceFirst(RegExp(r'^\s*[-•*]\s*'), '').trim()
          case final benefit when benefit.isNotEmpty)
        benefit,
  ];

  final String id;
  final String name;

  /// Code in andina's catalog, e.g. "P032". Null when it has none.
  final String? code;

  /// Size or number of units, e.g. "60 cápsulas".
  final String presentation;
  final ProductCategory category;
  final double price;

  /// Price before the offer. Null when there is no offer.
  final double? oldPrice;

  /// The first photo is the main one.
  final List<String> images;
  final String description;
  final List<String> benefits;

  /// How to take or use it.
  final String usage;
  final int stock;

  final bool isFeatured;

  String? get image => images.firstOrNull;

  /// With its code, to know exactly which one it is.
  String get fullName => code == null ? name : '$name ($code)';

  bool get isAvailable => stock > 0;
  bool get isOnOffer => oldPrice != null;

  /// Discount in percent. 0 when there is no offer.
  int get offerPercent {
    final before = oldPrice;
    return before == null ? 0 : ((1 - price / before) * 100).round();
  }
}
