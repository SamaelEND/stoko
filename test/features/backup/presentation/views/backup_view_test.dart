import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/features/backup/domain/entities/backup_info.dart';
import 'package:stoko/features/backup/domain/repositories/backup_repository.dart';
import 'package:stoko/features/backup/domain/usecases/backup_usecases.dart';
import 'package:stoko/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:stoko/features/backup/presentation/views/backup_view.dart';

class _MockBackupRepository extends Mock implements BackupRepository {}

Widget _buildTestApp(BackupCubit cubit) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    builder: (context, child) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2.0,
      child: child ?? const SizedBox.shrink(),
    ),
    home: BlocProvider<BackupCubit>.value(
      value: cubit,
      child: BackupView(
        onGoToServicePoints: () {},
        onDatabaseRestored: () async {},
      ),
    ),
  );
}

void main() {
  late _MockBackupRepository repository;

  setUp(() {
    repository = _MockBackupRepository();
    when(() => repository.getBackupInfo()).thenAnswer(
      (_) async => Success(
        BackupInfo(
          databasePath: '/data/user/0/com.man.dev.stoko/app_flutter/stoko.db',
          databaseSizeBytes: 65536,
          schemaVersion: 4,
          lastModifiedAt: DateTime(2026, 12, 29, 11, 0),
          lastBackupAt: DateTime(2026, 12, 28, 21, 30),
        ),
      ),
    );
  });

  testWidgets('muestra estado de la base y botones de exportar/restaurar', (
    tester,
  ) async {
    final cubit = BackupCubit(
      getBackupInfo: GetBackupInfoUseCase(repository),
      exportBackup: ExportBackupUseCase(repository),
      restoreBackup: RestoreBackupUseCase(repository),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(_buildTestApp(cubit));
    await tester.pumpAndSettle();

    expect(find.text('Respaldo SQLite'), findsWidgets);
    expect(find.text('Esquema v4'), findsOneWidget);
    expect(find.text('64.0 KB'), findsOneWidget);
    expect(find.text('Exportar respaldo'), findsOneWidget);
    expect(find.text('Seleccionar archivo .db'), findsOneWidget);
  });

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
        'BackupView sin desbordes en ${size.width.toInt()}x${size.height.toInt()} texto x$scale',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final cubit = BackupCubit(
            getBackupInfo: GetBackupInfoUseCase(repository),
            exportBackup: ExportBackupUseCase(repository),
            restoreBackup: RestoreBackupUseCase(repository),
          );
          addTearDown(cubit.close);

          await tester.pumpWidget(_buildTestApp(cubit));
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
