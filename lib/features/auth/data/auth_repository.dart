import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/constants/api_urls.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/features/auth/model/app_user.dart';

typedef LoginAnswer = ({String token, AppUser user});

/// Accounts in the andina API.
class AuthRepository {
  const AuthRepository(this._api);

  final NetworkCaller _api;

  Future<LoginAnswer> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) => _enter(AppUrls.register, {
    'name': name,
    'phone': phone,
    'email': email,
    'password': password,
  });

  Future<LoginAnswer> login({
    required String email,
    required String password,
  }) => _enter(AppUrls.login, {'email': email, 'password': password});

  Future<LoginAnswer> _enter(String url, Map<String, dynamic> body) async {
    final response = await _api.postRequest(url, body: body);
    final data = response.data as Map<String, dynamic>;
    return (
      token: data['token'] as String,
      user: AppUser.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  /// Emails a 6-digit code. The answer is the same without an account.
  Future<void> requestCode(String email) =>
      _api.postRequest(AppUrls.forgotPassword, body: {'email': email});

  /// Saves the new password and ends every earlier login.
  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
  }) => _api.postRequest(
    AppUrls.resetPassword,
    body: {'email': email, 'code': code, 'password': password},
  );

  Future<AppUser> me() async {
    final response = await _api.getRequest(AppUrls.me);
    return AppUser.fromJson(response.data as Map<String, dynamic>);
  }

  /// Only what is sent changes.
  Future<AppUser> updateMe(Map<String, dynamic> changes) async {
    final response = await _api.patchRequest(AppUrls.me, body: changes);
    return AppUser.fromJson(response.data as Map<String, dynamic>);
  }

  /// Deletes the account for good.
  Future<void> deleteMe() => _api.deleteRequest(AppUrls.me);

  /// Without internet the phone still forgets the login, and the session in
  /// the backend ends later on its own date.
  Future<void> logout() async {
    try {
      await _api.postRequest(AppUrls.logout);
    } on ApiException {
      return;
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(networkCallerProvider)),
);
