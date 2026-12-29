import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:bluequito_andina_app/features/cart/model/saved_cart.dart';

/// Keeps the cart on the phone after closing the app. When the phone can't,
/// the cart still works until then.
class CartStore {
  static const _storage = FlutterSecureStorage();
  static const _key = 'cart';

  /// Quick changes are saved one after another, so the last one stays.
  Future<void> _lastWrite = Future.value();

  Future<SavedCart> read() async {
    await _lastWrite;
    try {
      final text = await _storage.read(key: _key);
      if (text == null) return const SavedCart();
      return SavedCart.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } catch (_) {
      return const SavedCart();
    }
  }

  Future<void> write(SavedCart cart) => _lastWrite = _lastWrite.then((_) async {
    try {
      await _storage.write(key: _key, value: jsonEncode(cart.toJson()));
    } catch (_) {
      return;
    }
  });
}

final cartStoreProvider = Provider<CartStore>((ref) => CartStore());
