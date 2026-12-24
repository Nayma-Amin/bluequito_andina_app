import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';

// TODO(api): sample data. Replace with the products from the backend.
const _pendingText =
    'Aquí verás los ingredientes, la presentación y el modo de uso.';

const List<Product> dummyProducts = [
  Product(
    id: 'moringa-complex',
    name: 'Moringa Complex',
    presentation: '60 cápsulas',
    category: ProductCategory.hierbas,
    price: 30,
    image: AssetConst.moringa,
    description: 'Cápsulas con hojas de moringa. $_pendingText',
    stock: 24,
    isFeatured: true,
  ),
  Product(
    id: 'cafe-molido',
    name: 'Café molido',
    presentation: '340 g',
    category: ProductCategory.cafe,
    price: 9.5,
    image: AssetConst.coffee,
    description: 'Café molido en bolsa de 340 g. $_pendingText',
    stock: 60,
    tint: AppTheme.tintCoffee,
    isFeatured: true,
  ),
  Product(
    id: 'graviola',
    name: 'Graviola',
    presentation: '100 cápsulas',
    category: ProductCategory.hierbas,
    price: 30,
    image: AssetConst.graviola,
    description: 'Cápsulas con hoja de graviola. $_pendingText',
    stock: 31,
    tint: AppTheme.tintGreen,
    isFeatured: true,
  ),
  Product(
    id: 'enzimas-digestivas',
    name: 'Enzimas digestivas',
    presentation: '50 cápsulas',
    category: ProductCategory.bienestar,
    price: 30,
    image: AssetConst.digestiveEnzymes,
    description: 'Suplemento con enzimas. $_pendingText',
    stock: 4,
    isFeatured: true,
  ),
  Product(
    id: 'super-energia',
    name: 'Super Energía',
    presentation: '60 cápsulas',
    category: ProductCategory.vitaminas,
    price: 23.99,
    oldPrice: 29.99,
    image: AssetConst.superEnergia,
    description: 'Complejo de vitaminas. $_pendingText',
    stock: 18,
  ),
  Product(
    id: 'sin-stress',
    name: 'Sin Stress',
    presentation: '60 cápsulas',
    category: ProductCategory.bienestar,
    price: 30,
    image: AssetConst.sinStress,
    description: 'Suplemento de hierbas. $_pendingText',
    stock: 2,
    tint: AppTheme.tintLilac,
  ),
  Product(
    id: 'aceite-romero',
    name: 'Aceite de romero',
    presentation: '30 ml',
    category: ProductCategory.aceites,
    price: 12,
    image: AssetConst.rosemaryOil,
    description: 'Aceite de romero con gotero. $_pendingText',
    stock: 5,
  ),
];
