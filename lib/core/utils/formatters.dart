class Formatters {
  static const _months = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun', //
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];

  static String price(double value) => '\$${value.toStringAsFixed(2)}';

  static String date(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  static String shortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';

  static String items(int count) =>
      count == 1 ? '1 artículo' : '$count artículos';

  static String units(int count) =>
      count == 1 ? '1 unidad' : '$count unidades';

  static String products(int count) =>
      count == 1 ? '1 producto' : '$count productos';
}
