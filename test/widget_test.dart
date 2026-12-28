import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:bluequito_andina_app/features/orders/presentation/providers/orders_provider.dart';
import 'package:bluequito_andina_app/features/products/model/dummy_products.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:bluequito_andina_app/features/products/model/product_category.dart';
import 'package:bluequito_andina_app/features/products/model/product_filter.dart';
import 'package:bluequito_andina_app/features/products/presentation/providers/products_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Product _product(String id) => dummyProducts.firstWhere((p) => p.id == id);

void main() {
  late ProviderContainer container;

  setUp(
    () => container = ProviderContainer(
      overrides: [isGuestProvider.overrideWithValue(false)],
    ),
  );
  tearDown(() => container.dispose());

  test('sample cart adds up products and delivery', () {
    final items = container.read(cartProvider);
    expect(items.units, 3);
    expect(Formatters.price(items.subtotal), r'$77.99');
    expect(Formatters.price(items.total), r'$81.49');
  });

  test('adding a product already in the cart raises its quantity', () {
    container.read(cartProvider.notifier).add(_product('estres-ansiedad'));
    final items = container.read(cartProvider);
    expect(items.length, 3);
    expect(items.units, 4);
  });

  test('search ignores accents and works together with filters', () {
    expect(const ProductFilter(query: 'cafe').apply(dummyProducts), [
      _product('cafe-molido'),
      _product('cafe-grano'),
    ]);
    expect(
      const ProductFilter(
        category: ProductCategory.bienestar,
        query: 'biotina',
      ).apply(dummyProducts),
      [_product('set-cebolla-biotina')],
    );
    expect(const ProductFilter(offersOnly: true).apply(dummyProducts), [
      _product('corazon-saludable'),
    ]);
  });

  test('categories go from A to Z', () {
    expect(
      [for (final category in ProductCategory.values) category.label],
      ['Aceites', 'Bienestar', 'Café', 'Hierbas', 'Vitaminas'],
    );
  });

  test('every notification opens an existing order or product', () {
    for (final n in container.read(notificationsProvider)) {
      final target = n.orderId != null
          ? container.read(orderProvider(n.orderId!))
          : container.read(productProvider(n.productId!));
      expect(target, isNotNull, reason: n.title);
    }
  });

  test('sample orders have one date for each status they reached', () {
    for (final order in container.read(ordersProvider)) {
      expect(order.statusDates.length, order.status.index + 1);
    }
  });

  test('a visitor without an account has no notifications', () {
    final visitor = ProviderContainer(
      overrides: [isGuestProvider.overrideWithValue(true)],
    );
    addTearDown(visitor.dispose);
    expect(visitor.read(notificationsProvider), isEmpty);
  });
}
