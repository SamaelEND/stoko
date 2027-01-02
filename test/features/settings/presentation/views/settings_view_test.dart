import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/features/backup/data/repositories/backup_repository_impl.dart';
import 'package:stoko/features/backup/domain/usecases/backup_usecases.dart';
import 'package:stoko/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:stoko/features/service_points/data/repositories/service_points_repository_impl.dart';
import 'package:stoko/features/service_points/domain/usecases/service_point_usecases.dart';
import 'package:stoko/features/service_points/presentation/cubit/service_points_cubit.dart';
import 'package:stoko/features/settings/presentation/views/settings_view.dart';

Future<({AppDatabase db, ServicePointsCubit spCubit, BackupCubit backupCubit})>
_createEnv() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final spRepo = ServicePointsRepositoryImpl(
    servicePointsDao: db.servicePointsDao,
    catalogsDao: db.catalogsDao,
  );
  final backupRepo = BackupRepositoryImpl(
    getDatabase: () => db,
    onDatabaseReopen: () async {},
  );
  final spCubit = ServicePointsCubit(
    getServicePoints: GetServicePointsUseCase(spRepo),
    getCarryOverCandidates: GetCarryOverCandidatesUseCase(spRepo),
    createServicePoint: CreateServicePointUseCase(spRepo),
    closeServicePoint: CloseServicePointUseCase(spRepo),
    getActiveServicePointId: GetActiveServicePointIdUseCase(spRepo),
    setActiveServicePointId: SetActiveServicePointIdUseCase(spRepo),
  );
  final backupCubit = BackupCubit(
    getBackupInfo: GetBackupInfoUseCase(backupRepo),
    exportBackup: ExportBackupUseCase(backupRepo),
    restoreBackup: RestoreBackupUseCase(backupRepo),
  );
  await spCubit.loadAll();
  return (db: db, spCubit: spCubit, backupCubit: backupCubit);
}

Widget _wrapSettings({
  required ServicePointsCubit spCubit,
  required BackupCubit backupCubit,
  required VoidCallback onBackToOperations,
  SettingsSection? initialSection,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: MultiBlocProvider(
      providers: [
        BlocProvider<ServicePointsCubit>.value(value: spCubit),
        BlocProvider<BackupCubit>.value(value: backupCubit),
      ],
      child: SettingsView(
        initialSection: initialSection,
        onBackToOperations: onBackToOperations,
      ),
    ),
  );
}

void main() {
  testWidgets(
    'en tablet pequeña (600x960) inicia colapsado en rail, expande en Drawer y Atrás vuelve a operación',
    (tester) async {
      tester.view.physicalSize = const Size(600, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _createEnv();
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.backupCubit.close);

      var backCalls = 0;
      await tester.pumpWidget(
        _wrapSettings(
          spCubit: env.spCubit,
          backupCubit: env.backupCubit,
          initialSection: SettingsSection.servicePoints,
          onBackToOperations: () => backCalls++,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // Rail colapsado: muestra botón para expandir en Drawer.
      expect(find.byTooltip('Expandir menú de Configuración'), findsOneWidget);
      expect(find.byType(Drawer), findsNothing);

      await tester.tap(find.byTooltip('Expandir menú de Configuración'));
      await tester.pumpAndSettle();
      expect(find.byType(Drawer), findsOneWidget);
      expect(find.text('Volver a operación'), findsOneWidget);

      // Cerrar drawer y simular botón Atrás del sistema -> regresa a operación.
      await tester.tap(find.byTooltip('Cerrar menú'));
      await tester.pumpAndSettle();
      expect(find.byType(Drawer), findsNothing);

      final dynamic binding = tester.binding;
      await binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(backCalls, 1);
    },
  );

  testWidgets(
    'en móvil (360x640) Atrás vuelve primero a Configuración y luego a operación sin cerrar la app',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _createEnv();
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.backupCubit.close);

      var backCalls = 0;
      await tester.pumpWidget(
        _wrapSettings(
          spCubit: env.spCubit,
          backupCubit: env.backupCubit,
          initialSection: SettingsSection.servicePoints,
          onBackToOperations: () => backCalls++,
        ),
      );
      await tester.pumpAndSettle();

      // Primer Atrás: sale de "Puntos de servicio" hacia la portada "Configuración".
      final dynamic binding = tester.binding;
      await binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(backCalls, 0);
      expect(find.text('Configuración'), findsOneWidget);

      // Segundo Atrás: vuelve a operación (no cierra la app).
      await binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(backCalls, 1);
    },
  );

  testWidgets(
    'en escritorio (1366x768) el sidebar de Configuración puede contraerse y expandirse en línea',
    (tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _createEnv();
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.backupCubit.close);

      await tester.pumpWidget(
        _wrapSettings(
          spCubit: env.spCubit,
          backupCubit: env.backupCubit,
          onBackToOperations: () {},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('Contraer menú'), findsOneWidget);
      await tester.tap(find.byTooltip('Contraer menú'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Expandir menú de Configuración'), findsOneWidget);

      await tester.tap(find.byTooltip('Expandir menú de Configuración'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Contraer menú'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
