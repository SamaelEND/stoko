import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/responsive.dart';
import '../../../backup/presentation/cubit/backup_cubit.dart';
import '../../../backup/presentation/cubit/backup_state.dart';
import '../../../backup/presentation/views/backup_view.dart';
import '../../../service_points/presentation/cubit/service_points_cubit.dart';
import '../../../service_points/presentation/views/service_points_view.dart';
import 'settings_appearance_view.dart';
import '../widgets/settings_desktop_overview.dart';
import '../widgets/settings_desktop_sidebar.dart';
import '../widgets/settings_sections.dart';

/// Secciones del shell dedicado de Configuración.
enum SettingsSection {
  servicePoints,
  backup,
  appearance;

  String get title => switch (this) {
    SettingsSection.servicePoints => 'Puntos de servicio',
    SettingsSection.backup => 'Respaldo',
    SettingsSection.appearance => 'Apariencia',
  };

  String get subtitle => switch (this) {
    SettingsSection.servicePoints => 'Gestiona y cierra puntos activos',
    SettingsSection.backup => 'Exporta o restaura tu base SQLite',
    SettingsSection.appearance => 'Tema claro u oscuro de la app',
  };

  IconData get icon => switch (this) {
    SettingsSection.servicePoints => Icons.storefront_outlined,
    SettingsSection.backup => Icons.backup_outlined,
    SettingsSection.appearance => Icons.palette_outlined,
  };
}

/// Shell dedicado a pantalla completa para Configuración:
/// - Escritorio/tablet: sidebar propio agrupado con «Volver a operación».
/// - Móvil: navegación apilada con `AppBar`, subtítulo reactivo y `PopScope`.
class SettingsView extends StatefulWidget {
  const SettingsView({
    super.key,
    required this.onBackToOperations,
    this.initialSection,
  });

  final VoidCallback onBackToOperations;
  final SettingsSection? initialSection;

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final GlobalKey<ScaffoldState> _tabletScaffoldKey =
      GlobalKey<ScaffoldState>();
  late SettingsSection? _selected = widget.initialSection;
  bool? _sidebarExtendedOverride;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BackupCubit>().loadInfo();
    });
  }

  void _selectSection(SettingsSection? section) {
    if (_tabletScaffoldKey.currentState?.isDrawerOpen ?? false) {
      _tabletScaffoldKey.currentState?.closeDrawer();
    }
    setState(() => _selected = section);
  }

  void _handleSystemBack({required bool compact}) {
    if (_tabletScaffoldKey.currentState?.isDrawerOpen ?? false) {
      _tabletScaffoldKey.currentState?.closeDrawer();
      return;
    }
    if (compact && _selected != null) {
      _selectSection(null);
      return;
    }
    widget.onBackToOperations();
  }

  @override
  Widget build(BuildContext context) {
    // Configuración conserva su propio shell con rail + drawer en tabletSmall.
    final compact =
        context.screenClass == ScreenClass.mobile || context.isShort;
    final colors = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final spState = context.watch<ServicePointsCubit>().state;
    final backupState = context.watch<BackupCubit>().state;
    final pointsCount = spState.servicePoints.length;
    final activePointsCount = spState.servicePoints
        .where((p) => p.isActive)
        .length;
    final activePoint = spState.activePoint;
    final activePointName = activePoint?.name ?? '';

    final workspace = AnimatedSwitcher(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeOutCubic,
      child: KeyedSubtree(
        key: ValueKey(_selected?.name ?? 'overview'),
        child: switch (_selected) {
          null =>
            compact
                ? SettingsMobileOverview(
                    activePointName: activePointName,
                    activePointTimezone: activePoint?.timezone,
                    isActivePointOpen: activePoint?.isActive ?? false,
                    pointsCount: pointsCount,
                    onSelect: _selectSection,
                  )
                : SettingsDesktopOverview(
                    activePointName: activePointName,
                    activePointTimezone: activePoint?.timezone,
                    isActivePointOpen: activePoint?.isActive ?? false,
                    pointsCount: pointsCount,
                    activePointsCount: activePointsCount,
                    lastBackupAt: backupState.info?.lastBackupAt,
                    isBackupLoading:
                        backupState.status == BackupStatus.initial ||
                        backupState.status == BackupStatus.loading,
                  ),
          SettingsSection.servicePoints => ServicePointsView(
            showHeader: !compact,
          ),
          SettingsSection.backup => BackupView(
            showHeader: !compact,
            onGoToServicePoints: () =>
                _selectSection(SettingsSection.servicePoints),
            onDatabaseRestored: () async {},
          ),
          SettingsSection.appearance => SettingsAppearanceView(
            showHeader: !compact,
          ),
        },
      ),
    );

    if (compact) {
      final pointsLabel = pointsCount == 1
          ? '1 punto registrado'
          : '$pointsCount puntos registrados';
      final appBarSubtitle = switch (_selected) {
        null => activePointName,
        SettingsSection.servicePoints => pointsLabel,
        SettingsSection.backup => 'Base de datos SQLite local',
        SettingsSection.appearance => 'Preferencias de tema',
      };

      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _handleSystemBack(compact: true);
        },
        child: Scaffold(
          backgroundColor: colors.surface,
          appBar: AppBar(
            leading: IconButton(
              tooltip: _selected == null
                  ? 'Volver a operación'
                  : 'Volver a Configuración',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: _selected == null
                  ? widget.onBackToOperations
                  : () => _selectSection(null),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selected?.title ?? 'Configuración',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (appBarSubtitle.isNotEmpty)
                  Text(
                    appBarSubtitle,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(height: 1, color: colors.outlineVariant),
            ),
          ),
          body: SafeArea(child: workspace),
        ),
      );
    }

    final screenClass = context.screenClass;
    final useOverlayDrawer = screenClass == ScreenClass.tabletSmall;
    final defaultExtended =
        screenClass == ScreenClass.desktop ||
        screenClass == ScreenClass.monitor;
    final extendedSidebar = _sidebarExtendedOverride ?? defaultExtended;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleSystemBack(compact: false);
      },
      child: Scaffold(
        key: _tabletScaffoldKey,
        backgroundColor: colors.surface,
        drawer: useOverlayDrawer
            ? Drawer(
                child: SafeArea(
                  child: SettingsDesktopSidebar(
                    selected: _selected,
                    activePointName: activePointName,
                    pointsCount: pointsCount,
                    extended: true,
                    inDrawer: true,
                    onSelect: _selectSection,
                    onBackToOperations: () {
                      _tabletScaffoldKey.currentState?.closeDrawer();
                      widget.onBackToOperations();
                    },
                    onToggleExtended: () =>
                        _tabletScaffoldKey.currentState?.closeDrawer(),
                  ),
                ),
              )
            : null,
        body: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsDesktopSidebar(
                selected: _selected,
                activePointName: activePointName,
                pointsCount: pointsCount,
                extended: useOverlayDrawer ? false : extendedSidebar,
                onSelect: _selectSection,
                onBackToOperations: widget.onBackToOperations,
                onToggleExtended: useOverlayDrawer
                    ? () => _tabletScaffoldKey.currentState?.openDrawer()
                    : () => setState(
                        () => _sidebarExtendedOverride = !extendedSidebar,
                      ),
              ),
              Expanded(child: workspace),
            ],
          ),
        ),
      ),
    );
  }
}
