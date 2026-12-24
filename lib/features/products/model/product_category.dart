import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/mountain_background.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Product sections. Each one is a mountain layer on the Categories screen.
enum ProductCategory {
  vitaminas(
    'Vitaminas',
    AssetConst.superEnergia,
    AppTheme.ridgeMist,
    AppTheme.navy,
    RidgeShape.hills,
  ),
  hierbas(
    'Hierbas',
    AssetConst.graviola,
    AppTheme.ridgeMid,
    AppTheme.navy,
    RidgeShape.peaks,
  ),
  aceites(
    'Aceites',
    AssetConst.rosemaryOil,
    AppTheme.teal,
    AppTheme.navy,
    RidgeShape.foothills,
  ),
  bienestar(
    'Bienestar',
    AssetConst.sinStress,
    AppTheme.deepTeal,
    Colors.white,
    RidgeShape.hills,
  ),
  cafe(
    'Café',
    AssetConst.coffee,
    AppTheme.navy,
    Colors.white,
    RidgeShape.peaks,
  );

  const ProductCategory(
    this.label,
    this.image,
    this.layerColor,
    this.textColor,
    this.shape,
  );

  final String label;
  final String image;
  final Color layerColor;
  final Color textColor;
  final RidgeShape shape;

  static ProductCategory? fromId(String? id) =>
      ProductCategory.values.where((c) => c.name == id).firstOrNull;
}
