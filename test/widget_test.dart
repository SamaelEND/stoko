import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';
import 'package:stoko/core/di/injection.dart';
import 'package:stoko/core/presentation/widgets/app_desktop_sidebar.dart';
import 'package:stoko/core/presentation/widgets/stoko_logo.dart';
import 'package:stoko/main.dart';

void main() {
  tearDown(() async {
    await getIt.reset();
  });

  testWidgets(
    'StokoApp navega por Ventas, Inventario (submenú), Personal, Reportes, Puntos y Respaldo en escritorio',
    (tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await configureDependencies(
        database: AppDatabase.forTesting(NativeDatabase.memory()),
      );

      await tester.pumpWidget(const StokoApp());
      await tester.pumpAndSettle();

      // Arranca en Ventas primero.
      expect(find.text('Ventas'), findsWidgets);
      expect(
        find.text('Selecciona o crea un punto de servicio'),
        findsOneWidget,
      );

      // Abrir Inventario despliega su submenú (Existencias, Productos, Categorías).
      await tester.tap(find.text('Inventario'));
      await tester.pumpAndSettle();
      expect(find.text('Existencias'), findsOneWidget);
      expect(find.text('Productos'), findsOneWidget);
      expect(find.text('Presentaciones'), findsOneWidget);
      expect(find.text('Categorías'), findsOneWidget);

      await tester.tap(find.text('Productos'));
      await tester.pumpAndSettle();
      expect(find.text('Aún no hay productos registrados'), findsOneWidget);

      await tester.tap(find.text('Presentaciones'));
      await tester.pumpAndSettle();
      expect(find.text('Caja'), findsOneWidget);

      await tester.tap(find.text('Categorías'));
      await tester.pumpAndSettle();
      expect(find.text('General'), findsOneWidget);

      await tester.tap(find.text('Personal'));
      await tester.pumpAndSettle();
      expect(find.text('Aún no hay personal registrado'), findsOneWidget);

      await tester.tap(find.text('Reportes'));
      await tester.pumpAndSettle();
      // Al abrir Reportes, Inventario debe colapsarse (solo un submenú desplegado).
      expect(find.text('Existencias'), findsNothing);
      expect(find.text('Corte'), findsWidgets);
      await tester.tap(find.text('Corte').first);
      await tester.pumpAndSettle();
      expect(
        find.text('Selecciona o crea un punto de servicio'),
        findsOneWidget,
      );

      // Abrir Ajustes reemplaza el sidebar operativo por el shell dedicado de Configuración.
      await tester.tap(find.text('Ajustes'));
      await tester.pumpAndSettle();
      expect(find.text('Resumen general'), findsOneWidget);
      expect(find.text('Apariencia'), findsWidgets);
      expect(find.text('Puntos de servicio'), findsWidgets);
      expect(find.text('Respaldo'), findsWidgets);

      await tester.tap(find.text('Apariencia').first);
      await tester.pumpAndSettle();
      expect(find.text('Tema de la aplicación'), findsOneWidget);
      expect(find.text('Claro'), findsOneWidget);
      expect(find.text('Oscuro'), findsOneWidget);
      await tester.tap(find.text('Oscuro'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Claro'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Puntos de servicio').first);
      await tester.pumpAndSettle();
      expect(find.text('Aún no hay puntos de servicio'), findsOneWidget);

      await tester.tap(find.text('Respaldo').first);
      await tester.pumpAndSettle();
      expect(find.text('Exportar respaldo'), findsOneWidget);

      // Volver a operación restaura el sidebar principal.
      await tester.tap(find.text('Volver a operación'));
      await tester.pumpAndSettle();

      // Colapsar y volver a expandir el sidebar verificando 0 overflows y menú flotante.
      await tester.tap(find.byTooltip('Colapsar menú'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 30));
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.byTooltip('Inventario'));
      await tester.pumpAndSettle();
      expect(find.text('Existencias'), findsOneWidget);
      expect(find.text('Productos'), findsOneWidget);
      expect(find.text('Presentaciones'), findsOneWidget);
      expect(find.text('Categorías'), findsOneWidget);
      await tester.tap(find.text('Productos'));
      await tester.pumpAndSettle();
      expect(find.text('Aún no hay productos registrados'), findsOneWidget);

      await tester.tap(find.byTooltip('Expandir menú'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 30));
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'en móvil Inventario usa NavigationBar inferior, Drawer comparte el mismo sidebar y Nuevo producto cubre toda la pantalla',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.catalogsDao.insertCategory(
        const CreateCategoryDaoParams(code: 'REF-001', name: 'Refrescos'),
      );
      await configureDependencies(database: db);

      await tester.pumpWidget(const StokoApp());
      await tester.pumpAndSettle();

      // Arranca en Ventas; abrir Drawer muestra el sidebar unificado y permite ir a Inventario.
      expect(find.text('Ventas'), findsWidgets);
      await tester.tap(find.byTooltip('Abrir menú'));
      await tester.pumpAndSettle();
      expect(find.text('Personal'), findsOneWidget);
      expect(find.text('Reportes'), findsOneWidget);
      await tester.tap(find.text('Inventario'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Existencias'));
      await tester.pumpAndSettle();

      // En Inventario móvil hay NavigationBar (onlyShowSelected) con Empaques (ícono de Presentaciones).
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Existencias'), findsOneWidget);
      expect(find.byIcon(Icons.view_module_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.view_module_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Presentaciones'), findsOneWidget);
      expect(find.text('Empaques'), findsOneWidget);
      expect(find.text('Caja'), findsWidgets);

      // Cambiar a Productos y abrir Nuevo producto desde el FAB móvil: cubre toda la pantalla sin NavigationBar.
      await tester.tap(find.byIcon(Icons.inventory_2_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Nuevo producto'));
      await tester.pumpAndSettle();

      expect(find.text('Nuevo producto'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    },
  );

  testWidgets(
    'en escritorio permite cambiar de Punto de Servicio con la pastilla verde',
    (tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.servicePointsDao.insertServicePoint(
        CreateServicePointDaoParams(
          name: 'Feria Sábado',
          startDate: DateTime(2026, 12, 10),
        ),
      );
      await db.servicePointsDao.insertServicePoint(
        CreateServicePointDaoParams(
          name: 'Feria Domingo',
          startDate: DateTime(2026, 12, 11),
        ),
      );
      await configureDependencies(database: db);

      await tester.pumpWidget(const StokoApp());
      await tester.pumpAndSettle();

      // Ir a Inventario > Existencias donde vive la pastilla verde de Punto de Servicio.
      await tester.tap(find.text('Inventario'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Existencias'));
      await tester.pumpAndSettle();

      expect(find.text('Stoko'), findsOneWidget);
      expect(find.byType(StokoLogo), findsOneWidget);
      expect(
        find.byTooltip('Cambiar punto de servicio activo'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Cambiar punto de servicio activo'));
      await tester.pumpAndSettle();

      expect(find.text('PUNTOS DE SERVICIO'), findsOneWidget);
      await tester.tap(find.text('Feria Sábado').last);
      await tester.pumpAndSettle();

      expect(find.text('Feria Sábado'), findsWidgets);

      // El cambio local en Existencias NO se propaga a Reportes ni a Ventas.
      await tester.tap(find.text('Reportes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Corte').first);
      await tester.pumpAndSettle();
      expect(find.text('Feria Domingo'), findsWidgets);
      expect(find.text('Feria Sábado'), findsNothing);

      // Cambiar localmente en Reportes a Feria Sábado tampoco altera el punto global.
      await tester.tap(find.byTooltip('Cambiar punto de servicio activo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Feria Sábado').last);
      await tester.pumpAndSettle();
      expect(find.text('Feria Sábado'), findsWidgets);

      // Al volver a Ajustes, el punto activo global sigue siendo Feria Domingo.
      await tester.tap(find.text('Ajustes'));
      await tester.pumpAndSettle();
      expect(find.text('Feria Domingo'), findsWidgets);
    },
  );

  testWidgets('StokoLogo cambia entre asset claro y oscuro según el tema', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light(),
        home: const Scaffold(body: StokoLogo()),
      ),
    );
    var image = tester.widget<Image>(find.byType(Image));
    expect((image.image as AssetImage).assetName, StokoLogo.lightAsset);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const Scaffold(body: StokoLogo()),
      ),
    );
    await tester.pumpAndSettle();
    image = tester.widget<Image>(find.byType(Image));
    expect((image.image as AssetImage).assetName, StokoLogo.darkAsset);
  });

  testWidgets(
    'tablet pequeña 1200x1920 usa layout compacto en vertical y escritorio en horizontal sin repetir punto',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.servicePointsDao.insertServicePoint(
        CreateServicePointDaoParams(
          name: 'Feria Peto',
          startDate: DateTime(2026, 12, 12),
        ),
      );
      await configureDependencies(database: db);

      // Tablet pequeña en vertical: 1200x1920 @ 2.0 = 600x960 dp -> modo compacto.
      tester.view.physicalSize = const Size(1200, 1920);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const StokoApp());
      await tester.pumpAndSettle();

      // Sin sidebar fijo en pantalla, con botón de Drawer y conteo bajo el título.
      expect(find.byType(AppDesktopSidebar), findsNothing);
      expect(find.byTooltip('Abrir menú'), findsOneWidget);
      expect(find.text('0 productos'), findsOneWidget);
      // El punto aparece una sola vez (en la pastilla verde del header, no repetido).
      expect(find.text('Feria Peto'), findsOneWidget);
      expect(find.text('Historial'), findsNothing);

      // Al rotar a horizontal: 1920x1200 @ 2.0 = 960x600 dp -> modo escritorio.
      tester.view.physicalSize = const Size(1920, 1200);
      await tester.pumpAndSettle();

      expect(find.byType(AppDesktopSidebar), findsOneWidget);
      expect(find.text('Historial'), findsOneWidget);
      expect(find.text('0 productos'), findsOneWidget);
      expect(find.text('Feria Peto'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
