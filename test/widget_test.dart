import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:bluequito_andina_app/features/orders/presentation/providers/orders_provider.dart';
import 'package:bluequito_andina_app/features/products/model/dummy_products.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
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

  test('the cart starts empty and adds up products and delivery', () {
    expect(container.read(cartProvider), isEmpty);
    final cart = container.read(cartProvider.notifier);
    for (final id in ['estres-ansiedad', 'set-cebolla-biotina', 'cafe-molido']) {
      cart.add(_product(id));
    }
    final items = container.read(cartProvider);
    expect(items.units, 3);
    expect(Formatters.price(items.subtotal), r'$77.99');
    expect(Formatters.price(items.total), r'$81.49');
  });

  test('adding a product already in the cart raises its quantity', () {
    final cart = container.read(cartProvider.notifier);
    cart.add(_product('estres-ansiedad'));
    cart.add(_product('estres-ansiedad'), quantity: 2);
    final items = container.read(cartProvider);
    expect(items.length, 1);
    expect(items.units, 3);
  });

  test('the cart never has more than the stock', () {
    final cart = container.read(cartProvider.notifier);
    final oil = _product('aceite-arbol-te');
    expect(oil.stock, 5);
    expect(cart.add(oil, quantity: 4), isTrue);
    expect(cart.add(oil, quantity: 2), isFalse);
    expect(container.read(cartProvider).units, 5);
  });

  test('every order notification opens an existing order', () {
    for (final n in container.read(notificationsProvider)) {
      if (n.orderId case final id?) {
        expect(container.read(orderProvider(id)), isNotNull, reason: n.title);
      }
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
