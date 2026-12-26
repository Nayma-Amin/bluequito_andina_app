import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.presentation,
    required this.category,
    required this.price,
    required this.image,
    required this.description,
    this.oldPrice,
    this.stock = 0,
    this.tint = AppTheme.aqua,
    this.isFeatured = false,
  });

  final String id;
  final String name;

  /// Size or number of units, e.g. "60 cápsulas".
  final String presentation;
  final ProductCategory category;
  final double price;

  /// Price before the offer. Null when there is no offer.
  final double? oldPrice;
  final String image;
  final String description;
  final int stock;

  /// Background of the small picture in the cart.
  final Color tint;
  final bool isFeatured;

  bool get isAvailable => stock > 0;
  bool get isOnOffer => oldPrice != null;
}
