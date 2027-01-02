import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/backup_info.dart';
import '../../domain/repositories/backup_repository.dart';

const String _lastBackupKey = 'stoko_last_backup_iso';
const List<int> _sqliteMagicHeader = [
  0x53,
  0x51,
  0x4C,
  0x69,
  0x74,
  0x65,
  0x20,
  0x66,
  0x6F,
  0x72,
  0x6D,
  0x61,
  0x74,
  0x20,
  0x33,
  0x00,
];
const Set<String> _requiredStokoTables = {
  'categories',
  'products',
  'packages',
  'product_packages',
  'variant_attributes',
  'variant_attribute_values',
  'product_variants',
  'product_variant_values',
  'product_optional_attributes',
  'people',
  'service_points',
  'point_stocks',
  'movements',
  'reconciliation_snapshots',
  'work_sessions',
  'work_shifts',
  'expense_categories',
  'expenses',
};

/// Función delegada para abrir el selector nativo y guardar los bytes del respaldo.
typedef SaveBackupFileCallback = Future<Uri?> Function({
  required String dialogTitle,
  required String fileName,
  required Uint8List bytes,
});

/// Implementación local de respaldo y restauración `.db` con WAL checkpoint,
/// validación de integridad/esquema y reinicio seguro de [AppDatabase].
final class BackupRepositoryImpl implements BackupRepository {
  BackupRepositoryImpl({
    required this._getDatabase,
    required this._onDatabaseReopen,
    Future<File> Function()? resolveDatabaseFile,
    this._preferences,
    SaveBackupFileCallback? saveBackupFile,
    bool? isDesktopPlatform,
  }) : _resolveDatabaseFile =
           resolveDatabaseFile ?? AppDatabase.resolveDatabaseFile,
       _saveBackupFile = saveBackupFile ?? _defaultSaveBackupFile,
       _isDesktopPlatform =
           isDesktopPlatform ??
           (Platform.isLinux || Platform.isMacOS || Platform.isWindows);

  final AppDatabase Function() _getDatabase;
  final Future<void> Function() _onDatabaseReopen;
  final Future<File> Function() _resolveDatabaseFile;
  final SharedPreferences? _preferences;
  final SaveBackupFileCallback _saveBackupFile;
  final bool _isDesktopPlatform;

