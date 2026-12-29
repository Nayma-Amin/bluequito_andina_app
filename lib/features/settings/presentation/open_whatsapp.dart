import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/settings/presentation/providers/settings_provider.dart';

/// Opens a chat with andina, with [message] already written. Without WhatsApp
/// on the phone, it shows the number.
Future<void> openWhatsApp(
  BuildContext context,
  WidgetRef ref, {
  required String message,
}) async {
  final String number;
  try {
    // Asked again each time, because andina can change it in the panel
    number = (await ref.refresh(settingsProvider.future)).whatsApp;
  } on ApiException catch (error) {
    ToastManager.show(error.message);
    return;
  }

  final link = whatsAppLink(number, message);
  if (link == null) {
    ToastManager.show('andina todavía no tiene un número de WhatsApp');
    return;
  }
  if (!await _open(link) && context.mounted) _showNumber(context, number);
}

/// Null when there is no number.
Uri? whatsAppLink(String number, String message) {
  final digits = number.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return null;
  // Not Uri's own parameters: they write spaces as "+", and WhatsApp shows it
  return Uri.parse(
    'whatsapp://send?phone=$digits&text=${Uri.encodeComponent(message)}',
  );
}

/// False when the phone doesn't have WhatsApp.
Future<bool> _open(Uri link) async {
  try {
    return await launchUrl(link, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
}

void _showNumber(BuildContext context, String number) {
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
    builder: (sheetContext) => SafeArea(
      // The camera of some phones is on one side, away from the sheet
      left: false,
      right: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Escríbenos por WhatsApp',
              textAlign: TextAlign.center,
              style: AppTextStyles.title,
            ),
            const SizedBox(height: 8),
            Text(
              'No encontramos WhatsApp en este teléfono. Este es el número de '
              'andina:',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 14),
            SelectableText(
              number,
              textAlign: TextAlign.center,
              style: AppTextStyles.title,
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Cerrar',
              onTap: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      ),
    ),
  );
}
