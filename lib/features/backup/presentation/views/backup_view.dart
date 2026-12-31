import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_confirm_dialog.dart';
import '../../../../core/presentation/widgets/app_page_header.dart';
import '../../../../core/presentation/widgets/content_bounds.dart';
import '../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../core/theme/app_custom_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/extensions/notification_utils.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/backup_info.dart';
import '../cubit/backup_cubit.dart';
import '../cubit/backup_state.dart';

/// Vista de respaldo y restauración local de la base de datos SQLite (`.db`).
class BackupView extends StatefulWidget {
  const BackupView({
    super.key,
    required this.onGoToServicePoints,
    required this.onDatabaseRestored,
    this.showHeader = true,
  });

  final VoidCallback onGoToServicePoints;
  final Future<void> Function() onDatabaseRestored;
  final bool showHeader;

  @override
  State<BackupView> createState() => _BackupViewState();
}

class _BackupViewState extends State<BackupView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BackupCubit>().loadInfo();
    });
  }

  Future<void> _exportBackup(BuildContext context) async {
    final outcome = await context.read<BackupCubit>().exportBackup();
    if (!context.mounted) return;
    if (outcome.error != null) {
      context.showNotificationError(message: outcome.error!);
      return;
    }
    if (outcome.result != null) {
      context.showNotificationSuccess(
        message:
            'Respaldo guardado (${_formatBytes(outcome.result!.fileSizeBytes)}).',
      );
    }
  }

  Future<void> _pickAndRestoreBackup(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final List<PlatformFile> pickedFiles;
    try {
      pickedFiles = await FilePicker.pickFiles(
        dialogTitle: 'Seleccionar respaldo de Stoko (.db)',
        type: FileType.any,
      );
    } catch (error) {
      if (!context.mounted) return;
      context.showNotificationError(
        message: 'No se pudo abrir el selector: $error',
      );
      return;
    }
    if (pickedFiles.isEmpty || !context.mounted) return;
    final selectedFile = pickedFiles.first;
    final path = selectedFile.path;
    if (path == null || path.trim().isEmpty) {
      context.showNotificationError(
        message: 'No se pudo leer la ruta del archivo seleccionado.',
      );
      return;
    }

    final confirmed = await showAppConfirmDialog(
      context: context,
      title: 'Restaurar respaldo',
      message:
          'Se validará la integridad del archivo seleccionado y se reemplazarán todos los datos locales actuales de Stoko. Esta acción no se puede deshacer.\n\nArchivo: ${selectedFile.name}',
      confirmLabel: 'Restaurar ahora',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final error = await context.read<BackupCubit>().restoreBackup(path);
    if (error != null) {
      if (context.mounted) {
        context.showNotificationError(message: error);
      } else if (messenger.mounted) {
        messenger.context.showNotificationError(message: error);
      }
      return;
    }

    // Al restaurar, databaseEpoch recrea el subárbol; mostramos confirmación
    // usando el contexto del messenger raíz si esta vista ya se desmontó.
    await widget.onDatabaseRestored();
    const successMsg = 'Respaldo restaurado y datos recargados correctamente.';
    if (context.mounted) {
      context.showNotificationSuccess(message: successMsg);
    } else if (messenger.mounted) {
      messenger.context.showNotificationSuccess(message: successMsg);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          if (widget.showHeader)
            AppPageHeader(
              sectionLabel: 'Configuración',
              title: 'Respaldo SQLite',
              showServicePointPill: false,
              onManageServicePoints: widget.onGoToServicePoints,
            ),
          Expanded(
            child: BlocBuilder<BackupCubit, BackupState>(
              builder: (context, state) {
                if (state.status == BackupStatus.initial ||
                    state.status == BackupStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == BackupStatus.failure &&
                    state.info == null) {
                  return ContentBounds(
                    child: GenericEmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'No se pudo leer la base local',
                      subtitle:
                          state.errorMessage ?? 'Ocurrió un error inesperado.',
                      actionLabel: 'Reintentar',
                      onAction: () => context.read<BackupCubit>().loadInfo(),
                      isError: true,
                    ),
                  );
                }

                final info = state.info;
                return ContentBounds(
                  maxWidth: 900,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (info != null) _DatabaseStatusCard(info: info),
                        const SizedBox(height: AppInsets.lg),
                        _ActionCard(
                          icon: Icons.cloud_download_outlined,
                          accentColor: Theme.of(context).colorScheme.primary,
                          title: 'Exportar respaldo (.db)',
                          description: 'Ejecuta un volcado seguro (WAL checkpoint) y guarda una copia exacta de tu base SQLite en la carpeta que elijas.',
                          buttonLabel: 'Exportar respaldo',
                          isLoading: state.isExporting,
                          onPressed: state.isBusy
                              ? null
                              : () => _exportBackup(context),
                        ),
                        const SizedBox(height: AppInsets.md),
                        _ActionCard(
                          icon: Icons.restore_page_outlined,
                          accentColor: context.customColors.feedbackWarning,
                          title: 'Restaurar respaldo (.db)',
                          description: 'Valida la integridad y el esquema de Stoko antes de reemplazar la base activa y recargar toda la información.',
                          buttonLabel: 'Seleccionar archivo .db',
                          isLoading: state.isRestoring,
                          isOutlined: true,
                          onPressed: state.isBusy
                              ? null
                              : () => _pickAndRestoreBackup(context),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DatabaseStatusCard extends StatelessWidget {
  const _DatabaseStatusCard({required this.info});

  final BackupInfo info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppInsets.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppInsets.sm,
              runSpacing: AppInsets.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(Icons.storage_rounded, color: custom.feedbackSuccess),
                Text(
                  'Base de datos local',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Chip(label: Text('Esquema v${info.schemaVersion}')),
              ],
            ),
            const SizedBox(height: AppInsets.md),
            Wrap(
              spacing: AppInsets.xl,
              runSpacing: AppInsets.sm,
              children: [
                _InfoMetric(
                  label: 'Tamaño actual',
                  value: _formatBytes(info.databaseSizeBytes),
                ),
                _InfoMetric(
                  label: 'Última modificación',
                  value: info.lastModifiedAt != null
                      ? Formatters.formatDateTime(info.lastModifiedAt!)
                      : 'Sin cambios aún',
                ),
                _InfoMetric(
                  label: 'Último respaldo',
                  value: info.lastBackupAt != null
                      ? Formatters.formatDateTime(info.lastBackupAt!)
                      : 'Sin respaldos registrados',
                ),
              ],
            ),
            const SizedBox(height: AppInsets.md),
            Text(
              info.databasePath,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoMetric extends StatelessWidget {
  const _InfoMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppInsets.xs),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.isLoading,
    required this.onPressed,
    this.isOutlined = false,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String description;
  final String buttonLabel;
  final bool isLoading;
  final VoidCallback? onPressed;
  final bool isOutlined;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final buttonChild = isLoading
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(buttonLabel);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppInsets.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: accentColor),
                const SizedBox(width: AppInsets.sm),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppInsets.sm),
            Text(
              description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppInsets.lg),
            Align(
              alignment: Alignment.centerLeft,
              child: isOutlined
                  ? OutlinedButton(onPressed: onPressed, child: buttonChild)
                  : FilledButton(onPressed: onPressed, child: buttonChild),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
  final mb = kb / 1024;
  return '${mb.toStringAsFixed(2)} MB';
}
