import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/presentation/widgets/app_page_header.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/core/utils/extensions/notification_utils.dart';
import 'package:toastification/toastification.dart';

void main() {
  tearDown(() {
    toastification.dismissAll(delayForAnimation: false);
  });

  testWidgets('en móvil muestra SnackBar flotante debajo del AppBar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ToastificationWrapper(
        config: stokoToastificationConfig,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            appBar: AppBar(title: const Text('Configuración')),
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

    final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
    final snackTop = tester.getTopLeft(snackBarFinder).dy;
    expect(snackTop, greaterThanOrEqualTo(appBarBottom));
    expect(snackTop, lessThan(appBarBottom + 48));
  });

  testWidgets(
    'en móvil con AppPageHeader y NavigationBar el SnackBar queda debajo del header y sobre la barra inferior',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ToastificationWrapper(
          config: stokoToastificationConfig,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Column(
                children: [
                  const AppPageHeader(
                    sectionLabel: 'Operación',
                    title: 'Inventario',
                  ),
                  Expanded(
                    child: Builder(
                      builder: (context) => Center(
                        child: FilledButton(
                          onPressed: () => context.showNotificationInfo(
                            message: 'Stock actualizado correctamente.',
                          ),
                          child: const Text('Notificar'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: NavigationBar(
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.inventory_2_outlined),
                    label: 'Existencias',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.category_outlined),
                    label: 'Catálogo',
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Notificar'));
      await tester.pumpAndSettle();

      final snackBarFinder = find.byType(SnackBar);
      expect(snackBarFinder, findsOneWidget);

      final headerBottom = tester.getBottomLeft(find.byType(AppPageHeader)).dy;
      final navTop = tester.getTopLeft(find.byType(NavigationBar)).dy;
      final snackTop = tester.getTopLeft(snackBarFinder).dy;
      final snackBottom = tester.getBottomLeft(snackBarFinder).dy;

      expect(snackTop, greaterThanOrEqualTo(headerBottom));
      expect(snackBottom, lessThanOrEqualTo(navTop));
    },
  );

  testWidgets(
    'en móvil con mensaje largo y texto al 200% el SnackBar no invade el AppBar',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        ToastificationWrapper(
          config: stokoToastificationConfig,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              appBar: AppBar(title: const Text('Respaldo')),
              body: Builder(
                builder: (context) => Center(
                  child: FilledButton(
                    onPressed: () => context.showNotificationError(
                      message: 'No se pudo exportar el respaldo porque el almacenamiento local no tiene espacio suficiente.',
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

      final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
      final snackTop = tester.getTopLeft(find.byType(SnackBar)).dy;
      expect(snackTop, greaterThanOrEqualTo(appBarBottom));
    },
  );

  testWidgets(
    'en escritorio muestra toast de toastification debajo del AppPageHeader sin SnackBar',
    (tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ToastificationWrapper(
          config: stokoToastificationConfig,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Column(
                children: [
                  const AppPageHeader(
                    sectionLabel: 'Configuración',
                    title: 'Respaldo SQLite',
                  ),
                  Expanded(
                    child: Builder(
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
                ],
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

      final headerBottom = tester.getBottomLeft(find.byType(AppPageHeader)).dy;
      final toastTitleTop = tester.getTopLeft(find.text('Error')).dy;
      expect(toastTitleTop, greaterThan(headerBottom));

      // Avanza el temporizador para cerrar limpiamente el toast antes del dispose.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    },
  );
}
