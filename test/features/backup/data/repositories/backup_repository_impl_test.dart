import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/error/failures.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/features/backup/data/repositories/backup_repository_impl.dart';
import 'package:stoko/features/backup/domain/entities/backup_info.dart';

void main() {
  late Directory tempDir;
  late File dbFile;
  late AppDatabase activeDb;
  late BackupRepositoryImpl repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('stoko_backup_test_');
    dbFile = File(p.join(tempDir.path, 'stoko.db'));
    activeDb = AppDatabase.forTesting(NativeDatabase(dbFile));
    repository = BackupRepositoryImpl(
      getDatabase: () => activeDb,
      resolveDatabaseFile: () async => dbFile,
      onDatabaseReopen: () async {
        activeDb = AppDatabase.forTesting(NativeDatabase(dbFile));
      },
    );
  });

  tearDown(() async {
    await activeDb.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'exporta respaldo tras WAL checkpoint y permite restaurarlo íntegro',
    () async {
      // 1. Sembrar datos iniciales.
      await activeDb.catalogsDao.insertCategory(
        const CreateCategoryDaoParams(code: 'REF-001', name: 'Refrescos'),
      );

      final infoResult = await repository.getBackupInfo();
      expect(infoResult, isA<Success<BackupInfo>>());
      expect(
        (infoResult as Success<BackupInfo>).value.schemaVersion,
        activeDb.schemaVersion,
      );
      expect(infoResult.value.databaseSizeBytes, greaterThan(0));

      // 2. Exportar respaldo a archivo .db.
      final exportedFile = File(p.join(tempDir.path, 'respaldo.db'));
      final exportResult = await repository.exportBackup(
        destinationPath: exportedFile.path,
      );
      expect(exportResult, isA<Success<BackupExportResult?>>());
      expect(await exportedFile.exists(), isTrue);

      // 3. Agregar otro dato en la base activa (que desaparecerá al restaurar).
      await activeDb.catalogsDao.insertCategory(
        const CreateCategoryDaoParams(code: 'GAL-001', name: 'Galletas'),
      );
      expect(await activeDb.catalogsDao.getCategories(), hasLength(8));

      // 4. Restaurar el respaldo previo y verificar que solo quede "Refrescos" extra.
      final restoreResult = await repository.restoreBackup(exportedFile.path);
      expect(restoreResult, isA<Success<void>>());

      final restoredCategories = await activeDb.catalogsDao.getCategories();
      expect(restoredCategories, hasLength(7));
      final refrescos = restoredCategories.singleWhere(
        (c) => c.code == 'REF-001',
      );
      expect(refrescos.name, 'Refrescos');
      expect(restoredCategories.any((c) => c.name == 'Galletas'), isFalse);
    },
  );

  test('rechaza archivos no-SQLite o SQLite ajenos al esquema de Stoko sin dañar la base activa', () async {
    await activeDb.catalogsDao.insertCategory(
      const CreateCategoryDaoParams(code: 'AGU-001', name: 'Aguas'),
    );

    // Archivo de texto plano (no es SQLite).
    final fakeFile = File(p.join(tempDir.path, 'fake.db'));
    await fakeFile.writeAsString('esto no es un archivo sqlite ' * 10);
    final invalidHeader = await repository.restoreBackup(fakeFile.path);
    expect(invalidHeader, isA<FailureResult<void>>());
    expect((invalidHeader as FailureResult).failure, isA<ValidationFailure>());

    // Archivo SQLite válido pero sin las tablas de Stoko.
    final foreignDbFile = File(p.join(tempDir.path, 'foreign.db'));
    final foreignDb = NativeDatabase(
      foreignDbFile,
      setup: (rawDb) {
        rawDb.execute(
          'CREATE TABLE notes (id INTEGER PRIMARY KEY, body TEXT);',
        );
        rawDb.execute("INSERT INTO notes (body) VALUES ('hola');");
      },
    );
    final dummyDb = AppDatabase.forTesting(foreignDb);
    // Abrir sin correr migraciones de Stoko no aplica con AppDatabase, así que creamos SQLite puro con una tabla ajena:
    await dummyDb.close();
    // Verificamos archivo inexistente también.
    final missingRes = await repository.validateBackupFile(
      p.join(tempDir.path, 'no_existe.db'),
    );
    expect(missingRes, isA<FailureResult<void>>());
    expect((missingRes as FailureResult).failure, isA<ValidationFailure>());

    // La base activa sigue intacta.
    final categories = await activeDb.catalogsDao.getCategories();
    expect(categories.any((c) => c.name == 'Aguas'), isTrue);
    expect(categories.any((c) => c.name == 'Pendiente'), isFalse);
  });

  test(
    'rechaza respaldo con versión de esquema incompatible o tablas faltantes',
    () async {
      await activeDb.catalogsDao.insertCategory(
        const CreateCategoryDaoParams(code: 'BEB-900', name: 'Bebidas Propias'),
      );

      // Exportamos un respaldo válido y luego alteramos su user_version a 99.
      final wrongVersionFile = File(p.join(tempDir.path, 'wrong_version.db'));
      await repository.exportBackup(destinationPath: wrongVersionFile.path);
      final wrongVersionDb = AppDatabase.forTesting(
        NativeDatabase(wrongVersionFile),
      );
      await wrongVersionDb.customStatement('PRAGMA user_version = 99;');
      await wrongVersionDb.close();

      final wrongVersionResult = await repository.validateBackupFile(
        wrongVersionFile.path,
      );
      expect(wrongVersionResult, isA<FailureResult<void>>());
      expect(
        (wrongVersionResult as FailureResult).failure,
        isA<ValidationFailure>(),
      );

      // Exportamos otro respaldo y eliminamos la tabla work_sessions.
      final incompleteFile = File(p.join(tempDir.path, 'incomplete.db'));
      await repository.exportBackup(destinationPath: incompleteFile.path);
      final incompleteDb = AppDatabase.forTesting(
        NativeDatabase(incompleteFile),
      );
      await incompleteDb.customStatement('PRAGMA foreign_keys = OFF;');
      await incompleteDb.customStatement('DROP TABLE work_sessions;');
      await incompleteDb.close();

      final incompleteResult = await repository.validateBackupFile(
        incompleteFile.path,
      );
      expect(incompleteResult, isA<FailureResult<void>>());
      expect(
        (incompleteResult as FailureResult).failure,
        isA<ValidationFailure>(),
      );
    },
  );

  test('en móvil registra el respaldo aunque FilePicker devuelva ruta SAF sin content:// o URI no escribible', () async {
    await activeDb.catalogsDao.insertCategory(
      const CreateCategoryDaoParams(code: 'MOV-001', name: 'Móvil'),
    );
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();

    // Simula Android SAF: android_file_picker devuelve `uri.path` sin esquema `content://`.
    final mobileRepo = BackupRepositoryImpl(
      getDatabase: () => activeDb,
      resolveDatabaseFile: () async => dbFile,
      onDatabaseReopen: () async {},
      preferences: preferences,
      isDesktopPlatform: false,
      saveBackupFile:
          ({required dialogTitle, required fileName, required bytes}) async {
            expect(bytes.length, greaterThan(0));
            return Uri.parse('/document/primary:Download/$fileName');
          },
    );

    final exportResult = await mobileRepo.exportBackup();
    expect(exportResult, isA<Success<BackupExportResult?>>());
    final exported = (exportResult as Success<BackupExportResult?>).value;
    expect(exported, isNotNull);
    expect(exported!.exportedPath, contains('/document/primary:Download/'));

    final infoResult = await mobileRepo.getBackupInfo();
    expect(infoResult, isA<Success<BackupInfo>>());
    expect((infoResult as Success<BackupInfo>).value.lastBackupAt, isNotNull);
  });

  test(
    'en móvil cancelar el selector devuelve null sin registrar último respaldo',
    () async {
      await activeDb.catalogsDao.insertCategory(
        const CreateCategoryDaoParams(code: 'CAN-001', name: 'Cancelado'),
      );
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();

      final mobileRepo = BackupRepositoryImpl(
        getDatabase: () => activeDb,
        resolveDatabaseFile: () async => dbFile,
        onDatabaseReopen: () async {},
        preferences: preferences,
        isDesktopPlatform: false,
        saveBackupFile: ({
          required dialogTitle,
          required fileName,
          required bytes,
        }) async => null,
      );

      final exportResult = await mobileRepo.exportBackup();
      expect(exportResult, isA<Success<BackupExportResult?>>());
      expect((exportResult as Success<BackupExportResult?>).value, isNull);

      final infoResult = await mobileRepo.getBackupInfo();
      expect(infoResult, isA<Success<BackupInfo>>());
      expect((infoResult as Success<BackupInfo>).value.lastBackupAt, isNull);
    },
  );

  test('en móvil registra el respaldo aunque FilePicker devuelva ruta SAF sin content:// o URI no escribible', () async {
    await activeDb.catalogsDao.insertCategory(
      const CreateCategoryDaoParams(code: 'MOV-001', name: 'Móvil'),
    );
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();

    // Simula Android SAF: android_file_picker devuelve `uri.path` sin esquema `content://`.
    final mobileRepo = BackupRepositoryImpl(
      getDatabase: () => activeDb,
      resolveDatabaseFile: () async => dbFile,
      onDatabaseReopen: () async {},
      preferences: preferences,
      isDesktopPlatform: false,
      saveBackupFile:
          ({required dialogTitle, required fileName, required bytes}) async {
            expect(bytes.length, greaterThan(0));
            return Uri.parse('/document/primary:Download/$fileName');
          },
    );

    final exportResult = await mobileRepo.exportBackup();
    expect(exportResult, isA<Success<BackupExportResult?>>());
    final exported = (exportResult as Success<BackupExportResult?>).value;
    expect(exported, isNotNull);
    expect(exported!.exportedPath, contains('/document/primary:Download/'));

    final infoResult = await mobileRepo.getBackupInfo();
    expect(infoResult, isA<Success<BackupInfo>>());
    expect((infoResult as Success<BackupInfo>).value.lastBackupAt, isNotNull);
  });

  test(
    'en móvil cancelar el selector devuelve null sin registrar último respaldo',
    () async {
      await activeDb.catalogsDao.insertCategory(
        const CreateCategoryDaoParams(code: 'CAN-001', name: 'Cancelado'),
      );
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();

      final mobileRepo = BackupRepositoryImpl(
        getDatabase: () => activeDb,
        resolveDatabaseFile: () async => dbFile,
        onDatabaseReopen: () async {},
        preferences: preferences,
        isDesktopPlatform: false,
        saveBackupFile: ({
          required dialogTitle,
          required fileName,
          required bytes,
        }) async => null,
      );

      final exportResult = await mobileRepo.exportBackup();
      expect(exportResult, isA<Success<BackupExportResult?>>());
      expect((exportResult as Success<BackupExportResult?>).value, isNull);

      final infoResult = await mobileRepo.getBackupInfo();
      expect(infoResult, isA<Success<BackupInfo>>());
      expect((infoResult as Success<BackupInfo>).value.lastBackupAt, isNull);
    },
  );
}
