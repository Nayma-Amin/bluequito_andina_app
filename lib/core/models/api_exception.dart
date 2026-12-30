/// Any failed request: an error from the API, or no connection.
class ApiException implements Exception {
  const ApiException(this.code, {this.field});

  /// The phone couldn't reach the API.
  static const String noConnection = 'NO_CONNECTION';
  static const String serverError = 'SERVER_ERROR';
  static const String sessionEnded = 'SESSION_ENDED';

  /// Codes from section 5 of System_Design.md, or [noConnection].
  final String code;

  /// The field the error is about, if any.
  final String? field;

  /// What the customer sees.
  String get message => switch (code) {
    noConnection => 'No pudimos conectar. Revisa tu internet.',
    'VALIDATION' => 'Revisa los datos e inténtalo otra vez.',
    'CODE_INVALID' => 'El código no es válido. Pide otro.',
    'LOGIN_FAILED' => 'Correo o contraseña incorrectos.',
    sessionEnded => 'Ingresa otra vez para continuar.',
    'EMAIL_TAKEN' => 'Este correo ya tiene una cuenta.',
    'NOT_FOUND' => 'No encontramos lo que buscas.',
    'OUT_OF_STOCK' => 'Un producto ya no está disponible.',
    'PRICE_CHANGED' => 'Un precio cambió. Revisa tu carrito.',
    'CART_EMPTY' => 'Tu carrito está vacío.',
    'ADDRESS_MISSING' => 'Agrega tu dirección de entrega.',
    'PAYMENT_IN_PROGRESS' =>
      'Estamos revisando tu pago anterior. Espera un minuto.',
    'PAYMENT_UNAVAILABLE' =>
      'No pudimos conectar con Payphone. No te cobramos.',
    'TOO_MANY_REQUESTS' => 'Espera unos minutos e inténtalo otra vez.',
    _ => 'Algo salió mal. Inténtalo otra vez.',
  };

  @override
  String toString() => 'ApiException($code)';
}
