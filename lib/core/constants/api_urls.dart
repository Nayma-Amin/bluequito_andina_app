import 'package:flutter/foundation.dart';

/// Addresses of the andina API.
class AppUrls {
  AppUrls._();

  /// Set with `flutter run --dart-define=API_URL=<address>`.
  static const String server = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:5001',
  );

  static const String baseUrl = '$server/api/v1';

  /// Photos saved by the API start with "/" and need its address in front.
  static String fileUrl(String path) =>
      path.startsWith('/') ? '$server$path' : path;

  /// Plain http is only for testing. A build for the stores needs https.
  static void checkServer({
    String address = server,
    bool isRelease = kReleaseMode,
  }) {
    if (isRelease && !address.startsWith('https://')) {
      throw StateError('API_URL must start with https:// in a release build');
    }
  }
}
