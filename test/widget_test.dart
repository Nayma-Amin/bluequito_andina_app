import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:bluequito_andina_app/features/orders/presentation/providers/orders_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;

  setUp(
    () => container = ProviderContainer(
      overrides: [isGuestProvider.overrideWithValue(false)],
    ),
  );
  tearDown(() => container.dispose());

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
