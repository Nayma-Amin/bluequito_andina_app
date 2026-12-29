import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/services/session_store.dart';
import 'package:bluequito_andina_app/features/auth/data/auth_repository.dart';
import 'package:bluequito_andina_app/features/auth/model/app_user.dart';

/// The customer who is logged in, or `null` for a visitor.
class AuthNotifier extends StateNotifier<AppUser?> {
  AuthNotifier(this._repository, this._session) : super(null) {
    _session.addListener(_onSessionChanged);
  }

  final AuthRepository _repository;
  final SessionStore _session;

  Future<void> _savingAlerts = Future.value();
  int _alertsToSave = 0;

  /// The last answer of the account, while switches are being saved.
  AppUser? _inAccount;

  /// The API can end the login at any moment. They continue as a visitor.
  void _onSessionChanged() {
    if (_session.token == null) state = null;
  }

  /// Opens the login saved on the phone. Throws an [ApiException] when it
  /// couldn't be checked, and the login stays saved.
  Future<void> restore() async {
    await _session.load();
    if (_session.token == null) return;
    try {
      state = await _repository.me();
    } on ApiException catch (error) {
      if (error.code != ApiException.sessionEnded) rethrow;
    }
  }

  Future<void> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async => _enter(
    await _repository.register(
      name: name,
      phone: phone,
      email: email,
      password: password,
    ),
  );

  Future<void> login({required String email, required String password}) async =>
      _enter(await _repository.login(email: email, password: password));

  Future<void> _enter(LoginAnswer answer) async {
    await _session.save(answer.token);
    state = answer.user;
  }

  Future<void> logout() async {
    // Started first, because it needs the login that is removed next.
    final ended = _repository.logout();
    await _session.clear();
    await ended;
  }

  /// Throws an [ApiException] when it wasn't deleted, and they stay logged in.
  Future<void> deleteAccount() async {
    await _repository.deleteMe();
    await _session.clear();
  }

  /// Throws an [ApiException] when it wasn't saved, and nothing changes.
  Future<void> updateDetails({
    required String name,
    required String phone,
  }) async {
    final saved = await _repository.updateMe({'name': name, 'phone': phone});
    if (mounted) state = state?.copyWith(name: saved.name, phone: saved.phone);
  }

  /// Like [updateDetails]. Earlier orders keep their own address.
  Future<void> updateAddress({
    required String street,
    required String city,
  }) async {
    final saved = await _repository.updateMe({'street': street, 'city': city});
    if (mounted) {
      state = state?.copyWith(street: saved.street, city: saved.city);
    }
  }

  /// The switches move at once. When the change wasn't saved they return to
  /// what the account has, and this throws an [ApiException].
  Future<void> setOrderAlerts(bool value) => _setAlerts({
    'notifyOrders': value,
  }, state?.copyWith(orderAlerts: value));

  Future<void> setOfferAlerts(bool value) => _setAlerts({
    'notifyOffers': value,
  }, state?.copyWith(offerAlerts: value));

  Future<void> _setAlerts(Map<String, bool> changes, AppUser? changed) async {
    if (changed == null) return;
    if (_alertsToSave == 0) _inAccount = state;
    _alertsToSave++;
    state = changed;
    // One after another, so the last tap is what stays saved
    final before = _savingAlerts;
    final done = Completer<void>();
    _savingAlerts = done.future;
    await before;
    try {
      _inAccount = await _repository.updateMe(changes);
    } finally {
      _alertsToSave--;
      done.complete();
      if (mounted && _alertsToSave == 0 && state?.id == changed.id) {
        state = state?.copyWith(
          orderAlerts: _inAccount?.orderAlerts,
          offerAlerts: _inAccount?.offerAlerts,
        );
      }
    }
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    super.dispose();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AppUser?>(
  (ref) => AuthNotifier(
    ref.watch(authRepositoryProvider),
    ref.watch(sessionStoreProvider),
  ),
);

/// True while the customer looks around without an account.
final isGuestProvider = Provider<bool>(
  (ref) => ref.watch(authProvider) == null,
);
