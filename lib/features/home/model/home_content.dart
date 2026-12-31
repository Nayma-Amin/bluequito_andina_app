import 'package:bluequito_andina_app/features/home/model/banner_color.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';

/// A banner of the panel. It opens its product.
class HomeBanner {
  const HomeBanner({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.product,
  });

  factory HomeBanner.fromJson(Map<String, dynamic> json) => HomeBanner(
    title: json['title'] as String,
    subtitle: json['subtitle'] as String,
    color: BannerColor.fromJson(json['color']),
    product: Product.fromJson(json['product'] as Map<String, dynamic>),
  );

  final String title;
  final String subtitle;
  final BannerColor color;
  final Product product;
}

class HomeContent {
  const HomeContent({required this.banners, required this.featured});

  factory HomeContent.fromJson(Map<String, dynamic> json) => HomeContent(
    banners: [
      for (final banner in json['banners'] as List)
        HomeBanner.fromJson(banner as Map<String, dynamic>),
    ],
    featured: Product.listFromJson(json['featured']),
  );

  /// The active ones, in the order of the panel.
  final List<HomeBanner> banners;
  final List<Product> featured;
}
