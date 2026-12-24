class Validation {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? validateRequired(String value, String field) =>
      value.trim().isEmpty ? 'Escribe $field' : null;

  static String? validateEmail(String value) => _email.hasMatch(value.trim())
      ? null
      : 'Escribe un correo electrónico válido';

  static String? validatePassword(String value) => value.length < 8
      ? 'La contraseña debe tener al menos 8 caracteres'
      : null;
}
