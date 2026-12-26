import 'package:bluequito_andina_app/core/constants/asset_const.dart';

/// Product sections, in the order they appear on the Categories screen.
enum ProductCategory {
  vitaminas('Vitaminas', AssetConst.heartSupport),
  hierbas('Hierbas', AssetConst.sinStress),
  aceites('Aceites', AssetConst.rosemaryOil),
  bienestar('Bienestar', AssetConst.onionShampoo),
  cafe('Café', AssetConst.coffee);

  const ProductCategory(this.label, this.image);

  final String label;
  final String image;

  static ProductCategory? fromId(String? id) =>
      ProductCategory.values.where((c) => c.name == id).firstOrNull;
}
