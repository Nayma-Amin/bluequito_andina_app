import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Prints the answer of a request in the debug console. The finished app and
/// the tests print nothing.
///
/// What was sent isn't printed, because it can have passwords and codes.
void logAnswer(
  http.BaseRequest request,
  http.Response response,
  Duration time,
) {
  if (!kDebugMode || Platform.environment.containsKey('FLUTTER_TEST')) return;
  final mark = response.statusCode < 400 ? '✅' : '❌';
  debugPrint(
    '$mark ${request.method} ${request.url} → ${response.statusCode} '
    '(${time.inMilliseconds} ms)\n${readableAnswer(response.bodyBytes)}',
  );
}

/// The JSON in separate lines, with the login hidden.
String readableAnswer(List<int> body) {
  final text = utf8.decode(body, allowMalformed: true);
  try {
    final json = _hideLogin(jsonDecode(text));
    return const JsonEncoder.withIndent('  ').convert(json);
  } on FormatException {
    return 'Not JSON: ${text.length > 300 ? text.substring(0, 300) : text}';
  }
}

Object? _hideLogin(Object? json) => switch (json) {
  final Map<String, dynamic> map => {
    for (final MapEntry(:key, :value) in map.entries)
      key: key == 'token' ? '(hidden)' : _hideLogin(value),
  },
  final List<dynamic> list => list.map(_hideLogin).toList(),
  _ => json,
};
