import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/features/profile/model/legal_document.dart';

/// Terms and conditions, or the privacy policy.
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            CustomAppBar(title: document.title),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  24,
                  6,
                  24,
                  MediaQuery.paddingOf(context).bottom + 24,
                ),
                children: [
                  Text(
                    'Texto de ejemplo. Aquí irá la versión final de andina.',
                    style: AppTextStyles.bodyMedium,
                  ),
                  for (final (i, (heading, text))
                      in document.sections.indexed) ...[
                    const SizedBox(height: 22),
                    Text('${i + 1}. $heading', style: AppTextStyles.section),
                    const SizedBox(height: 6),
                    Text(text, style: AppTextStyles.bodyLarge),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
