import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/features/service_points/data/repositories/service_points_repository_impl.dart';
import 'package:stoko/features/service_points/domain/repositories/service_points_repository.dart';
import 'package:stoko/features/service_points/domain/usecases/service_point_usecases.dart';
import 'package:stoko/features/service_points/presentation/cubit/service_points_cubit.dart';
import 'package:stoko/features/service_points/presentation/views/service_points_view.dart';

ServicePointsCubit _buildCubit(ServicePointsRepository repository) {
  return ServicePointsCubit(
    getServicePoints: GetServicePointsUseCase(repository),
    getCarryOverCandidates: GetCarryOverCandidatesUseCase(repository),
    createServicePoint: CreateServicePointUseCase(repository),
    closeServicePoint: CloseServicePointUseCase(repository),
    getActiveServicePointId: GetActiveServicePointIdUseCase(repository),
    setActiveServicePointId: SetActiveServicePointIdUseCase(repository),
  );
}

Widget _wrapApp(ServicePointsCubit cubit) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    builder: (context, child) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2.0,
      child: child ?? const SizedBox.shrink(),
    ),
    home: BlocProvider<ServicePointsCubit>.value(
      value: cubit,
      child: const ServicePointsView(),
    ),
  );
}

void main() {
  testWidgets(
    'permite crear punto, filtrar con AdaptiveFilterAnchor y cerrar',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = ServicePointsRepositoryImpl(
        servicePointsDao: db.servicePointsDao,
        catalogsDao: db.catalogsDao,
      );
      final cubit = _buildCubit(repo);
      addTearDown(cubit.close);
      await cubit.loadAll();

      await tester.pumpWidget(_wrapApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Aún no hay puntos de servicio'), findsOneWidget);

      await tester.tap(find.text('Crear punto'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Feria Sábado');
      await tester.tap(find.text('Crear punto').last);
      await tester.pumpAndSettle();

      expect(find.text('Feria Sábado'), findsWidgets);
      expect(find.text('En uso'), findsOneWidget);

      // Abrir botón Filtros al lado de la barra de búsqueda y filtrar por Cerrados.
      await tester.tap(find.text('Filtros'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cerrados'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();

      expect(find.text('Sin resultados'), findsOneWidget);
    },
  );

  testWidgets(
    'la tarjeta de punto de servicio es estática y solo cambia de punto desde el menú de tres puntos',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = ServicePointsRepositoryImpl(
        servicePointsDao: db.servicePointsDao,
        catalogsDao: db.catalogsDao,
      );
      final cubit = _buildCubit(repo);
      addTearDown(cubit.close);

      await cubit.createServicePoint(
        CreateServicePointParams(
          name: 'Feria Sábado',
          startDate: DateTime(2026, 12, 5, 8, 30),
        ),
      );
      await cubit.createServicePoint(
        CreateServicePointParams(
          name: 'Feria Domingo',
          startDate: DateTime(2026, 12, 6, 8, 30),
        ),
      );
      final sundayId = cubit.state.activePointId;

      await tester.pumpWidget(_wrapApp(cubit));
      await tester.pumpAndSettle();

      // Tocar la tarjeta de "Feria Sábado" NO debe cambiar el punto en uso.
      await tester.tap(find.text('Feria Sábado'));
      await tester.pumpAndSettle();
      expect(cubit.state.activePointId, sundayId);

      // Abrir menú de tres puntos de "Feria Sábado" y elegir "Usar punto".
      await tester.tap(find.byTooltip('Más opciones').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Usar punto'));
      await tester.pumpAndSettle();

      expect(cubit.state.activePoint?.name, 'Feria Sábado');
    },
  );

  const sizes = [
    Size(360, 640),
    Size(800, 360),
    Size(600, 960),
    Size(1024, 768),
    Size(1366, 768),
  ];

  for (final size in sizes) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'ServicePointsView sin desbordes en ${size.width.toInt()}x${size.height.toInt()} texto x$scale',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final db = AppDatabase.forTesting(NativeDatabase.memory());
          addTearDown(db.close);
          final repo = ServicePointsRepositoryImpl(
            servicePointsDao: db.servicePointsDao,
            catalogsDao: db.catalogsDao,
          );
          final cubit = _buildCubit(repo);
          addTearDown(cubit.close);

          await cubit.createServicePoint(
            CreateServicePointParams(
              name:
                  'Feria Regional de Primavera Jornada Completa Fin de Semana',
              startDate: DateTime(2026, 12, 5, 8, 30),
            ),
          );

          await tester.pumpWidget(_wrapApp(cubit));
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
