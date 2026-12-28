import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';

// TODO(api): replace with the products from the backend. Names, codes, sizes
// and prices are from andina's 2026 catalog. The coffee is from
// andina's message of December 28, 2026. Stock, the offer and the other
// descriptions are samples.
const _pendingText =
    'Aquí verás los ingredientes, la presentación y el modo de uso.';

// From the coffee bags.
const _coffeeText =
    '100% arábica. Cultivado y cosechado en regiones andinas y volcánicas '
    'de altitud ideal.';

const List<Product> dummyProducts = [
  Product(
    id: 'estres-ansiedad',
    name: 'Estrés y Ansiedad',
    code: 'P032',
    presentation: '60 cápsulas',
    category: ProductCategory.hierbas,
    price: 30,
    images: [AssetConst.stress],
    description: 'Suplemento natural en cápsulas. $_pendingText',
    stock: 31,
    isFeatured: true,
  ),
  Product(
    id: 'corazon-saludable',
    name: 'Corazón Saludable',
    code: 'P129',
    presentation: '90 cápsulas',
    category: ProductCategory.vitaminas,
    price: 28,
    oldPrice: 35,
    images: [AssetConst.heart],
    description: 'Suplemento natural en cápsulas. $_pendingText',
    stock: 18,
    isFeatured: true,
  ),
  Product(
    id: 'set-cebolla-biotina',
    name: 'Set Cebolla y Biotina',
    code: 'C501',
    presentation: 'Shampoo y tratamiento',
    category: ProductCategory.bienestar,
    price: 35,
    images: [AssetConst.hairSet],
    description:
        'Shampoo y tratamiento con cebolla, biotina y romero, de 450 ml '
        'cada uno. $_pendingText',
    stock: 12,
    isFeatured: true,
  ),
  Product(
    id: 'ligamentos-fuertes',
    name: 'Ligamentos Fuertes',
    code: 'P139',
    presentation: '90 tabletas',
    category: ProductCategory.bienestar,
    price: 30,
    images: [AssetConst.ligaments],
    description: 'Suplemento natural en tabletas. $_pendingText',
    stock: 20,
    isFeatured: true,
  ),
  Product(
    id: 'super-energy',
    name: 'Super Energy',
    code: 'V159',
    presentation: '90 tabletas',
    category: ProductCategory.vitaminas,
    price: 35,
    images: [AssetConst.superEnergy],
    description: 'Complejo multivitamínico en tabletas. $_pendingText',
    stock: 22,
    isFeatured: true,
  ),
  Product(
    id: 'triple-magnesio',
    name: 'Triple Magnesio',
    code: 'V535',
    presentation: '120 cápsulas',
    category: ProductCategory.vitaminas,
    price: 30,
    images: [AssetConst.magnesium, AssetConst.magnesiumSide],
    description:
        'Malato, glicinato y citrato de magnesio, en cápsulas. '
        '$_pendingText',
    stock: 27,
    isFeatured: true,
  ),
  Product(
    id: 'diabetes',
    name: 'Diabetes',
    code: 'P101',
    presentation: '60 cápsulas',
    category: ProductCategory.hierbas,
    price: 30,
    images: [AssetConst.diabetes],
    description: 'Suplemento natural en cápsulas. $_pendingText',
    stock: 24,
  ),
  Product(
    id: 'prosta-sana',
    name: 'Prosta Sana',
    code: 'H158',
    presentation: '90 cápsulas',
    category: ProductCategory.hierbas,
    price: 30,
    images: [AssetConst.prostaSana],
    description: 'Suplemento natural en cápsulas. $_pendingText',
    stock: 16,
  ),
  Product(
    id: 'coral-calcium',
    name: 'Coral Calcium',
    code: 'V103',
    presentation: '60 cápsulas',
    category: ProductCategory.vitaminas,
    price: 30,
    images: [AssetConst.coralCalcium],
    description: 'Calcio de coral de 350 mg, en cápsulas. $_pendingText',
    stock: 25,
  ),
  Product(
    id: 'aceite-arbol-te',
    name: 'Aceite de Árbol de Té',
    code: 'O306',
    presentation: '1 oz',
    category: ProductCategory.aceites,
    price: 19,
    images: [AssetConst.teaTreeOil],
    description: 'Aceite puro y natural. $_pendingText',
    stock: 5,
  ),
  Product(
    id: 'cafe-molido',
    name: 'Café Molido',
    code: 'AC250',
    presentation: '250 g, tostado medio',
    category: ProductCategory.cafe,
    price: 12.99,
    images: [AssetConst.groundCoffee],
    description: _coffeeText,
    stock: 60,
  ),
  Product(
    id: 'cafe-grano',
    name: 'Café en Grano',
    code: 'AC340',
    presentation: '340 g, tostado medio',
    category: ProductCategory.cafe,
    price: 19.99,
    images: [AssetConst.wholeBeanCoffee],
    description: _coffeeText,
    stock: 40,
  ),
];
