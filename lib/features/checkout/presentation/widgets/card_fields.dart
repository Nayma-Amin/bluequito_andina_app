import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/utils/grouped_digits_formatter.dart';
import 'package:bluequito_andina_app/features/auth/widgets/auth_text_field.dart';
import 'package:bluequito_andina_app/features/checkout/model/test_card.dart';

/// Card details, entered for each order. They never leave this form.
// TODO(payment): only for test payments. Payphone has its own secure page, and
// the app must not read or store card numbers.
class CardFields extends StatefulWidget {
  const CardFields({super.key});

  @override
  State<CardFields> createState() => CardFieldsState();
}

class CardFieldsState extends State<CardFields> {
  final _numberCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();

  String? _numberError;
  String? _expiryError;
  String? _codeError;

  /// The card they typed, or `null` after showing what is wrong.
  TestCard? check() {
    final card = TestCard.withNumber(_numberCtrl.text);
    setState(() {
      _numberError = card == null ? 'Usa una tarjeta de prueba' : null;
      _expiryError = isExpiryValid(_expiryCtrl.text, DateTime.now())
          ? null
          : 'Escribe una fecha válida';
      _codeError = _codeCtrl.text.length < 3 ? 'Escribe 3 números' : null;
    });
    final isRight = _expiryError == null && _codeError == null;
    return isRight ? card : null;
  }

  @override
  void dispose() {
    _numberCtrl.dispose();
    _expiryCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthTextField(
          label: 'Número de tarjeta',
          hint: TestCard.approved.number,
          controller: _numberCtrl,
          keyboardType: TextInputType.number,
          inputFormatters: const [
            GroupedDigitsFormatter(size: 4, separator: ' ', maxDigits: 16),
          ],
          errorText: _numberError,
          onChanged: (_) {
            if (_numberError != null) setState(() => _numberError = null);
          },
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AuthTextField(
                label: 'Vencimiento',
                hint: 'MM/AA',
                controller: _expiryCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: const [
                  GroupedDigitsFormatter(size: 2, separator: '/', maxDigits: 4),
                ],
                errorText: _expiryError,
                onChanged: (_) {
                  if (_expiryError != null) setState(() => _expiryError = null);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AuthTextField(
                label: 'Código',
                hint: '3 números',
                controller: _codeCtrl,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                errorText: _codeError,
                onChanged: (_) {
                  if (_codeError != null) setState(() => _codeError = null);
                },
              ),
            ),
          ],
        ),
        Text('No guardamos tu tarjeta.', style: AppTextStyles.bodySmall),
        const SizedBox(height: 4),
        Text(
          'Pago de prueba. Para probar un rechazo, usa '
          '${TestCard.rejected.number}.',
          style: AppTextStyles.bodySmall,
        ),
      ],
    );
  }
}
