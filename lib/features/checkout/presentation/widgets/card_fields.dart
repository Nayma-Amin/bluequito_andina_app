import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/features/auth/widgets/auth_text_field.dart';

/// Card details, entered for each order. Cards are never saved.
// TODO(payment): replace with the payment company's own secure form. The app
// must not read or store card numbers.
class CardFields extends StatefulWidget {
  const CardFields({super.key});

  @override
  State<CardFields> createState() => _CardFieldsState();
}

class _CardFieldsState extends State<CardFields> {
  final _numberCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();

  @override
  void dispose() {
    _numberCtrl.dispose();
    _expiryCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Widget _field(
    String label,
    String hint,
    TextEditingController controller,
    int length,
  ) {
    return AuthTextField(
      label: label,
      hint: hint,
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(length),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field('Número de tarjeta', '16 números', _numberCtrl, 19),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _field('Vencimiento', 'MMAA', _expiryCtrl, 4)),
            const SizedBox(width: 12),
            Expanded(child: _field('Código', '3 números', _codeCtrl, 4)),
          ],
        ),
        Text('No guardamos tu tarjeta.', style: AppTextStyles.bodySmall),
      ],
    );
  }
}
