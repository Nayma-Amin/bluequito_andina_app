import 'dart:convert';
import 'dart:math' as math;

import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/core/services/session_store.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/cart/data/cart_store.dart';
import 'package:bluequito_andina_app/features/cart/model/cart.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Answers like the andina API, with one account.
class _Api {
  bool isOffline = false;
  final Map<String, double> prices = {'a': 10, 'b': 20.5};
  final Map<String, int> stock = {'a': 5, 'b': 5};

  /// The cart of the account.
  Map<String, int> cart = {};
  final List<String> calls = [];

  Map<String, dynamic> product(String id) => {
    'id': id,
    'name': 'Producto $id',
    'code': '',
    'presentation': '60 cápsulas',
    'category': {'id': 'c1', 'name': 'Vitaminas'},
    'price': prices[id],
    'offerPrice': null,
    'stock': stock[id],
    'images': <String>[],
    'description': '',
    'featured': false,
  };

  Future<http.Response> answer(http.Request request) async {
    if (isOffline) throw http.ClientException('off');
    final path = request.url.path.replaceFirst('/api/v1', '');
    calls.add('${request.method} $path');
    return switch (calls.last) {
      'GET /settings' => _ok({
        'deliveryCost': 3.5,
        'whatsapp': '',
        'terms': '',
        'privacy': '',
      }),
      'GET /products' => _ok([
        for (final id in request.url.queryParameters['ids']!.split(','))
          if (prices.containsKey(id)) product(id),
      ]),
      'POST /auth/login' => _ok({
        'token': 'abc',
        'user': {'id': 'u1', 'name': 'María', 'email': 'maria@ejemplo.com'},
      }),
      'GET /me' => _ok({
        'id': 'u1',
        'name': 'María',
        'email': 'maria@ejemplo.com',
      }),
      'POST /auth/logout' => _ok(null),
      'GET /cart' => _cart(),
      'PUT /cart' => _cart(_sent(request)),
      'POST /cart/merge' => _cart({
        ...cart,
        for (final MapEntry(:key, :value) in _sent(request).entries)
          key: math.max(value, cart[key] ?? 0),
      }),
      final other => throw StateError(other),
    };
  }

  Map<String, int> _sent(http.Request request) => {
    for (final item in (jsonDecode(request.body) as Map)['items'] as List)
      item['productId'] as String: item['quantity'] as int,
  };

  http.Response _cart([Map<String, int>? changed]) {
    cart = {
      for (final MapEntry(:key, :value) in (changed ?? cart).entries)
        key: math.min(value, stock[key]!),
    };
    return _ok({
      'items': [
        for (final MapEntry(:key, :value) in cart.entries)
          {'product': product(key), 'quantity': value, 'available': value > 0},
      ],
      'deliveryCost': 3.5,
    });
  }

