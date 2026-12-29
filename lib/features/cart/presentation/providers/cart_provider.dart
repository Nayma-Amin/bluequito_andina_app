import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/cart/data/cart_repository.dart';
import 'package:bluequito_andina_app/features/cart/data/cart_store.dart';
import 'package:bluequito_andina_app/features/cart/model/cart.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';
import 'package:bluequito_andina_app/features/cart/model/saved_cart.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';

/// The cart of one person, or of the visitor.
///
/// A change is shown at once and kept on the phone. With an account it's then
/// saved in the backend, and its answer has today's prices and stock.
class CartNotifier extends StateNotifier<AsyncValue<Cart>> {
  CartNotifier(this._repository, this._store, this._userId)
    : super(const AsyncLoading()) {
    refresh();
  }

  final CartRepository _repository;
  final CartStore _store;
  final String? _userId;

  SavedCart? _saved;
  Future<void>? _refreshing;

  /// How many changes they made, to know if an answer is already old.
  int _changes = 0;

  /// Loads the cart again, or saves the changes that are still pending.
  Future<void> refresh() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  void retry() {
    state = const AsyncLoading();
    refresh();
  }

  Future<void> _refresh() async {
    _saved ??= await _openSaved();
    if (!mounted) return;
    int changes;
    do {
      changes = _changes;
      final saved = _saved!;
      final Cart answer;
      try {
        answer = await _ask(saved);
      } catch (error, stack) {
        if (!mounted) return;
        if (!state.hasValue) {
          state = AsyncError(error, stack);
        } else if (saved.isPending && error is ApiException) {
          ToastManager.show(error.message);
        }
        return;
      }
      if (!mounted) return;
      if (changes == _changes) _show(answer);
    } while (changes != _changes);
  }

  /// Somebody else's cart isn't used, and doesn't stay on the phone.
  Future<SavedCart> _openSaved() async {
    final saved = await _store.read();
    if (saved.userId == null || saved.userId == _userId) return saved;
    _store.write(const SavedCart());
    return const SavedCart();
  }

  Future<Cart> _ask(SavedCart saved) {
    if (_userId == null) return _repository.forVisitor(saved.lines);
    if (saved.userId == null && saved.lines.isNotEmpty) {
      return _repository.merge(saved.lines);
    }
    return saved.isPending
        ? _repository.save(saved.lines)
        : _repository.get();
  }

  /// Compares [answer] with what they saw before.
  void _show(Cart answer) {
    final lines = {for (final line in _saved!.lines) line.productId: line};
    final shown = {
      for (final item in state.value?.items ?? const <CartItem>[])
        item.product.id: item,
    };
    final cart = answer.withItems([
      for (final item in answer.items)
        _withNotices(item, lines[item.product.id], shown[item.product.id]),
    ]);
    if (_userId == null && cart.items.length < lines.length) {
      ToastManager.show('Un producto de tu carrito ya no está disponible');
    }
    state = AsyncData(cart);
    _keep(cart, isPending: false);
  }

  CartItem _withNotices(CartItem item, CartLine? line, CartItem? shown) {
    if (line == null) return item;
    return item.withNotices(
      priceBefore: line.price == item.product.price ? null : line.price,
      wasLowered:
          item.quantity < line.quantity ||
          (shown != null &&
              shown.wasLowered &&
              shown.quantity == item.quantity),
    );
  }

  void _keep(Cart cart, {required bool isPending}) {
    final saved = SavedCart(
      userId: _userId,
      isPending: isPending,
      lines: [
        for (final item in cart.items)
          (
            productId: item.product.id,
            quantity: item.quantity,
            price: item.priceBefore ?? item.product.price,
          ),
      ],
    );
    _saved = saved;
    _store.write(saved);
  }

  void _change(List<CartItem> Function(List<CartItem> items) change) {
    final before = state.value;
    if (before == null) return;
    final cart = before.withItems(change(before.items));
    _changes++;
    state = AsyncData(cart);
    _keep(cart, isPending: _userId != null);
    if (_userId != null) refresh();
  }

  /// Never adds more than the stock. Returns false when some didn't fit, and
  /// throws when the cart couldn't be opened.
  Future<bool> add(Product product, {int quantity = 1}) async {
    if (!state.hasValue) await refresh();
    // They logged in or out in the meantime
    if (!mounted) throw const ApiException(ApiException.serverError);
    if (state.error case final error? when !state.hasValue) throw error;

    final inCart = state.requireValue.items
        .where((item) => item.product.id == product.id && item.isAvailable)
        .firstOrNull;
    final wanted = (inCart?.quantity ?? 0) + quantity;
    final item = CartItem(
      product: product,
      quantity: math.min(wanted, product.stock),
    );
    if (item.quantity > 0) {
      _change(
        (items) => items.any((other) => other.product.id == product.id)
            ? [
                for (final other in items)
                  if (other.product.id == product.id) item else other,
              ]
            : [...items, item],
      );
    }
    return item.quantity == wanted;
  }

  void setQuantity(String productId, int quantity) => _change(
    (items) => [
      for (final item in items)
        if (item.product.id == productId) item.withQuantity(quantity) else item,
    ],
  );

  void remove(String productId) => _change(
    (items) => items.where((item) => item.product.id != productId).toList(),
  );

  /// The account has to have the last changes before paying.
  Future<void> saveChanges() async {
    if (_saved?.isPending ?? false) await refresh();
    if (_saved?.isPending ?? false) {
      throw const ApiException(ApiException.noConnection);
    }
  }

  /// The backend already emptied it.
  void bought() {
    if (!mounted) return;
    final cart = state.value;
    if (cart == null) return;
    final empty = cart.withItems(const []);
    _changes++;
    state = AsyncData(empty);
    _keep(empty, isPending: false);
  }

  /// They read what changed, so it isn't said again.
  void noticesSeen() {
    if (!mounted) return;
    final cart = state.value;
    if (cart == null || cart.items.every((item) => item.notices.isEmpty)) {
      return;
    }
    final seen = cart.withItems([
      for (final item in cart.items) item.withNotices(),
    ]);
    state = AsyncData(seen);
    _keep(seen, isPending: _saved?.isPending ?? false);
  }
}

/// Starts again when somebody logs in or out.
final cartProvider = StateNotifierProvider<CartNotifier, AsyncValue<Cart>>(
  (ref) => CartNotifier(
    ref.watch(cartRepositoryProvider),
    ref.watch(cartStoreProvider),
    ref.watch(authProvider.select((user) => user?.id)),
  ),
);
