import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/constants/api_urls.dart';
import 'package:bluequito_andina_app/core/router/app_router.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppUrls.checkServer();
  runApp(const ProviderScope(retry: _neverByItself, child: MyApp()));
}

/// Riverpod repeats failed requests by itself. Here the customer decides, with
/// "Intentar otra vez".
Duration? _neverByItself(int count, Object error) => null;

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'andina',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scaffoldMessengerKey: ToastManager.messengerKey,
      routerConfig: router,
      builder: (_, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.darkStatusBar,
        child: child!,
      ),
    );
  }
}