  static Future<Uri?> _defaultSaveBackupFile({
    required String dialogTitle,
    required String fileName,
    required Uint8List bytes,
  }) {
    return FilePicker.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      bytes: bytes,
    );
  }

  @override
  Future<Result<BackupInfo>> getBackupInfo() async {
    try {
      final db = _getDatabase();
      final dbFile = await _resolveDatabaseFile();
      final exists = dbFile.existsSync();
      final sizeBytes = exists ? dbFile.lengthSync() : 0;
      final lastModified = exists ? dbFile.lastModifiedSync() : null;
      final rawBackupIso = _preferences?.get(_lastBackupKey);
      final lastBackupIso = rawBackupIso is String ? rawBackupIso : null;
      final lastBackupAt = lastBackupIso == null
          ? null
          : DateTime.tryParse(lastBackupIso);

      return Success(
        BackupInfo(
          databasePath: dbFile.path,
          databaseSizeBytes: sizeBytes,
          schemaVersion: db.schemaVersion,
          lastModifiedAt: lastModified,
          lastBackupAt: lastBackupAt,
        ),
      );
    } catch (error) {
      return FailureResult(
        DatabaseFailure(
          'No se pudo consultar la información de la base: $error',
        ),
      );
    }
  }

  @override
  Future<Result<BackupExportResult?>> exportBackup({
    String? destinationPath,
  }) async {
    try {
      final db = _getDatabase();
      // Volcar WAL antes de leer/copiar el archivo .db para garantizar consistencia.
      await db.checkpointWal();

      final dbFile = await _resolveDatabaseFile();
      if (!await dbFile.exists()) {
        return const FailureResult(
          NotFoundFailure('No se encontró el archivo de base de datos local.'),
        );
      }

      final bytes = await dbFile.readAsBytes();
      final now = DateTime.now();
      final stamp = Formatters.formatFileTimestamp(now);
      final suggestedName = 'stoko_backup_$stamp.db';

      String? targetPath = destinationPath;
      if (targetPath != null && targetPath.trim().isNotEmpty) {
        final target = File(targetPath);
        await target.parent.create(recursive: true);
        await target.writeAsBytes(bytes, flush: true);
      } else {
        final savedUri = await _saveBackupFile(
          dialogTitle: 'Guardar respaldo de Stoko',
          fileName: suggestedName,
          bytes: Uint8List.fromList(bytes),
        );
        if (savedUri == null) {
          return const Success(null);
        }
        targetPath = savedUri.scheme == 'file'
            ? savedUri.toFilePath()
            : savedUri.toString();
        if (targetPath.trim().isEmpty) {
          return const Success(null);
        }
        // En escritorio aseguramos la escritura si el picker devolvió file:// sin escribir.
        // En móvil (Android SAF / iOS DocumentPicker) el plugin ya escribió los bytes
        // y la ruta devuelta (ej. `/document/primary:...`) no es escribible con dart:io.
        if (_isDesktopPlatform && savedUri.scheme == 'file') {
          final target = File(targetPath);
          if (!await target.exists() || await target.length() != bytes.length) {
            await target.writeAsBytes(bytes, flush: true);
          }
        }
      }

      await _preferences?.setString(_lastBackupKey, now.toIso8601String());

      return Success(
        BackupExportResult(
          exportedPath: targetPath,
          fileSizeBytes: bytes.length,
          exportedAt: now,
        ),
      );
    } catch (error) {
      return FailureResult(
        DatabaseFailure('No se pudo exportar el respaldo: $error'),
      );
    }
  }

  @override
  Future<Result<void>> validateBackupFile(String sourcePath) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      return const FailureResult(
        ValidationFailure('El archivo seleccionado no existe.'),
      );
    }
    final length = await sourceFile.length();
    if (length < 100) {
      return const FailureResult(
        ValidationFailure(
          'El archivo es demasiado pequeño para ser un respaldo SQLite válido.',
        ),
      );
    }

    final header = await sourceFile
        .openRead(0, 16)
        .fold<List<int>>(<int>[], (acc, chunk) => acc..addAll(chunk));
    if (header.length < 16 || !_matchesSqliteHeader(header)) {
      return const FailureResult(
        ValidationFailure(
          'El archivo seleccionado no es una base de datos SQLite válida.',
        ),
      );
    }

    // Validamos sobre una copia temporal sin instanciar AppDatabase dos veces ni alterar el archivo original.
    final tempDir = await Directory.systemTemp.createTemp('stoko_validate_');
    final tempDbFile = File(p.join(tempDir.path, 'candidate.db'));
    _BackupProbeDatabase? probeDb;
    int? detectedSchemaVersion;
    try {
      await sourceFile.copy(tempDbFile.path);
      probeDb = _BackupProbeDatabase(
        NativeDatabase(
          tempDbFile,
          setup: (rawDb) {
            // Lee PRAGMA user_version antes de que Drift ejecute su estrategia de apertura.
            final rows = rawDb.select('PRAGMA user_version;');
            if (rows.isNotEmpty) {
              final raw = rows.first.values.first;
              detectedSchemaVersion = raw is int
                  ? raw
                  : int.tryParse(raw.toString());
            }
          },
        ),
      );

      final integrityRows = await probeDb
          .customSelect('PRAGMA integrity_check;')
          .get();
      final integrityOk =
          integrityRows.length == 1 &&
          integrityRows.first.data.values.first.toString().toLowerCase() ==
              'ok';
      if (!integrityOk) {
        return const FailureResult(
          ValidationFailure('El archivo de respaldo está dañado o incompleto.'),
        );
      }

      final expectedVersion = _getDatabase().schemaVersion;
      if (detectedSchemaVersion != expectedVersion) {
        return FailureResult(
          ValidationFailure(
            'La versión del respaldo (v${detectedSchemaVersion ?? 0}) no es compatible con Stoko v$expectedVersion.',
          ),
        );
      }

      final tableRows = await probeDb
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table';")
          .get();
      final foundTables = tableRows
          .map((row) => row.read<String>('name'))
          .toSet();
      if (!foundTables.containsAll(_requiredStokoTables)) {
        return const FailureResult(
          ValidationFailure(
            'El archivo SQLite no corresponde al esquema de Stoko.',
          ),
        );
      }

      return const Success(null);
    } catch (error) {
      return FailureResult(
        ValidationFailure('No se pudo verificar el respaldo SQLite: $error'),
      );
    } finally {
      await probeDb?.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    }
  }

  @override
  Future<Result<void>> restoreBackup(String sourcePath) async {
    final validation = await validateBackupFile(sourcePath);
    if (validation case FailureResult(:final failure)) {
      return FailureResult(failure);
    }

    final targetFile = await _resolveDatabaseFile();
    final safetyBackup = File('${targetFile.path}.restore_bak');
    var hasSafetyBackup = false;
    var activeDbClosed = false;

    try {
      final activeDb = _getDatabase();
      await activeDb.checkpointWal();
      if (await targetFile.exists()) {
        await targetFile.copy(safetyBackup.path);
        hasSafetyBackup = true;
      }

      // Cerrar la conexión activa antes de reemplazar el archivo en disco.
      await activeDb.close();
      activeDbClosed = true;
      await _deleteSidecarFiles(targetFile.path);

      await targetFile.parent.create(recursive: true);
      await File(sourcePath).copy(targetFile.path);

      // Reabrir AppDatabase sobre el archivo restaurado (esquema v1).
      await _onDatabaseReopen();

      if (hasSafetyBackup && await safetyBackup.exists()) {
        await safetyBackup.delete();
      }
      return const Success(null);
    } catch (error) {
      // Rollback al respaldo previo si algo falló durante la restauración.
      if (hasSafetyBackup && await safetyBackup.exists()) {
        await _deleteSidecarFiles(targetFile.path);
        await safetyBackup.copy(targetFile.path);
        await safetyBackup.delete();
        await _onDatabaseReopen();
      } else if (activeDbClosed) {
        // Evita dejar la instancia de AppDatabase cerrada si falló antes de existir respaldo previo.
        await _onDatabaseReopen();
      }
      return FailureResult(
        DatabaseFailure('No se pudo restaurar el respaldo: $error'),
      );
    }
  }

  bool _matchesSqliteHeader(List<int> bytes) {
    for (var i = 0; i < _sqliteMagicHeader.length; i++) {
      if (bytes[i] != _sqliteMagicHeader[i]) return false;
    }
    return true;
  }

  Future<void> _deleteSidecarFiles(String dbPath) async {
    for (final suffix in const ['-wal', '-shm', '-journal']) {
      final file = File('$dbPath$suffix');
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}

/// Base de solo lectura temporal para verificar integridad y tablas SQLite sin abrir otra instancia de [AppDatabase].
final class _BackupProbeDatabase extends drift.GeneratedDatabase {
  _BackupProbeDatabase(super.executor);

  @override
  Iterable<drift.TableInfo<drift.Table, Object?>> get allTables => const [];

  @override
  int get schemaVersion => 1;

  @override
  drift.MigrationStrategy get migration => drift.MigrationStrategy(
    onCreate: (_) async {},
    onUpgrade: (_, _, _) async {},
  );
}