  http.Response _ok(Object? data) => http.Response(
    jsonEncode({'success': true, 'data': data}),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Api api;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    api = _Api();
  });

  /// The app just opened. What was saved on the phone is still there.
  Future<ProviderContainer> open() async {
    final session = SessionStore();
    final app = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sessionStoreProvider.overrideWithValue(session),
        networkCallerProvider.overrideWithValue(
          NetworkCaller(client: MockClient(api.answer), session: session),
        ),
      ],
    );
    addTearDown(app.dispose);
    await app.read(authProvider.notifier).restore();
    return app;
  }

  CartNotifier notifier(ProviderContainer app) =>
      app.read(cartProvider.notifier);

  Future<Cart> cartOf(ProviderContainer app) async {
    await notifier(app).refresh();
    return app.read(cartProvider).requireValue;
  }

  Future<void> logIn(ProviderContainer app) => app
      .read(authProvider.notifier)
      .login(email: 'maria@ejemplo.com', password: 'unaclave1');

  Product product(String id) => Product.fromJson(api.product(id));

  Map<String, int> quantities(Cart cart) => {
    for (final item in cart.items) item.product.id: item.quantity,
  };

  test('starts empty, and adds up the products and the delivery', () async {
    final app = await open();
    expect((await cartOf(app)).total, 0);

    await notifier(app).add(product('a'));
    await notifier(app).add(product('b'), quantity: 2);
    final cart = app.read(cartProvider).requireValue;
    expect(cart.units, 3);
    expect(cart.subtotal, 51);
    expect(cart.total, 54.5);
  });

  test('never has more than the stock', () async {
    final app = await open();
    expect(await notifier(app).add(product('a'), quantity: 4), isTrue);
    expect(await notifier(app).add(product('a'), quantity: 2), isFalse);
    expect(quantities(await cartOf(app)), {'a': 5});
  });

  test('a visitor finds the cart again, with what changed', () async {
    final before = await open();
    await notifier(before).add(product('a'), quantity: 4);
    await before.read(cartStoreProvider).read();

    api.prices['a'] = 12;
    api.stock['a'] = 3;
    final app = await open();
    final cart = await cartOf(app);
    expect(quantities(cart), {'a': 3});
    expect(cart.subtotal, 36);
    expect(cart.items.single.notices, [
      'Solo hay 3 unidades',
      r'El precio cambió. Antes: $10.00',
    ]);

    // Said until they see it, and then not again
    expect((await cartOf(app)).items.single.notices, hasLength(2));
    notifier(app).noticesSeen();
    expect((await cartOf(app)).items.single.notices, isEmpty);
  });

  test('a visitor can\'t buy what ran out, and it can come back', () async {
    final app = await open();
    await notifier(app).add(product('a'));
    await notifier(app).add(product('b'));
    api.stock['a'] = 0;
    final cart = await cartOf(app);
    expect(cart.canBeBought, isFalse);
    expect(cart.total, 24);
    expect(cart.items.first.notices, ['Agotado']);

    api.stock['a'] = 2;
    expect(quantities(await cartOf(app)), {'a': 1, 'b': 1});

    // Hidden in the panel
    api.prices.remove('a');
    expect(quantities(await cartOf(app)), {'b': 1});
  });

  test('logging in joins the visitor\'s cart with the account\'s', () async {
    api.cart = {'a': 1, 'b': 2};
    final app = await open();
    await notifier(app).add(product('a'), quantity: 3);
    await logIn(app);
    expect(quantities(await cartOf(app)), {'a': 3, 'b': 2});
    expect(api.calls, contains('POST /cart/merge'));

    // Only once
    api.calls.clear();
    notifier(app).remove('b');
    await cartOf(app);
    expect(quantities(await cartOf(await open())), {'a': 3});
    expect(api.calls, isNot(contains('POST /cart/merge')));
  });

  test('quick changes end with the last one in the account', () async {
    final app = await open();
    await logIn(app);
    await notifier(app).add(product('a'));
    for (final quantity in [2, 3, 4, 3]) {
      notifier(app).setQuantity('a', quantity);
      expect(app.read(cartProvider).requireValue.units, quantity);
    }
    expect(quantities(await cartOf(app)), {'a': 3});
    expect(api.cart, {'a': 3});
  });

  test('a change without internet is saved the next time', () async {
    final app = await open();
    await logIn(app);
    await notifier(app).add(product('a'));
    await cartOf(app);
    api.isOffline = true;
    notifier(app).setQuantity('a', 4);
    expect(quantities(await cartOf(app)), {'a': 4});
    expect(api.cart, {'a': 1});
    await app.read(cartStoreProvider).read();

    api.isOffline = false;
    expect(quantities(await cartOf(await open())), {'a': 4});
    expect(api.cart, {'a': 4});
  });

  test('without internet it can be tried again', () async {
    final app = await open();
    api.isOffline = true;
    await notifier(app).refresh();
    expect(app.read(cartProvider).hasError, isTrue);
    await expectLater(
      notifier(app).add(product('a')),
      throwsA(isA<ApiException>()),
    );
    api.isOffline = false;
    expect(await notifier(app).add(product('a')), isTrue);
  });

  test('logging out leaves no cart on the phone', () async {
    final app = await open();
    await logIn(app);
    await notifier(app).add(product('a'));
    await cartOf(app);
    await app.read(authProvider.notifier).logout();
    expect((await cartOf(app)).items, isEmpty);
    expect((await app.read(cartStoreProvider).read()).lines, isEmpty);
    expect(api.cart, {'a': 1});
  });
}
