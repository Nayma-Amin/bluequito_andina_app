import 'dart:math' as math;

import 'package:flutter/services.dart';

/// Keeps only numbers and separates them in groups while typing, such as
/// "4242 4242" or "12/28".
class GroupedDigitsFormatter extends TextInputFormatter {
  const GroupedDigitsFormatter({
    required this.size,
    required this.separator,
    required this.maxDigits,
  });

  final int size;
  final String separator;
  final int maxDigits;

  static final _notDigit = RegExp(r'\D');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final all = text.replaceAll(_notDigit, '');
    final digits = all.substring(0, math.min(all.length, maxDigits));
    final grouped = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % size == 0) grouped.write(separator);
      grouped.write(digits[i]);
    }

    // The cursor stays after the same number
    final cursor = newValue.selection.end.clamp(0, text.length);
    final before = math.min(
      text.substring(0, cursor).replaceAll(_notDigit, '').length,
      digits.length,
    );
    final separators = before == 0 ? 0 : (before - 1) ~/ size;
    return TextEditingValue(
      text: '$grouped',
      selection: TextSelection.collapsed(
        offset: before + separators * separator.length,
      ),
    );
  }
}
