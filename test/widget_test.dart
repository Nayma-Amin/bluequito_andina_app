import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a visitor without an account has no notifications', () {
    final visitor = ProviderContainer(
      overrides: [isGuestProvider.overrideWithValue(true)],
    );
    addTearDown(visitor.dispose);
    expect(visitor.read(notificationsProvider), isEmpty);
  });
}
