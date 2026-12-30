import 'dart:async';
import 'dart:convert';

import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/core/services/session_store.dart';
import 'package:bluequito_andina_app/core/utils/grouped_digits_formatter.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/checkout/model/test_card.dart';
import 'package:bluequito_andina_app/features/checkout/presentation/providers/checkout_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _product = {
  'id': 'a',
  'name': 'Producto',
  'code': '',
  'presentation': '60 cápsulas',
  'category': {'id': 'c1', 'name': 'Vitaminas'},
  'price': 10,
  'offerPrice': null,
  'stock': 5,
  'images': <String>[],
  'description': '',
  'featured': false,
};

/// Answers like the andina API, with a customer who has 2 units in the cart.
class _Api {
  int units = 2;
  int orders = 0;
  String? startError;

  /// The payment is made, but its answer doesn't arrive.
  bool loseAnswer = false;

  /// Without it, payments are simulated.
  bool hasPayphone = false;

  /// How many questions about a payment don't get an answer.
  int failures = 0;
  final Set<String> released = {};
  final Map<String, int?> payments = {};
  final List<String> calls = [];

  Future<http.Response> answer(http.Request request) async {
    final path = request.url.path.replaceFirst('/api/v1', '');
    calls.add('${request.method} $path');
    final body = request.body.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;

    if (path == '/auth/login') {
      return _ok({
        'token': 'abc',
        'user': {'id': 'u1', 'name': 'María', 'email': 'maria@ejemplo.com'},
      });
    }
    if (path == '/cart') {
      if (request.method == 'PUT') {
        units = ((body['items'] as List).single as Map)['quantity'] as int;
      }
      return _ok({
        'items': [
          if (units > 0)
            {'product': _product, 'quantity': units, 'available': true},
        ],
        'deliveryCost': 3.5,
      });
    }
    if (path == '/checkout') {
      final error = startError ?? (units == 0 ? 'CART_EMPTY' : null);
      if (error != null) return _json(409, {'success': false, 'code': error});
      expect(body, {'channel': 'app', 'expectedTotal': units * 10 + 3.5});
      final id = 'p${payments.length + 1}';
      payments[id] = null;
      return _ok({
        'id': id,
        'payUrl': hasPayphone ? 'https://api.ejemplo.com/pay/$id' : null,
      });
    }

    final id = path.split('/')[2];
    if (path.endsWith('/test-payment')) {
      expect(body.keys, ['approved']);
      if (body['approved'] as bool) {
        payments[id] = 1001 + orders++;
        units = 0;
      }
      if (loseAnswer) throw http.ClientException('off');
    }
    if (path.endsWith('/cancel') && payments[id] == null) released.add(id);
    if (request.method == 'GET' && failures > 0) {
      failures--;
      throw http.ClientException('off');
    }
    return _ok({
      'id': id,
      'status': payments[id] != null
          ? 'paid'
          : released.contains(id)
          ? 'released'
          : 'pending',
      'orderNumber': payments[id],
    });
  }

  http.Response _ok(Object? data) =>
      _json(200, {'success': true, 'data': data});

