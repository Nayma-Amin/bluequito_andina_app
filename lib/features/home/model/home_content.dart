import 'package:bluequito_andina_app/features/products/model/product.dart';

/// The banner of the panel that is active now. It opens its product.
class HomeBanner {
  const HomeBanner({
    required this.title,
    required this.subtitle,
    required this.product,
  });

  factory HomeBanner.fromJson(Map<String, dynamic> json) => HomeBanner(
    title: json['title'] as String,
    subtitle: json['subtitle'] as String,
    product: Product.fromJson(json['product'] as Map<String, dynamic>),
  );

  final String title;
  final String subtitle;
  final Product product;
}

class HomeContent {
  const HomeContent({required this.banner, required this.featured});

  factory HomeContent.fromJson(Map<String, dynamic> json) => HomeContent(
    banner: switch (json['banner']) {
      final Map<String, dynamic> banner => HomeBanner.fromJson(banner),
      _ => null,
    },
    featured: Product.listFromJson(json['featured']),
  );

  /// Null when none is active.
  final HomeBanner? banner;
  final List<Product> featured;
}
