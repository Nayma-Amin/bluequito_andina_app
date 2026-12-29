import 'dart:convert';

import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/core/services/session_store.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/notifications/model/app_notification.dart';
import 'package:bluequito_andina_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _notice({
  String type = 'order',
  int? orderNumber,
  String? productId,
}) => {
  'id': '$type$orderNumber$productId',
  'type': type,
  'title': 'Título',
  'body': 'Texto',
  'orderNumber': orderNumber,
  'productId': productId,
  'createdAt': '2026-12-29T03:00:00.000Z',
};

http.Response _ok(Object? data) => http.Response(
  jsonEncode({'success': true, 'data': data}),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('each one opens its order, its product or Home', () {
    String routeOf(Map<String, dynamic> json) =>
        AppNotification.fromJson(json).route;

    expect(routeOf(_notice(orderNumber: 1001)), Routes.orderStatus('1001'));
    expect(
      routeOf(_notice(type: 'offer', productId: 'a')),
      Routes.productDetail('a'),
    );
    expect(routeOf(_notice(type: 'offer')), Routes.home);
  });

  test('an offer without a product is still an offer', () {
    final offer = AppNotification.fromJson(_notice(type: 'offer'));
    expect(offer.isOffer, isTrue);
    // Still December 28 in Ecuador
    expect(offer.date.day, 28);
  });

  test('a visitor has none, and a customer sees their own', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final paths = <String>[];
    final session = SessionStore();
    final app = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sessionStoreProvider.overrideWithValue(session),
        networkCallerProvider.overrideWithValue(
          NetworkCaller(
            client: MockClient((request) async {
              paths.add(request.url.path.replaceFirst('/api/v1', ''));
              return paths.last == '/auth/login'
                  ? _ok({
                      'token': 'abc',
                      'user': {'id': 'u1', 'name': 'María', 'email': 'm@e.com'},
                    })
                  : _ok([_notice(orderNumber: 1001)]);
            }),
            session: session,
          ),
        ),
      ],
    );
    addTearDown(app.dispose);

    await app.read(notificationsProvider.notifier).refresh();
    expect(app.read(notificationsProvider).requireValue, isEmpty);
    expect(paths, isEmpty);

    await app
        .read(authProvider.notifier)
        .login(email: 'm@e.com', password: 'unaclave1');
    await app.read(notificationsProvider.notifier).refresh();
    expect(
      app.read(notificationsProvider).requireValue.single.orderNumber,
      1001,
    );
    expect(paths.last, '/notifications');
  });
}
