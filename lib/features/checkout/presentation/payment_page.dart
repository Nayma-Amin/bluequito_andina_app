import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Payphone's card page. It has to open in the phone's browser: Payphone
/// doesn't allow it inside a WebView.
abstract final class PaymentPage {
  /// Opens over the app. False when the phone can't.
  static Future<bool> open(Uri page) async {
    try {
      return await launchUrl(page, mode: LaunchMode.inAppBrowserView);
    } on PlatformException {
      return false;
    }
  }

  /// On Android the customer closes it.
  static Future<void> close() async {
    if (await supportsCloseForLaunchMode(LaunchMode.inAppBrowserView)) {
      await closeInAppWebView();
    }
  }
}
