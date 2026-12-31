import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/core/utils/extensions/notification_utils.dart';
import 'package:toastification/toastification.dart';

void main() {
  tearDown(() {
    toastification.dismissAll(delayForAnimation: false);
  });

  testWidgets(
    'en móvil muestra SnackBar flotante en la parte superior de la pantalla',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ToastificationWrapper(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: FilledButton(
                    onPressed: () => context.showNotificationSuccess(
                      message: 'Venta guardada.',
                    ),
                    child: const Text('Notificar'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Notificar'));
      await tester.pumpAndSettle();

      final snackBarFinder = find.byType(SnackBar);
      expect(snackBarFinder, findsOneWidget);
      expect(find.text('Venta guardada.'), findsOneWidget);

      // Verifica que el SnackBar quede en la mitad superior (no tapa la navegación inferior).
      final snackTop = tester.getTopLeft(snackBarFinder).dy;
      expect(snackTop, lessThan(200));
    },
  );

  testWidgets('en escritorio muestra toast de toastification sin SnackBar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ToastificationWrapper(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () => context.showNotificationError(
                    message: 'No se pudo exportar.',
                  ),
                  child: const Text('Notificar'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Notificar'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Error'), findsOneWidget);
    expect(find.text('No se pudo exportar.'), findsOneWidget);

    // Avanza el temporizador para cerrar limpiamente el toast antes del dispose.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}
