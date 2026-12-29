class Routes {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String recover = '/recover';

  // Tabs
  static const String home = '/home';
  static const String categories = '/categories';
  static const String orders = '/orders';
  static const String profile = '/profile';

  // Inside the tab shell
  static const String productList = '/categories/list';

  // Full screen, outside the tab shell
  static const String product = '/product';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String notifications = '/notifications';
  static const String terms = '/terms';
  static const String privacy = '/privacy';

  /// Login that continues to [next] afterwards.
  static String loginThen(String next, {bool register = false}) =>
      '$welcome?next=$next${register ? '&register=1' : ''}';

  static String productDetail(String id) => '$product/$id';
  static String orderStatus(String number) => '$orders/$number';
  static String categoryProducts(String categoryId) =>
      '$productList?category=$categoryId';
}
