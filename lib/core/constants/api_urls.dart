/// andina API endpoints.
///
/// Swagger: https://andina-api.103-161-9-21.sslip.io/api-docs
class AppUrls {
  AppUrls._();

  // TODO(api): switch to the client's server once it is ready.
  /// The team's test server. For the API on this computer, change it to
  /// 'http://localhost:5001'. Photos (e.g. `/uploads/...`) are served from
  /// here, not from /api/v1.
  static const String fileBaseUrl = 'https://andina-api.103-161-9-21.sslip.io';

  static const String baseUrl = '$fileBaseUrl/api/v1';

  static String fileUrl(String path) =>
      path.startsWith('http') ? path : '$fileBaseUrl$path';

  // ── Auth ────────────────────────────────────────────────────────────
  static const String register = '$baseUrl/auth/register';
  static const String login = '$baseUrl/auth/login';
  static const String logout = '$baseUrl/auth/logout';
  static const String forgotPassword = '$baseUrl/auth/forgot-password';
  static const String resetPassword = '$baseUrl/auth/reset-password';

  // ── User ────────────────────────────────────────────────────────────
  static const String me = '$baseUrl/me';

  // ── Shop ────────────────────────────────────────────────────────────
  static const String home = '$baseUrl/home';
  static const String categories = '$baseUrl/categories';
  static const String products = '$baseUrl/products';
  static String product(String id) => '$baseUrl/products/$id';

  // ── Cart ────────────────────────────────────────────────────────────
  static const String cart = '$baseUrl/cart';
  static const String mergeCart = '$baseUrl/cart/merge';

  // ── Checkout ────────────────────────────────────────────────────────
  static const String checkout = '$baseUrl/checkout';
  static String checkoutById(String id) => '$baseUrl/checkout/$id';

  static String cancelCheckout(String id) => '$baseUrl/checkout/$id/cancel';

  /// Only while testing.
  static String testPayment(String id) => '$baseUrl/checkout/$id/test-payment';

  // ── Orders ──────────────────────────────────────────────────────────
  static const String orders = '$baseUrl/orders';
  static String order(String number) => '$baseUrl/orders/$number';

  // ── Notifications ───────────────────────────────────────────────────
  static const String notifications = '$baseUrl/notifications';

  // ── Settings ────────────────────────────────────────────────────────
  /// Delivery cost, WhatsApp number and legal texts.
  static const String settings = '$baseUrl/settings';
}
