class Validation {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static final _phone = RegExp(r'^\+?[\d\s()-]{7,20}$');

  static String? validateRequired(String value, String field) =>
      value.trim().isEmpty ? 'Escribe $field' : null;

  static String? validateName(String value) =>
      value.trim().length < 2 ? 'Escribe tu nombre completo' : null;

  static String? validatePhone(String value) => _phone.hasMatch(value.trim())
      ? null
      : 'Escribe un teléfono válido';

  static String? validateEmail(String value) => _email.hasMatch(value.trim())
      ? null
      : 'Escribe un correo electrónico válido';

  static String? validateCode(String value) => value.length == 6
      ? null
      : 'Escribe los 6 números del código';

  static String? validatePassword(String value) => value.length < 8
      ? 'La contraseña debe tener al menos 8 caracteres'
      : null;
}
