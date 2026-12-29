import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/core/utils/validations.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/auth/widgets/auth_text_field.dart';

/// Edits the customer's name and phone.
void showDetailsSheet(BuildContext context, WidgetRef ref) {
  final user = ref.read(authProvider);
  if (user == null) return;
  final auth = ref.read(authProvider.notifier);
  _showEditSheet(
    context,
    title: 'Mis datos',
    fields: [
      _Field(
        apiName: 'name',
        label: 'Nombre completo',
        value: user.name,
        check: Validation.validateName,
        maxLength: 80,
        keyboardType: TextInputType.name,
      ),
      _Field(
        apiName: 'phone',
        label: 'Teléfono',
        value: user.phone,
        check: Validation.validatePhone,
        maxLength: 20,
        keyboardType: TextInputType.phone,
      ),
    ],
    onSave: (values) => auth.updateDetails(name: values[0], phone: values[1]),
  );
}

/// Edits the delivery address.
void showAddressSheet(BuildContext context, WidgetRef ref) {
  final user = ref.read(authProvider);
  if (user == null) return;
  final auth = ref.read(authProvider.notifier);
  _showEditSheet(
    context,
    title: 'Dirección de entrega',
    fields: [
      _Field(
        apiName: 'street',
        label: 'Calle y número',
        value: user.street,
        check: (value) => Validation.validateRequired(value, 'tu calle'),
        maxLength: 160,
        keyboardType: TextInputType.streetAddress,
      ),
      _Field(
        apiName: 'city',
        label: 'Ciudad y provincia',
        value: user.city,
        check: (value) => Validation.validateRequired(value, 'tu ciudad'),
        maxLength: 80,
        keyboardType: TextInputType.text,
      ),
    ],
    onSave: (values) => auth.updateAddress(street: values[0], city: values[1]),
  );
}

class _Field {
  const _Field({
    required this.apiName,
    required this.label,
    required this.value,
    required this.check,
    required this.maxLength,
    required this.keyboardType,
  });

  /// How the API calls it when it refuses the value.
  final String apiName;
  final String label;
  final String value;

  /// What is wrong with the text, or `null`.
  final String? Function(String value) check;
  final int maxLength;
  final TextInputType keyboardType;
}

typedef _OnSave = Future<void> Function(List<String> values);

void _showEditSheet(
  BuildContext context, {
  required String title,
  required List<_Field> fields,
  required _OnSave onSave,
}) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppTheme.sheetRadius),
      ),
    ),
    builder: (_) => _EditSheet(title: title, fields: fields, onSave: onSave),
  );
}

class _EditSheet extends StatefulWidget {
  const _EditSheet({
    required this.title,
    required this.fields,
    required this.onSave,
  });

  final String title;
  final List<_Field> fields;
  final _OnSave onSave;

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final List<TextEditingController> _controllers = [
    for (final field in widget.fields) TextEditingController(text: field.value),
  ];

  /// What is wrong with each field, by its position.
  Map<int, String> _errors = {};
  String? _formError;
  bool _isSaving = false;

  /// When it isn't saved, the sheet stays open with what they wrote.
  Future<void> _save() async {
    if (_isSaving) return;
    final values = [for (final c in _controllers) c.text.trim()];
    final errors = {
      for (final (i, field) in widget.fields.indexed)
        i: ?field.check(values[i]),
    };
    setState(() {
      _errors = errors;
      _formError = null;
      _isSaving = errors.isEmpty;
    });
    if (errors.isNotEmpty) return;

    try {
      await widget.onSave(values);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _showError(error));
      } else {
        ToastManager.show(error.message);
      }
      return;
    }
    if (mounted) Navigator.of(context).pop();
    ToastManager.show('Cambios guardados');
  }

  void _showError(ApiException error) {
    _isSaving = false;
    final field = widget.fields.indexWhere((f) => f.apiName == error.field);
    if (field < 0) {
      _formError = error.message;
    } else {
      _errors = {field: error.message};
    }
  }

  void _clearError(int field) {
    if (!_errors.containsKey(field)) return;
    setState(() => _errors = {..._errors}..remove(field));
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      // The camera of some phones is on one side, away from the sheet
      left: false,
      right: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          26,
          24,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: AppTextStyles.title),
            const SizedBox(height: 18),
            for (final (i, field) in widget.fields.indexed)
              AuthTextField(
                label: field.label,
                controller: _controllers[i],
                keyboardType: field.keyboardType,
                textCapitalization: TextCapitalization.words,
                textInputAction: i == widget.fields.length - 1
                    ? TextInputAction.done
                    : TextInputAction.next,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(field.maxLength),
                ],
                errorText: _errors[i],
                onChanged: (_) => _clearError(i),
              ),
            if (_formError case final error?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppTheme.danger,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 6),
            PrimaryButton(
              label: 'Guardar',
              isLoading: _isSaving,
              onTap: _save,
            ),
          ],
        ),
      ),
    );
  }
}