  http.Response _json(int status, Map<String, dynamic> body) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Api api;
  late ProviderContainer app;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    api = _Api();
    final session = SessionStore();
    app = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sessionStoreProvider.overrideWithValue(session),
        networkCallerProvider.overrideWithValue(
          NetworkCaller(client: MockClient(api.answer), session: session),
        ),
      ],
    );
    await app
        .read(authProvider.notifier)
        .login(email: 'maria@ejemplo.com', password: 'unaclave1');
    await app.read(cartProvider.notifier).refresh();
  });

  tearDown(() => app.dispose());

  Future<int> pay({
    bool approved = true,
    double total = 23.5,
    Future<bool> Function(Uri page)? openPage,
  }) => app
      .read(checkoutProvider)
      .pay(
        total: total,
        approved: approved,
        openPage: openPage ?? (_) async => fail('Payphone was opened'),
      );

  test('an approved payment gives the number of the order', () async {
    expect(await pay(), 1001);
    app.read(cartProvider.notifier).bought();
    expect(app.read(cartProvider).requireValue.items, isEmpty);
    await app.read(cartProvider.notifier).refresh();
    expect(app.read(cartProvider).requireValue.items, isEmpty);
  });

  test('a rejected one creates no order, and can be tried again', () async {
    await expectLater(
      pay(approved: false),
      throwsA(
        isA<NotPaidException>().having(
          (e) => e.message,
          'message',
          contains('rechazada'),
        ),
      ),
    );
    expect(api.orders, 0);
    expect(app.read(checkoutProvider).hasUnanswered, isFalse);
    expect(await pay(), 1001);
  });

  test('nobody pays twice when the answer is lost', () async {
    api.loseAnswer = true;
    await expectLater(pay(), throwsA(isA<ApiException>()));
    expect(app.read(checkoutProvider).hasUnanswered, isTrue);

    api.loseAnswer = false;
    expect(await pay(), 1001);
    expect(api.orders, 1);
    expect(api.payments, hasLength(1));
  });

  test('a lost answer that wasn\'t paid starts again', () async {
    api.loseAnswer = true;
    await expectLater(pay(approved: false), throwsA(isA<ApiException>()));
    api.loseAnswer = false;
    expect(await pay(), 1001);
    expect(api.payments, hasLength(2));
  });

  test('a price that changed stops before paying', () async {
    api.startError = 'PRICE_CHANGED';
    await expectLater(
      pay(),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', 'PRICE_CHANGED'),
      ),
    );
    expect(api.calls.where((call) => call.contains('test-payment')), isEmpty);
  });

  test('the last change of the cart is saved before paying', () async {
    app.read(cartProvider.notifier).setQuantity('a', 3);
    expect(await pay(total: 33.5), 1001);
  });

  group('with Payphone', () {
    setUp(() => api.hasPayphone = true);

    /// What happens in the browser, and then they return to the app.
    Future<bool> Function(Uri) browser(void Function(String id) act) =>
        (page) async {
          act(page.pathSegments.last);
          Timer.run(app.read(checkoutProvider).checkNow);
          return true;
        };

    test('gives the order when Payphone approved it', () async {
      Uri? opened;
      final number = await pay(
        openPage: (page) {
          opened = page;
          return browser((id) => api.payments[id] = 1001)(page);
        },
      );
      expect(number, 1001);
      expect('$opened', 'https://api.ejemplo.com/pay/p1');
      expect(api.calls.where((call) => call.contains('test-payment')), isEmpty);
      expect(app.read(checkoutProvider).hasUnanswered, isFalse);
    });

    test('keeps asking when the connection fails', () async {
      api.failures = 1;
      final checkout = app.read(checkoutProvider);
      final paying = pay(openPage: browser((id) => api.payments[id] = 1001));
      final asking = Timer.periodic(
        const Duration(milliseconds: 5),
        (_) => checkout.checkNow(),
      );
      expect(await paying, 1001);
      asking.cancel();
      expect(api.failures, 0);
    });

    test('a rejected one can be tried again', () async {
      await expectLater(
        pay(openPage: browser(api.released.add)),
        throwsA(isA<NotPaidException>()),
      );
      expect(api.orders, 0);
      expect(
        await pay(openPage: browser((id) => api.payments[id] = 1001)),
        1001,
      );
    });

    test('ends when they cancel, or when the page can\'t open', () async {
      final checkout = app.read(checkoutProvider);
      await expectLater(
        pay(
          openPage: (_) async {
            Timer.run(checkout.cancel);
            return true;
          },
        ),
        throwsA(isA<NotPaidException>()),
      );
      expect(api.released, {'p1'});

      await expectLater(
        pay(openPage: (_) async => false),
        throwsA(
          isA<NotPaidException>().having(
            (e) => e.message,
            'message',
            contains('No pudimos abrir'),
          ),
        ),
      );
      expect(api.released, {'p1', 'p2'});
      expect(checkout.hasUnanswered, isFalse);
    });
  });

  test('numbers are grouped while typing', () {
    const card = GroupedDigitsFormatter(size: 4, separator: ' ', maxDigits: 16);
    const expiry = GroupedDigitsFormatter(size: 2, separator: '/', maxDigits: 4);
    TextEditingValue type(GroupedDigitsFormatter formatter, String text) =>
        formatter.formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          ),
        );

    expect(type(card, '42424').text, '4242 4');
    expect(type(card, '42424').selection.end, 6);
    expect(type(card, '42424242424242429').text, TestCard.approved.number);
    expect(type(expiry, '12').text, '12');
    expect(type(expiry, '1228').text, '12/28');
    expect(type(expiry, '12/').text, '12');
    expect(type(expiry, '').text, '');
  });

  test('only test cards that haven\'t expired are accepted', () {
    expect(TestCard.withNumber('4242 4242 4242 4242'), TestCard.approved);
    expect(TestCard.withNumber('4000 0000 0000 0002'), TestCard.rejected);
    expect(TestCard.withNumber('4111 1111 1111 1111'), isNull);

    final today = DateTime(2026, 12, 29);
    expect(isExpiryValid('12/26', today), isTrue);
    expect(isExpiryValid('11/26', today), isFalse);
    expect(isExpiryValid('13/28', today), isFalse);
    expect(isExpiryValid('12/2', today), isFalse);
  });
}
