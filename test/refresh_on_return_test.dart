import 'package:bluequito_andina_app/core/common/refresh_on_return.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('a screen is refreshed when they see it again', (tester) async {
    var refreshes = 0;
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        ShellRoute(
          builder: (_, _, child) => child,
          routes: [
            GoRoute(
              path: '/home',
              pageBuilder: (_, _) => NoTransitionPage(
                child: RefreshOnReturn(
                  onReturn: () => refreshes++,
                  child: const Text('Inicio'),
                ),
              ),
            ),
            GoRoute(
              path: '/categories',
              pageBuilder: (_, _) =>
                  const NoTransitionPage(child: Text('Categorías')),
            ),
          ],
        ),
        GoRoute(path: '/product', builder: (_, _) => const Text('Producto')),
      ],
    );
    addTearDown(router.dispose);

    void change(List<AppLifecycleState> states) =>
        states.forEach(tester.binding.handleAppLifecycleStateChanged);
    void leaveAndComeBack() => change([
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(refreshes, 0);

    router.push('/product');
    await tester.pumpAndSettle();
    expect(find.text('Producto'), findsOneWidget);
    expect(refreshes, 0);
    router.pop();
    await tester.pumpAndSettle();
    expect(refreshes, 1);

    // A system message over the app isn't leaving it
    change([AppLifecycleState.inactive, AppLifecycleState.resumed]);
    expect(refreshes, 1);
    leaveAndComeBack();
    expect(refreshes, 2);

    // Behind another screen it waits until they see it
    router.push('/product');
    await tester.pumpAndSettle();
    leaveAndComeBack();
    expect(refreshes, 2);
    router.pop();
    await tester.pumpAndSettle();
    expect(refreshes, 3);

    // Another tab closes the screen, and opening it isn't a return
    router.go('/categories');
    await tester.pumpAndSettle();
    router.go('/home');
    await tester.pumpAndSettle();
    expect(find.text('Inicio'), findsOneWidget);
    expect(refreshes, 3);
  });
}
