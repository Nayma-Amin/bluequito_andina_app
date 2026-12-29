import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bluequito_andina_app/core/constants/api_urls.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/models/api_response.dart';
import 'package:bluequito_andina_app/core/services/api_log.dart';
import 'package:bluequito_andina_app/core/services/session_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// Calls the andina API. Every failure is an [ApiException].
///
/// What is sent is never logged: it has passwords and the login. Answers are
/// printed only while testing, by [logAnswer].
class NetworkCaller {
  NetworkCaller({required this.client, required this.session});

  static const _timeout = Duration(seconds: 15);

  final http.Client client;
  final SessionStore session;

  Future<ApiResponse> getRequest(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<ApiResponse> postRequest(
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) => _send('POST', path, query: query, body: body);

  Future<ApiResponse> putRequest(
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) => _send('PUT', path, query: query, body: body);

  Future<ApiResponse> patchRequest(String path, {Map<String, dynamic>? body}) =>
      _send('PATCH', path, body: body);

  Future<ApiResponse> deleteRequest(String path) => _send('DELETE', path);

  Future<ApiResponse> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final token = session.token;
    final url = Uri.parse(
      '${AppUrls.baseUrl}$path',
    ).replace(queryParameters: query);
    final request = http.Request(method, url);
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    final watch = Stopwatch()..start();
    try {
      response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_timeout);
    } on TimeoutException catch (error) {
      throw _noConnection(error);
    } on http.ClientException catch (error) {
      throw _noConnection(error);
    } on IOException catch (error) {
      throw _noConnection(error);
    }

    logAnswer(request, response, watch.elapsed);

    try {
      return _read(response);
    } on ApiException catch (error) {
      // Unless they logged in again while this request was on its way
      if (error.code == ApiException.sessionEnded && session.token == token) {
        await session.clear();
      }
      rethrow;
    }
  }

  /// Says why in the debug console. Never the body or the login.
  ApiException _noConnection(Object error) {
    if (kDebugMode) {
      debugPrint('Can\'t reach the API at ${AppUrls.server}: $error');
    }
    return const ApiException(ApiException.noConnection);
  }

  ApiResponse _read(http.Response response) {
    final dynamic json;
    try {
      json = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException(ApiException.serverError);
    }

    if (json case {
      'success': true,
      'data': final data,
    } when response.statusCode < 300) {
      final meta = json['meta'];
      return ApiResponse(
        data: data,
        total: meta is Map ? meta['total'] as int? : null,
      );
    }
    if (json case {'code': final String code}) {
      final field = switch (json['errorMessages']) {
        [{'path': final String path}, ...] when path.isNotEmpty => path,
        _ => null,
      };
      throw ApiException(code, field: field);
    }
    throw const ApiException(ApiException.serverError);
  }
}

final networkCallerProvider = Provider<NetworkCaller>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return NetworkCaller(
    client: client,
    session: ref.watch(sessionStoreProvider),
  );
});
