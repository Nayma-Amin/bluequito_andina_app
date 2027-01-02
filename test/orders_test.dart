import 'dart:convert';

import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/core/services/session_store.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';
import 'package:bluequito_andina_app/features/orders/presentation/providers/orders_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _order(int number, {String status = 'received'}) => {
  'number': number,
  'channel': 'app',
  'status': status,
  'items': [
    {
      'productId': 'a',
      'name': 'Zinc',
      'presentation': '60 cápsulas',
      'quantity': 2,
      'unitPrice': 10.1,
      'image': '/uploads/zinc.webp',
    },
    {
      'productId': 'b',
      'name': 'Aloe',
      'presentation': '1 oz',
      'quantity': 1,
      'unitPrice': 5,
      'image': null,
    },
  ],
  'contact': {
    'name': 'María',
    'email': 'maria@ejemplo.com',
    'phone': '099 000 0000',
    'street': 'Av. Ejemplo 123',
    'city': 'Quito, Pichincha',
  },
  'subtotal': 25.2,
  'deliveryCost': 3.5,
  'total': 28.7,
  // Still December 28 in Ecuador
  'receivedAt': '2026-12-29T03:00:00.000Z',
  'preparingAt': null,
  'onTheWayAt': null,
  'deliveredAt': null,
  'cancelledAt': null,
  'cancelReason': null,
};

http.Response _json(int status, Map<String, dynamic> body) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

http.Response _ok(Object? data, {int? total}) => _json(200, {
  'success': true,
  'data': data,
  if (total != null) 'meta': {'total': total},
});

void main() {
  ProviderContainer appWith(MockClientHandler answer) {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        networkCallerProvider.overrideWithValue(
          NetworkCaller(client: MockClient(answer), session: SessionStore()),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  List<int> numbers(ProviderContainer app) => [
    for (final order in app.read(ordersProvider).requireValue) order.number,
  ];

  test('an order is read as it was sent, with the dates of Ecuador', () {
    final order = Order.fromJson(_order(1001));
    expect(order.status, OrderStatus.received);
    expect(order.dates.keys, [OrderStatus.received]);
    expect(order.dates[OrderStatus.received]?.day, 28);
    expect(order.units, 3);
    expect(order.total, 28.7);
    expect(order.address, 'Av. Ejemplo 123, Quito, Pichincha');
    expect(order.items.last.image, isNull);
    expect(order.isCancelled, isFalse);
  });

  test('a cancelled order says why', () {
    final order = Order.fromJson({
      ..._order(1001),
      'cancelledAt': '2026-12-29T15:00:00.000Z',
      'cancelReason': 'Llegó dañado.',
    });
    expect(order.isCancelled, isTrue);
    expect(order.cancelledOn?.day, 29);
    expect(order.cancelReason, 'Llegó dañado.');
  });

  test('an order of a deleted account has no address', () {
    expect(Order.fromJson({..._order(1001), 'contact': null}).address, '');
  });

  test('more orders are loaded 20 at a time, without repeating', () async {
    final app = appWith((request) async {
      final page = int.parse(request.url.queryParameters['page']!);
      return page == 1
          ? _ok([for (var i = 1022; i > 1002; i--) _order(i)], total: 22)
          : _ok([for (var i = 1003; i > 1000; i--) _order(i)], total: 22);
    });
    final orders = app.read(ordersProvider.notifier);
    await orders.refresh();
    expect(numbers(app), hasLength(20));
    await Future.wait([orders.loadMore(), orders.loadMore()]);
    expect(numbers(app), [for (var i = 1022; i > 1000; i--) i]);

    // Loading them again keeps both pages
    await orders.refresh();
    expect(numbers(app), [for (var i = 1022; i > 1000; i--) i]);
  });

  test('the list stays without internet, and shows a new status', () async {
    var isOffline = false;
    final app = appWith((_) async {
      if (isOffline) throw http.ClientException('off');
      return _ok([_order(1001)], total: 1);
    });
    final orders = app.read(ordersProvider.notifier);
    await orders.refresh();
    isOffline = true;
    await orders.refresh();
    expect(numbers(app), [1001]);

    orders.update(Order.fromJson(_order(1001, status: 'preparing')));
    expect(
      app.read(ordersProvider).requireValue.single.status,
      OrderStatus.preparing,
    );
  });

  test('someone else\'s order isn\'t found', () async {
    late Uri sent;
    final app = appWith((request) async {
      sent = request.url;
      return _json(404, {'success': false, 'code': 'NOT_FOUND'});
    });
    final order = app.listen(orderProvider('1001'), (_, _) {});
    await expectLater(
      app.read(orderProvider('1001').future),
      throwsA(isA<ApiException>()),
    );
    expect(sent.path, '/api/v1/orders/1001');
    order.close();
  });
}
