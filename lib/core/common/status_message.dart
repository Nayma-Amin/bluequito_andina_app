import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';

/// A title, a short text and a button, for empty lists and errors.
class StatusMessage extends StatelessWidget {
  const StatusMessage({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  /// Something couldn't be loaded.
  StatusMessage.error(
    Object error, {
    super.key,
    required VoidCallback onRetry,
  }) : title = 'No pudimos abrir esta sección',
       message = error is ApiException
           ? error.message
           : const ApiException(ApiException.serverError).message,
       actionLabel = 'Intentar otra vez',
       onAction = onRetry;

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 60, 40, 140),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.section,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium,
          ),
          if (actionLabel case final label?) ...[
            const SizedBox(height: 22),
            PrimaryButton(label: label, height: 50, onTap: onAction),
          ],
        ],
      ),
    );
  }
}
