import 'dart:convert';

import 'package:bluequito_andina_app/core/constants/api_urls.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/services/api_log.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/core/services/session_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SessionStore session;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    session = SessionStore();
  });

  /// A caller whose requests are answered by [answer], without a network.
  NetworkCaller callerWith(MockClientHandler answer) =>
      NetworkCaller(client: MockClient(answer), session: session);

  http.Response json(int status, Map<String, dynamic> body) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  Matcher failsWith(String code, {String? field}) => throwsA(
    isA<ApiException>()
        .having((e) => e.code, 'code', code)
        .having((e) => e.field, 'field', field),
  );

  test('reads the data, the total and accents', () async {
    late http.Request sent;
    final caller = callerWith((request) async {
      sent = request;
      return json(200, {
        'success': true,
        'meta': {'total': 48},
        'data': [
          {'name': 'Corazón Saludable'},
        ],
      });
    });
    final response = await caller.getRequest(
      '/products',
      query: {'search': 'corazón'},
    );
    expect(sent.url.path, '/api/v1/products');
    expect(sent.url.queryParameters, {'search': 'corazón'});
    expect(sent.headers, isNot(contains('Authorization')));
    expect(response.total, 48);
    expect(response.data[0]['name'], 'Corazón Saludable');
  });

  test('sends the body and the login', () async {
    await session.save('abc');
    late http.Request sent;
    final caller = callerWith((request) async {
      sent = request;
      return json(200, {'success': true, 'data': null});
    });
    await caller.patchRequest('/me', body: {'name': 'María'});
    expect(sent.method, 'PATCH');
    expect(sent.headers['Authorization'], 'Bearer abc');
    expect(jsonDecode(sent.body), {'name': 'María'});
  });

  test('gives the code and the field of an error', () async {
    final caller = callerWith(
      (_) async => json(409, {
        'success': false,
        'code': 'EMAIL_TAKEN',
        'errorMessages': [
          {'path': 'email', 'message': 'This email is already in use'},
        ],
      }),
    );
    await expectLater(
      caller.postRequest('/auth/register', body: {}),
      failsWith('EMAIL_TAKEN', field: 'email'),
    );
  });

  test('an answer that is not from the API is a server error', () async {
    final caller = callerWith((_) async => http.Response('<html>', 502));
    await expectLater(caller.getRequest('/home'), failsWith('SERVER_ERROR'));
  });

  test('no internet has its own error', () async {
    final caller = callerWith((_) async => throw http.ClientException('off'));
    await expectLater(
      caller.getRequest('/home'),
      failsWith(ApiException.noConnection),
    );
  });

  test('an ended session is removed from the phone', () async {
    await session.save('old');
    final caller = callerWith(
      (_) async => json(401, {'success': false, 'code': 'SESSION_ENDED'}),
    );
    await expectLater(caller.getRequest('/me'), failsWith('SESSION_ENDED'));
    expect(session.token, isNull);
  });

  test('a wrong password does not remove the login', () async {
    await session.save('abc');
    final caller = callerWith(
      (_) async => json(401, {'success': false, 'code': 'LOGIN_FAILED'}),
    );
    await expectLater(
      caller.postRequest('/auth/login', body: {}),
      failsWith('LOGIN_FAILED'),
    );
    expect(session.token, 'abc');
  });

  test('the login is still there when the app opens again', () async {
    await session.save('abc');
    final reopened = SessionStore();
    await reopened.load();
    expect(reopened.token, 'abc');
  });

  test('only test builds can use http', () {
    const address = 'http://localhost:5001';
    expect(
      () => AppUrls.checkServer(address: address, isRelease: true),
      throwsStateError,
    );
    AppUrls.checkServer(address: address, isRelease: false);
    AppUrls.checkServer(address: 'https://api.ejemplo.com', isRelease: true);
  });

  test('photos from the API get its address', () {
    expect(
      AppUrls.fileUrl('/uploads/a.png'),
      '${AppUrls.server}/uploads/a.png',
    );
    expect(AppUrls.fileUrl('https://x.com/a.png'), 'https://x.com/a.png');
  });

  test('the debug console never shows the login', () {
    final text = readableAnswer(
      utf8.encode('{"data":{"token":"secreto","user":{"name":"María"}}}'),
    );
    expect(text, isNot(contains('secreto')));
    expect(text, contains('María'));
    expect(readableAnswer(utf8.encode('<html>')), 'Not JSON: <html>');
  });
}
