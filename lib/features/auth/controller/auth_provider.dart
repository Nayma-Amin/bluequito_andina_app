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

  // TODO(profile): save these four in the backend.
  void updateDetails({required String name, required String phone}) {
    state = state?.copyWith(name: name, phone: phone);
  }

  void updateAddress({required String street, required String city}) {
    state = state?.copyWith(street: street, city: city);
  }

  void setOrderAlerts(bool value) =>
      state = state?.copyWith(orderAlerts: value);

  void setOfferAlerts(bool value) =>
      state = state?.copyWith(offerAlerts: value);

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
