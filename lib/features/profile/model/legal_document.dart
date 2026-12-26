/// Legal texts opened from the profile.
// TODO(content): headings only. Replace with the final texts from andina.
enum LegalDocument {
  terms('Términos y condiciones', [
    ('Uso de la app', 'Quién puede usar la app y cómo funciona la cuenta.'),
    ('Pedidos y precios', 'Cómo se confirma un pedido y qué incluye el precio.'),
    ('Pagos', 'Formas de pago y qué pasa si un pago no se aprueba.'),
    ('Envíos', 'Zonas de entrega, costo y tiempos.'),
    ('Cambios y devoluciones', 'Cuándo y cómo pedir un cambio o reembolso.'),
    ('Contacto', 'Cómo comunicarse con andina.'),
  ]),
  privacy('Política de privacidad', [
    ('Datos que recopilamos', 'Qué datos pedimos para la cuenta y los pedidos.'),
    ('Cómo usamos tus datos', 'Para qué se usa cada dato.'),
    ('Con quién los compartimos', 'Empresas de pago, envío y otros servicios.'),
    ('Cuánto tiempo los guardamos', 'Qué se conserva y durante cuánto tiempo.'),
    ('Tus derechos', 'Cómo ver, corregir o eliminar tus datos.'),
    ('Contacto', 'A quién escribir sobre tu privacidad.'),
  ]);

  const LegalDocument(this.title, this.sections);

  final String title;
  final List<(String heading, String text)> sections;
}
