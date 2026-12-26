import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';

// TODO(api): replace with the products from the backend. The first six are
// Andina's products with their current prices. Stock, the offer, the coffee
// and the rosemary oil are samples.
const _pendingText =
    'Aquí verás los ingredientes, la presentación y el modo de uso.';

const List<Product> dummyProducts = [
  Product(
    id: 'diabetes',
    name: 'Diabetes',
    presentation: '60 cápsulas',
    category: ProductCategory.hierbas,
    price: 29.99,
    image: AssetConst.bloodSugar,
    description: 'Suplemento Blood Sugar Support. $_pendingText',
    stock: 24,
    isFeatured: true,
  ),
  Product(
    id: 'sin-estres',
    name: 'Sin Estrés',
    presentation: '60 cápsulas',
    category: ProductCategory.hierbas,
    price: 30,
    image: AssetConst.sinStress,
    description: 'Suplemento Sin Stress. $_pendingText',
    stock: 31,
    tint: AppTheme.tintLilac,
    isFeatured: true,
  ),
  Product(
    id: 'corazon-saludable',
    name: 'Corazón Saludable',
    presentation: '90 cápsulas',
    category: ProductCategory.vitaminas,
    price: 31.99,
    oldPrice: 39.99,
    image: AssetConst.heartSupport,
    description: 'Suplemento Heart Support. $_pendingText',
    stock: 18,
    tint: AppTheme.tintGreen,
    isFeatured: true,
  ),
  Product(
    id: 'cabello',
    name: 'Cabello',
    presentation: 'Shampoo y tratamiento',
    category: ProductCategory.bienestar,
    price: 35,
    image: AssetConst.onionShampoo,
    description:
        'Shampoo y tratamiento con cebolla, biotina y romero, de 450 ml '
        'cada uno. $_pendingText',
    stock: 12,
    isFeatured: true,
  ),
  Product(
    id: 'huesos',
    name: 'Huesos',
    presentation: '90 tabletas',
    category: ProductCategory.bienestar,
    price: 35,
    image: AssetConst.jointSupport,
    description: 'Suplemento Joint Support. $_pendingText',
    stock: 20,
    isFeatured: true,
  ),
  Product(
    id: 'prostata',
    name: 'Próstata',
    presentation: '90 cápsulas',
    category: ProductCategory.hierbas,
    price: 29.99,
    image: AssetConst.prostaSana,
    description: 'Suplemento Prosta-Sana. $_pendingText',
    stock: 16,
    isFeatured: true,
  ),
  Product(
    id: 'cafe-molido',
    name: 'Café molido',
    presentation: '340 g',
    category: ProductCategory.cafe,
    price: 12,
    image: AssetConst.coffee,
    description: 'Café molido en bolsa de 340 g. $_pendingText',
    stock: 60,
    tint: AppTheme.tintCoffee,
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
