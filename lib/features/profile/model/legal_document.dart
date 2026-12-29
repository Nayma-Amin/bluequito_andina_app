import 'package:bluequito_andina_app/features/settings/model/store_settings.dart';

/// Legal texts opened from the profile. andina writes them in the panel.
enum LegalDocument {
  terms('Términos y condiciones'),
  privacy('Política de privacidad');

  const LegalDocument(this.title);

  final String title;

  String textIn(StoreSettings settings) => switch (this) {
    terms => settings.terms,
    privacy => settings.privacy,
  };
}

typedef LegalLine = ({String text, bool isHeading});

/// Separates [text] into lines. A short one that starts with a number, such
/// as "2. Pagos", is a heading.
List<LegalLine> legalLines(String text) => [
  for (final line in text.split('\n').map((line) => line.trim()))
    if (line.isNotEmpty)
      (
        text: line,
        isHeading: line.length <= 70 && RegExp(r'^\d+\.\s').hasMatch(line),
      ),
];
