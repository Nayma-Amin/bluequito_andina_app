import 'package:flutter_riverpod/legacy.dart';
import 'package:bluequito_andina_app/features/auth/model/app_user.dart';

// TODO(auth): sample user. Replace with the session from the backend.
const _sampleUser = AppUser(
  name: 'María Ejemplo',
  email: 'maria@ejemplo.com',
  phone: '099 000 0000',
  street: 'Av. Ejemplo 123',
  city: 'Quito, Pichincha',
);

class AuthNotifier extends StateNotifier<AppUser> {
  AuthNotifier() : super(_sampleUser);

  void updateDetails({required String name, required String phone}) {
    state = state.copyWith(name: name, phone: phone);
  }

  void updateAddress({required String street, required String city}) {
    state = state.copyWith(street: street, city: city);
  }

  void setOrderAlerts(bool value) => state = state.copyWith(orderAlerts: value);

  void setOfferAlerts(bool value) => state = state.copyWith(offerAlerts: value);
}

final authProvider = StateNotifierProvider<AuthNotifier, AppUser>(
  (ref) => AuthNotifier(),
);

/// True while the customer looks around without an account.
// TODO(auth): replace with the real session once the backend is ready.
final isGuestProvider = StateProvider<bool>((ref) => false);
