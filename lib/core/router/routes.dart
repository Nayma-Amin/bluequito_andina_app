class Routes {
  static const String welcome = '/welcome';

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

  static String productDetail(String id) => '$product/$id';
  static String orderStatus(String id) => '$orders/$id';
  static String categoryProducts(String category) =>
      '$productList?category=$category';
}
