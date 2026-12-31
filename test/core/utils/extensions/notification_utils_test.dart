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

  testWidgets(
    'en móvil muestra notificación compacta justo debajo del AppBar',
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
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      final messageFinder = find.text('Venta guardada.');
      expect(messageFinder, findsOneWidget);

      final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
      final toastTop = tester.getTopLeft(messageFinder).dy;
      expect(toastTop, greaterThan(appBarBottom));
      expect(toastTop, lessThan(appBarBottom + 48));

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'en móvil con Scaffolds anidados, AppPageHeader, NavigationBar y teclado la notificación queda justo debajo del header',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      // Simula teclado abierto/cerrándose al guardar un producto en móvil.
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ToastificationWrapper(
          config: stokoToastificationConfig,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              bottomNavigationBar: NavigationBar(
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.inventory_2_outlined),
                    label: 'Existencias',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.category_outlined),
                    label: 'Productos',
                  ),
                ],
              ),
              // Scaffold interno como en ProductsView dentro de InventoryHubView.
              body: Scaffold(
                floatingActionButton: FloatingActionButton(
                  onPressed: () {},
                  child: const Icon(Icons.add),
                ),
                body: Column(
                  children: [
                    const AppPageHeader(
                      sectionLabel: 'Inventario',
                      title: 'Productos',
                      subtitle: 'Catálogo global · 1 producto',
                    ),
                    Expanded(
                      child: Builder(
                        builder: (context) => Center(
                          child: FilledButton(
                            onPressed: () => context.showNotificationSuccess(
                              message: 'Producto creado.',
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
        ),
      );

      await tester.tap(find.text('Notificar'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      final messageFinder = find.text('Producto creado.');
      expect(messageFinder, findsOneWidget);

      final headerBottom = tester.getBottomLeft(find.byType(AppPageHeader)).dy;
      final toastTop = tester.getTopLeft(messageFinder).dy;

      // Debe aparecer justo debajo del AppPageHeader, nunca desplazada hacia abajo
      // ni a mitad de pantalla por la NavigationBar o el teclado.
      expect(toastTop, greaterThan(headerBottom));
      expect(toastTop, lessThan(headerBottom + 48));

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'en móvil con mensaje largo y texto al 200% no invade el AppBar y crece hacia abajo',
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
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
      final messageFinder = find.textContaining('No se pudo exportar');
      expect(messageFinder, findsOneWidget);
      final toastTop = tester.getTopLeft(messageFinder).dy;
      expect(toastTop, greaterThan(appBarBottom));

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'en escritorio muestra toast completo con título debajo del AppPageHeader',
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
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('Error'), findsOneWidget);
      expect(find.text('No se pudo exportar.'), findsOneWidget);

      final headerBottom = tester.getBottomLeft(find.byType(AppPageHeader)).dy;
      final toastTitleTop = tester.getTopLeft(find.text('Error')).dy;
      expect(toastTitleTop, greaterThan(headerBottom));
      expect(toastTitleTop, lessThan(headerBottom + 48));

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'en móvil con SafeArea sobre Navigator anidado (como Ventas/Inventario) no duplica status bar y queda justo debajo del AppPageHeader',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.viewPadding = const FakeViewPadding(top: 54, bottom: 34);
      tester.view.padding = const FakeViewPadding(top: 54, bottom: 34);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ToastificationWrapper(
          config: stokoToastificationConfig,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: SafeArea(
                bottom: false,
                // Simula el Navigator interno del ShellRoute dentro de SafeArea.
                child: Navigator(
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      body: Column(
                        children: [
                          const AppPageHeader(
                            sectionLabel: 'Operación',
                            title: 'Ventas',
                            subtitle: 'Sesión activa',
                          ),
                          Expanded(
                            child: Builder(
                              builder: (context) => Center(
                                child: FilledButton(
                                  onPressed: () =>
                                      context.showNotificationSuccess(
                                        message:
                                            'Venta registrada correctamente.',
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
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Notificar'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      final headerBottom = tester.getBottomLeft(find.byType(AppPageHeader)).dy;
      final toastTop = tester
          .getTopLeft(find.text('Venta registrada correctamente.'))
          .dy;

      expect(toastTop, greaterThan(headerBottom));
      // Antes bajaba ~70+ dp por duplicar el status bar (54 dp); ahora queda justo debajo.
      expect(toastTop, lessThan(headerBottom + 36));

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'en móvil con Scaffold interno sin AppBar dentro de SettingsView (como Respaldo) queda debajo del AppBar padre',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.viewPadding = const FakeViewPadding(top: 54, bottom: 34);
      tester.view.padding = const FakeViewPadding(top: 54, bottom: 34);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ToastificationWrapper(
          config: stokoToastificationConfig,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              appBar: AppBar(title: const Text('Respaldo')),
              body: SafeArea(
                // Scaffold interno sin AppBar, igual que BackupView en móvil.
                child: Scaffold(
                  body: Builder(
                    builder: (context) => Center(
                      child: FilledButton(
                        onPressed: () => context.showNotificationSuccess(
                          message: 'Respaldo guardado (108.0 KB).',
                        ),
                        child: const Text('Notificar'),
                      ),
                    ),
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
      await tester.pump(const Duration(milliseconds: 700));

      final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
      final toastTop = tester
          .getTopLeft(find.text('Respaldo guardado (108.0 KB).'))
          .dy;

      expect(toastTop, greaterThan(appBarBottom));
      expect(toastTop, lessThan(appBarBottom + 36));

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    },
  );
}
