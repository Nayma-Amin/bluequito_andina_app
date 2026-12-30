import 'dart:convert';

import 'package:bluequito_andina_app/core/constants/api_urls.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/core/services/session_store.dart';
import 'package:bluequito_andina_app/core/utils/validations.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/auth/data/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _user = {
  'id': '1',
  'role': 'customer',
  'name': 'María Ejemplo',
  'email': 'maria@ejemplo.com',
  'phone': '099 000 0000',
  'street': null,
  'city': null,
  'notifyOrders': true,
  'notifyOffers': false,
};

http.Response _json(int status, Map<String, dynamic> body) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

http.Response _ok(Object? data) =>
    _json(200, {'success': true, 'data': data});

http.Response _error(int status, String code) =>
    _json(status, {'success': false, 'code': code});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  /// The app just opened, with an API that gives [answer].
  ProviderContainer appWith(MockClientHandler answer) {
    final session = SessionStore();
    final container = ProviderContainer(
      overrides: [
        sessionStoreProvider.overrideWithValue(session),
        networkCallerProvider.overrideWithValue(
          NetworkCaller(client: MockClient(answer), session: session),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> logIn(ProviderContainer app) => app
      .read(authProvider.notifier)
      .login(email: 'maria@ejemplo.com', password: 'unaclave1');

  Future<String?> savedLogin() async {
    final session = SessionStore();
    await session.load();
    return session.token;
  }

  test('a new customer registers and is logged in', () async {
    late http.Request sent;
    final app = appWith((request) async {
      sent = request;
      return _ok({'token': 'abc', 'user': _user});
    });
    expect(app.read(isGuestProvider), isTrue);

    await app
        .read(authProvider.notifier)
        .register(
          name: 'María Ejemplo',
          phone: '099 000 0000',
          email: 'maria@ejemplo.com',
          password: 'unaclave1',
        );
    expect(sent.url.path, '/api/v1/auth/register');
    expect(jsonDecode(sent.body), {
      'name': 'María Ejemplo',
      'phone': '099 000 0000',
      'email': 'maria@ejemplo.com',
      'password': 'unaclave1',
    });
    expect(app.read(isGuestProvider), isFalse);
    expect(app.read(authProvider)?.firstName, 'María');
    expect(app.read(authProvider)?.hasAddress, isFalse);
    expect(await savedLogin(), 'abc');
  });

  test('a wrong password leaves them as a visitor', () async {
    final app = appWith((_) async => _error(401, 'LOGIN_FAILED'));
    await expectLater(logIn(app), throwsA(isA<ApiException>()));
    expect(app.read(isGuestProvider), isTrue);
    expect(await savedLogin(), isNull);
  });

  test('they are still logged in when the app opens again', () async {
    await SessionStore().save('abc');
    late http.Request sent;
    final app = appWith((request) async {
      sent = request;
      return _ok(_user);
    });
    await app.read(authProvider.notifier).restore();
    expect(sent.headers['Authorization'], 'Bearer abc');
    expect(app.read(authProvider)?.name, 'María Ejemplo');
  });

  test('without a saved login the API is not called', () async {
    final app = appWith((_) async => fail('No request was expected'));
    await app.read(authProvider.notifier).restore();
    expect(app.read(isGuestProvider), isTrue);
  });

  test('a login that ended opens the app as a visitor', () async {
    await SessionStore().save('old');
    final app = appWith((_) async => _error(401, 'SESSION_ENDED'));
    await app.read(authProvider.notifier).restore();
    expect(app.read(isGuestProvider), isTrue);
    expect(await savedLogin(), isNull);
  });

  test('without internet the saved login is kept', () async {
    await SessionStore().save('abc');
    final app = appWith((_) async => throw http.ClientException('off'));
    await expectLater(
      app.read(authProvider.notifier).restore(),
      throwsA(isA<ApiException>()),
    );
    expect(await savedLogin(), 'abc');
  });

  test('a login that ends while using the app makes them a visitor', () async {
    final app = appWith(
      (request) async => request.url.path.endsWith('/login')
          ? _ok({'token': 'abc', 'user': _user})
          : _error(401, 'SESSION_ENDED'),
    );
    await logIn(app);
    expect(app.read(isGuestProvider), isFalse);
    await expectLater(
      app.read(networkCallerProvider).getRequest(AppUrls.orders),
      throwsA(isA<ApiException>()),
    );
    expect(app.read(isGuestProvider), isTrue);
  });

  test('logging out ends the session, also without internet', () async {
    http.Request? logout;
    final app = appWith((request) async {
      if (request.url.path.endsWith('/login')) {
        return _ok({'token': 'abc', 'user': _user});
      }
      logout = request;
      throw http.ClientException('off');
    });
    await logIn(app);
    await app.read(authProvider.notifier).logout();
    expect(logout?.url.path, '/api/v1/auth/logout');
    expect(logout?.headers['Authorization'], 'Bearer abc');
    expect(app.read(isGuestProvider), isTrue);
    expect(await savedLogin(), isNull);
  });

  group('the profile', () {
    var isOffline = false;
    late Map<String, dynamic> saved;

    setUp(() {
      isOffline = false;
      saved = {..._user};
    });

    Future<ProviderContainer> loggedIn() async {
      final app = appWith((request) async {
        if (request.url.path.endsWith('/login')) {
          return _ok({'token': 'abc', 'user': saved});
        }
        if (isOffline) throw http.ClientException('off');
        expect(request.method, 'PATCH');
        expect(request.url.path, '/api/v1/me');
        saved.addAll(jsonDecode(request.body) as Map<String, dynamic>);
        return _ok(saved);
      });
      await logIn(app);
      return app;
    }

    test('saves the details and the address in the account', () async {
      final app = await loggedIn();
      final auth = app.read(authProvider.notifier);
      await auth.updateDetails(name: 'Ana Vega', phone: '098 000 0000');
      await auth.updateAddress(street: 'Av. Ejemplo 1', city: 'Quito');
      expect(saved, containsPair('name', 'Ana Vega'));
      expect(saved, containsPair('phone', '098 000 0000'));
      expect(saved, containsPair('street', 'Av. Ejemplo 1'));
      expect(saved, containsPair('city', 'Quito'));
      final user = app.read(authProvider)!;
      expect(user.name, 'Ana Vega');
      expect(user.hasAddress, isTrue);
    });

    test('keeps the earlier details when they weren\'t saved', () async {
      final app = await loggedIn();
      isOffline = true;
      await expectLater(
        app
            .read(authProvider.notifier)
            .updateDetails(name: 'Ana', phone: '098 000 0000'),
        throwsA(isA<ApiException>()),
      );
      expect(app.read(authProvider)?.name, 'María Ejemplo');
    });

    test('a switch moves at once, and the last tap stays saved', () async {
      final app = await loggedIn();
      final auth = app.read(authProvider.notifier);
      final taps = [
        for (final value in [true, false, true]) auth.setOfferAlerts(value),
      ];
      expect(app.read(authProvider)?.offerAlerts, isTrue);
      await Future.wait(taps);
      expect(app.read(authProvider)?.offerAlerts, isTrue);
      expect(saved['notifyOffers'], isTrue);
      expect(saved['notifyOrders'], isTrue);
    });

    test('a switch returns when it wasn\'t saved', () async {
      final app = await loggedIn();
      isOffline = true;
      final auth = app.read(authProvider.notifier);
      final taps = [
        for (final value in [false, true, false])
          expectLater(
            auth.setOrderAlerts(value),
            throwsA(isA<ApiException>()),
          ),
      ];
      expect(app.read(authProvider)?.orderAlerts, isFalse);
      await Future.wait(taps);
      expect(app.read(authProvider)?.orderAlerts, isTrue);
    });
  });

  test('deleting the account logs them out, only when it worked', () async {
    var isOffline = true;
    late http.Request sent;
    final app = appWith((request) async {
      if (request.url.path.endsWith('/login')) {
        return _ok({'token': 'abc', 'user': _user});
      }
      if (isOffline) throw http.ClientException('off');
      sent = request;
      return _ok(null);
    });
    await logIn(app);
    final auth = app.read(authProvider.notifier);
    await expectLater(auth.deleteAccount(), throwsA(isA<ApiException>()));
    expect(app.read(isGuestProvider), isFalse);
    expect(await savedLogin(), 'abc');

    isOffline = false;
    await auth.deleteAccount();
    expect(sent.method, 'DELETE');
    expect(sent.url.path, '/api/v1/me');
    expect(app.read(isGuestProvider), isTrue);
    expect(await savedLogin(), isNull);
  });

  test('asks for a code and saves the new password', () async {
    final sent = <String, dynamic>{};
    final app = appWith((request) async {
      sent[request.url.path] = jsonDecode(request.body);
      return _ok(null);
    });
    final repository = app.read(authRepositoryProvider);
    await repository.requestCode('maria@ejemplo.com');
    await repository.resetPassword(
      email: 'maria@ejemplo.com',
      code: '012345',
      password: 'unaclave2',
    );
    expect(sent, {
      '/api/v1/auth/forgot-password': {'email': 'maria@ejemplo.com'},
      '/api/v1/auth/reset-password': {
        'email': 'maria@ejemplo.com',
        'code': '012345',
        'password': 'unaclave2',
      },
    });
  });

  test('a wrong code asks for another one', () async {
    final app = appWith((_) async => _error(400, 'CODE_INVALID'));
    await expectLater(
      app
          .read(authRepositoryProvider)
          .resetPassword(
            email: 'maria@ejemplo.com',
            code: '000000',
            password: 'unaclave2',
          ),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'El código no es válido. Pide otro.',
        ),
      ),
    );
  });

  test('the registration fields are checked', () {
    expect(Validation.validateName(' M '), isNotNull);
    expect(Validation.validateName('María'), isNull);
    expect(Validation.validatePhone('12345'), isNotNull);
    expect(Validation.validatePhone('099 abc 0000'), isNotNull);
    expect(Validation.validatePhone('+593 99 000 0000'), isNull);
    expect(Validation.validateEmail('maria@ejemplo'), isNotNull);
    expect(Validation.validateEmail(' maria@ejemplo.com '), isNull);
    expect(Validation.validateCode('01234'), isNotNull);
    expect(Validation.validateCode('012345'), isNull);
    expect(Validation.validatePassword('1234567'), isNotNull);
    expect(Validation.validatePassword('12345678'), isNull);
  });
}
