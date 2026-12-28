import 'package:bluequito_andina_app/core/constants/asset_const.dart';

/// Product sections, always from A to Z.
enum ProductCategory {
  aceites('Aceites', AssetConst.teaTreeOil),
  bienestar('Bienestar', AssetConst.hairSet),
  cafe('Café', AssetConst.groundCoffee),
  hierbas('Hierbas', AssetConst.stress),
  vitaminas('Vitaminas', AssetConst.superEnergy);

  const ProductCategory(this.label, this.image);

  final String label;
  final String image;

  static ProductCategory? fromId(String? id) =>
      ProductCategory.values.where((c) => c.name == id).firstOrNull;
}
