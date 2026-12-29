/// The only cards that can be used while testing, so nobody types a real one.
enum TestCard {
  approved('4242 4242 4242 4242'),
  rejected('4000 0000 0000 0002');

  const TestCard(this.number);

  final String number;

  /// `null` for any other card.
  static TestCard? withNumber(String number) =>
      values.where((card) => card.number == number.trim()).firstOrNull;
}

/// [text] is like "12/28". A card can be used until its month ends.
bool isExpiryValid(String text, DateTime today) {
  final parts = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(text);
  if (parts == null) return false;
  final month = int.parse(parts[1]!);
  final year = 2000 + int.parse(parts[2]!);
  return month >= 1 &&
      month <= 12 &&
      DateTime(year, month + 1).isAfter(today);
}
