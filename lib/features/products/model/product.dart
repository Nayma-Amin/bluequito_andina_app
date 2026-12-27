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
    this.code,
    this.oldPrice,
    this.stock = 0,
    this.isFeatured = false,
  });

  final String id;
  final String name;

  /// Code in andina's catalog, e.g. "P032". Null for the sample coffee.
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
  final int stock;

  final bool isFeatured;

  String get image => images.first;

  bool get isAvailable => stock > 0;
  bool get isOnOffer => oldPrice != null;

  /// Discount in percent. 0 when there is no offer.
  int get offerPercent {
    final before = oldPrice;
    return before == null ? 0 : ((1 - price / before) * 100).round();
  }
}
