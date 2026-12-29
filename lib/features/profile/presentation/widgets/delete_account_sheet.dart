import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Asks before deleting the account. Returns true when the customer accepts.
Future<bool> confirmDeleteAccount(BuildContext context) async {
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppTheme.sheetRadius),
      ),
    ),
    builder: (_) => const _DeleteAccountSheet(),
  );
  return confirmed ?? false;
}

class _DeleteAccountSheet extends StatelessWidget {
  const _DeleteAccountSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      // The camera of some phones is on one side, away from the sheet
      left: false,
      right: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('¿Eliminar tu cuenta?', style: AppTextStyles.title),
            const SizedBox(height: 10),
            Text(
              'Perderás el acceso a tu cuenta, tus datos y tu dirección. '
              'No podrás deshacerlo.',
              style: AppTextStyles.bodyLarge,
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Eliminar mi cuenta',
              background: AppTheme.danger,
              foreground: Colors.white,
              onTap: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 10),
            PrimaryButton(
              label: 'Cancelar',
              background: AppTheme.paleNavy,
              onTap: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
