import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/common/async_content.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/loading_shape.dart';
import 'package:bluequito_andina_app/core/common/status_message.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/features/profile/model/legal_document.dart';
import 'package:bluequito_andina_app/features/settings/presentation/providers/settings_provider.dart';

/// Terms and conditions, or the privacy policy.
class LegalScreen extends ConsumerStatefulWidget {
  const LegalScreen({super.key, required this.document});

  final LegalDocument document;

  @override
  ConsumerState<LegalScreen> createState() => _LegalScreenState();
}

class _LegalScreenState extends ConsumerState<LegalScreen> {
  @override
  void initState() {
    super.initState();
    refreshOnOpen(ref, settingsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.fromLTRB(
      22,
      18,
      22,
      MediaQuery.paddingOf(context).bottom + 24,
    );
    return Scaffold(
      body: Column(
        children: [
          NavyAppBar(title: widget.document.title),
          Expanded(
            child: AsyncContent(
              state: ref.watch(settingsProvider),
              onRetry: () => ref.invalidate(settingsProvider),
              loading: ListView(
                padding: padding,
                children: const [
                  LoadingShape(width: 200, height: 24, radius: 10),
                  SizedBox(height: 14),
                  LoadingShape(height: 120),
                  SizedBox(height: 22),
                  LoadingShape(height: 120),
                ],
              ),
              builder: (settings) {
                final lines = legalLines(widget.document.textIn(settings));
                if (lines.isEmpty) {
                  return StatusMessage(
                    title: widget.document.title,
                    message: 'andina todavía no ha publicado este texto.',
                  );
                }
                return ListView(
                  padding: padding,
                  children: [
                    for (final line in lines)
                      Padding(
                        padding: EdgeInsets.only(
                          top: line.isHeading ? 14 : 0,
                          bottom: 8,
                        ),
                        child: Text(
                          line.text,
                          style: line.isHeading
                              ? AppTextStyles.section
                              : AppTextStyles.bodyLarge,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
