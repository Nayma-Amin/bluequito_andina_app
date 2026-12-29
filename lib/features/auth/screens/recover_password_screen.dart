import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/core/utils/validations.dart';
import 'package:bluequito_andina_app/features/auth/data/auth_repository.dart';
import 'package:bluequito_andina_app/features/auth/widgets/auth_text_field.dart';

/// Screen 12. Asks for the email, and then for the code it received and a new
/// password.
class RecoverPasswordScreen extends ConsumerStatefulWidget {
  const RecoverPasswordScreen({super.key});

  @override
  ConsumerState<RecoverPasswordScreen> createState() =>
      _RecoverPasswordScreenState();
}

class _RecoverPasswordScreenState extends ConsumerState<RecoverPasswordScreen> {
  /// The API sends one code per minute.
  static const _secondsBetweenCodes = 60;

  final _emailCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 0;
  bool _codeSent = false;
  bool _isSending = false;

  /// What is wrong with each field, by its name in the API.
  Map<String, String> _errors = {};

  /// An error that isn't about one field.
  String? _formError;

  /// Checks the fields and sends them. Returns true when it worked.
  Future<bool> _send(
    Map<String, String?> found,
    Future<void> Function() request,
  ) async {
    if (_isSending) return false;
    FocusScope.of(context).unfocus();
    final errors = {
      for (final MapEntry(:key, :value) in found.entries) key: ?value,
    };
    setState(() {
      _errors = errors;
      _formError = null;
      _isSending = errors.isEmpty;
    });
    if (errors.isNotEmpty) return false;

    try {
      await request();
      return mounted;
    } on ApiException catch (error) {
      if (mounted) setState(() => _showError(error, found.keys));
      return false;
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _showError(ApiException error, Iterable<String> fields) {
    final field = error.code == 'CODE_INVALID' ? 'code' : error.field;
    if (field != null && fields.contains(field)) {
      _errors = {field: error.message};
    } else {
      _formError = error.message;
    }
  }

  void _clearError(String field) {
    if (_errors.containsKey(field)) {
      setState(() => _errors = {..._errors}..remove(field));
    }
  }

  Future<void> _sendCode() async {
    final email = _emailCtrl.text.trim();
    final sent = await _send(
      {'email': Validation.validateEmail(email)},
      () => ref.read(authRepositoryProvider).requestCode(email),
    );
    if (!sent) return;
    if (_codeSent) ToastManager.show('Pedimos otro código');
    setState(() => _codeSent = true);
    _startWaiting();
  }

  void _startWaiting() {
    _timer?.cancel();
    setState(() => _secondsLeft = _secondsBetweenCodes);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  Future<void> _save() async {
    final saved = await _send(
      {
        'code': Validation.validateCode(_codeCtrl.text),
        'password': Validation.validatePassword(_passwordCtrl.text),
      },
      () => ref
          .read(authRepositoryProvider)
          .resetPassword(
            email: _emailCtrl.text.trim(),
            code: _codeCtrl.text,
            password: _passwordCtrl.text,
          ),
    );
    if (!saved || !mounted) return;
    TextInput.finishAutofillContext();
    goBack(context);
    ToastManager.show('Contraseña cambiada. Ya puedes ingresar.');
  }

  @override
  void dispose() {
    _timer?.cancel();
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
            child: AbsorbPointer(
              absorbing: _isSending,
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
          ),
        ],
      ),
    );
  }

  List<Widget> _formErrorText() => [
    if (_formError case final error?)
      Semantics(
        liveRegion: true,
        child: Text(
          error,
          textAlign: TextAlign.center,
          style: AppTextStyles.labelSmall.copyWith(color: AppTheme.danger),
        ),
      ),
  ];

  List<Widget> _emailStep() {
    return [
      Text(
        'Escribe tu correo y te enviaremos un código de 6 números.',
        style: AppTextStyles.bodyLarge,
      ),
      const SizedBox(height: 20),
      AuthTextField(
        key: const ValueKey('email'),
        errorText: _errors['email'],
        onChanged: (_) => _clearError('email'),
        label: 'Correo electrónico',
        hint: 'maria@ejemplo.com',
        controller: _emailCtrl,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.email],
        onSubmitted: (_) => _sendCode(),
      ),
      ..._formErrorText(),
      const SizedBox(height: 8),
      PrimaryButton(
        label: 'Enviar código',
        isLoading: _isSending,
        onTap: _sendCode,
      ),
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
        errorText: _errors['code'],
        onChanged: (_) => _clearError('code'),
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
        errorText: _errors['password'],
        onChanged: (_) => _clearError('password'),
        label: 'Contraseña nueva',
        hint: 'Al menos 8 caracteres',
        controller: _passwordCtrl,
        isPassword: true,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.newPassword],
        onSubmitted: (_) => _save(),
      ),
      ..._formErrorText(),
      const SizedBox(height: 8),
      PrimaryButton(
        label: 'Guardar contraseña',
        isLoading: _isSending,
        onTap: _save,
      ),
      const SizedBox(height: 6),
      TextButton(
        onPressed: _secondsLeft == 0 ? _sendCode : null,
        child: Text(
          _secondsLeft == 0
              ? 'Enviar otro código'
              : 'Enviar otro código en $_secondsLeft s',
          style: _secondsLeft == 0
              ? AppTextStyles.link
              : AppTextStyles.bodyMedium,
        ),
      ),
    ];
  }
}
