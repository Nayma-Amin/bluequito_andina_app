import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/auth/widgets/auth_text_field.dart';

/// Asks for the email, and then for the code it received and a new password.
class RecoverPasswordScreen extends StatefulWidget {
  const RecoverPasswordScreen({super.key});

  @override
  State<RecoverPasswordScreen> createState() => _RecoverPasswordScreenState();
}

class _RecoverPasswordScreenState extends State<RecoverPasswordScreen> {
  final _emailCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _codeSent = false;

  // TODO(auth): ask the backend to email the code.
  void _sendCode() {
    FocusScope.of(context).unfocus();
    setState(() => _codeSent = true);
  }

  // TODO(auth): check the code and save the password in the backend.
  void _save() {
    FocusScope.of(context).unfocus();
    goBack(context);
    ToastManager.show('Contraseña cambiada. Ya puedes ingresar.');
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const NavyAppBar(title: 'Recuperar contraseña'),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                22,
                24,
                22,
                MediaQuery.paddingOf(context).bottom + 24,
              ),
              children: _codeSent ? _codeStep() : _emailStep(),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _emailStep() {
    return [
      Text(
        'Escribe tu correo y te enviaremos un código de 6 números.',
        style: AppTextStyles.bodyLarge,
      ),
      const SizedBox(height: 20),
      AuthTextField(
        key: const ValueKey('email'),
        label: 'Correo electrónico',
        hint: 'maria@ejemplo.com',
        controller: _emailCtrl,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.email],
        onSubmitted: (_) => _sendCode(),
      ),
      const SizedBox(height: 8),
      PrimaryButton(label: 'Enviar código', onTap: _sendCode),
    ];
  }

  List<Widget> _codeStep() {
    return [
      Text(
        'Si el correo tiene una cuenta, recibirás un código. Escríbelo aquí '
        'con tu contraseña nueva.',
        style: AppTextStyles.bodyLarge,
      ),
      const SizedBox(height: 20),
      AuthTextField(
        key: const ValueKey('code'),
        label: 'Código',
        hint: '6 números',
        controller: _codeCtrl,
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
      ),
      AuthTextField(
        key: const ValueKey('password'),
        label: 'Contraseña nueva',
        hint: 'Al menos 8 caracteres',
        controller: _passwordCtrl,
        isPassword: true,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.newPassword],
        onSubmitted: (_) => _save(),
      ),
      const SizedBox(height: 8),
      PrimaryButton(label: 'Guardar contraseña', onTap: _save),
      const SizedBox(height: 6),
      TextButton(
        onPressed: () => ToastManager.show('Te enviamos otro código'),
        child: Text('Enviar otro código', style: AppTextStyles.link),
      ),
    ];
  }
}
