import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/constants/api_urls.dart';
import 'package:bluequito_andina_app/core/models/api_response.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/features/cart/model/cart.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';
import 'package:bluequito_andina_app/features/cart/model/saved_cart.dart';
import 'package:bluequito_andina_app/features/products/data/product_repository.dart';
import 'package:bluequito_andina_app/features/settings/data/settings_repository.dart';

/// The cart of an account is in the andina API. A visitor's is only on the
/// phone, so it's put together here.
class CartRepository {
  const CartRepository(this._api, this._products, this._settings);

  final NetworkCaller _api;
  final ProductRepository _products;
  final SettingsRepository _settings;

  static const _channel = {'channel': 'app'};

  Future<Cart> get() async =>
      _read(await _api.getRequest(AppUrls.cart, query: _channel));

  Future<Cart> save(List<CartLine> lines) async => _read(
    await _api.putRequest(AppUrls.cart, query: _channel, body: _body(lines)),
  );

  /// Joins what they added as a visitor with the cart of their account.
  Future<Cart> merge(List<CartLine> lines) async => _read(
    await _api.postRequest(
      AppUrls.mergeCart,
      query: _channel,
      body: _body(lines),
    ),
  );

  /// A product that andina hid isn't in the answer.
  Future<Cart> forVisitor(List<CartLine> lines) async {
    final settings = await _settings.get();
    final products = await _products.byIds([
      for (final line in lines) line.productId,
    ]);
    final found = {for (final product in products) product.id: product};
    return Cart(
      items: [
        for (final line in lines)
          if (found[line.productId] case final product?)
            CartItem(
              product: product,
              // At least 1, for one that ran out and came back
              quantity: math.min(math.max(line.quantity, 1), product.stock),
              isAvailable: product.isAvailable,
            ),
      ],
      deliveryCost: settings.deliveryCost,
    );
  }

  Map<String, dynamic> _body(List<CartLine> lines) => {
    'items': [
      for (final line in lines)
        {'productId': line.productId, 'quantity': line.quantity},
    ],
  };

  Cart _read(ApiResponse response) =>
      Cart.fromJson(response.data as Map<String, dynamic>);
}

final cartRepositoryProvider = Provider<CartRepository>(
  (ref) => CartRepository(
    ref.watch(networkCallerProvider),
    ref.watch(productRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
  ),
);
