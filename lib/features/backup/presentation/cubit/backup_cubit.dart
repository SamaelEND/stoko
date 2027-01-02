import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/result.dart';
import '../../domain/entities/backup_info.dart';
import '../../domain/usecases/backup_usecases.dart';
import 'backup_state.dart';

/// Cubit de coordinación para consultar estado, exportar y restaurar respaldos `.db`.
class BackupCubit extends Cubit<BackupState> {
  BackupCubit({
    required this._getBackupInfo,
    required this._exportBackup,
    required this._restoreBackup,
  }) : super(const BackupState());

  final GetBackupInfoUseCase _getBackupInfo;
  final ExportBackupUseCase _exportBackup;
  final RestoreBackupUseCase _restoreBackup;

  Future<void> loadInfo() async {
    emit(state.copyWith(status: BackupStatus.loading, clearError: true));
    try {
      final result = await _getBackupInfo();
      if (isClosed) return;
      switch (result) {
        case Success(:final value):
          emit(
            state.copyWith(
              status: BackupStatus.ready,
              info: value,
              clearError: true,
            ),
          );
        case FailureResult(:final failure):
          emit(
            state.copyWith(
              status: BackupStatus.failure,
              errorMessage: failure.message,
            ),
          );
      }
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: BackupStatus.failure,
          errorMessage: 'No se pudo consultar el respaldo: $error',
        ),
      );
    }
  }

  /// Exporta respaldo `.db`. Devuelve `null` si el usuario canceló, o el resultado/error.
  Future<({BackupExportResult? result, String? error})> exportBackup({
    String? destinationPath,
  }) async {
    emit(state.copyWith(isExporting: true, clearError: true));
    final res = await _exportBackup(destinationPath: destinationPath);
    if (isClosed) {
      return switch (res) {
        Success(:final value) => (result: value, error: null),
        FailureResult(:final failure) => (result: null, error: failure.message),
      };
    }
    switch (res) {
      case Success(:final value):
        emit(
          state.copyWith(
            isExporting: false,
            lastExportedPath: value?.exportedPath,
          ),
        );
        if (value != null) {
          await loadInfo();
        }
        return (result: value, error: null);
      case FailureResult(:final failure):
        emit(state.copyWith(isExporting: false, errorMessage: failure.message));
        return (result: null, error: failure.message);
    }
  }

  /// Restaura la base desde [sourcePath]. Devuelve `null` en éxito o mensaje de error.
  Future<String?> restoreBackup(String sourcePath) async {
    emit(state.copyWith(isRestoring: true, clearError: true));
    final res = await _restoreBackup(sourcePath);
    // Al restaurar, databaseEpoch puede recrear el subárbol y cerrar este Cubit.
    if (isClosed) {
      return switch (res) {
        Success() => null,
        FailureResult(:final failure) => failure.message,
      };
    }
    switch (res) {
      case Success():
        emit(state.copyWith(isRestoring: false));
        await loadInfo();
        return null;
      case FailureResult(:final failure):
        emit(state.copyWith(isRestoring: false, errorMessage: failure.message));
        return failure.message;
    }
  }
}
