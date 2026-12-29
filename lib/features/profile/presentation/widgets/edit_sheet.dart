import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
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
    labels: const ['Nombre completo', 'Teléfono'],
    values: [user.name, user.phone],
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
    labels: const ['Calle y número', 'Ciudad y provincia'],
    values: [user.street, user.city],
    onSave: (values) => auth.updateAddress(street: values[0], city: values[1]),
  );
}

void _showEditSheet(
  BuildContext context, {
  required String title,
  required List<String> labels,
  required List<String> values,
  required ValueChanged<List<String>> onSave,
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
    builder: (_) =>
        _EditSheet(title: title, labels: labels, values: values, onSave: onSave),
  );
}

class _EditSheet extends StatefulWidget {
  const _EditSheet({
    required this.title,
    required this.labels,
    required this.values,
    required this.onSave,
  });

  final String title;
  final List<String> labels;
  final List<String> values;
  final ValueChanged<List<String>> onSave;

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final List<TextEditingController> _controllers = [
    for (final value in widget.values) TextEditingController(text: value),
  ];

  void _save() {
    final values = [for (final c in _controllers) c.text.trim()];
    widget.onSave(values);
    Navigator.of(context).pop();
    ToastManager.show('Cambios guardados');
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
            for (final (i, label) in widget.labels.indexed)
              AuthTextField(
                label: label,
                controller: _controllers[i],
                textCapitalization: TextCapitalization.words,
              ),
            const SizedBox(height: 6),
            PrimaryButton(label: 'Guardar', onTap: _save),
          ],
        ),
      ),
    );
  }
}
