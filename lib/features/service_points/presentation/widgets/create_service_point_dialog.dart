import 'package:material_ui/material_ui.dart';

import '../../../../core/error/result.dart';
import '../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../core/presentation/widgets/mexico_timezone_dropdown.dart';
import '../../../../core/presentation/widgets/smart_dropdown_field.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/timezone_controller.dart';
import '../../domain/entities/carry_over_mode.dart';
import '../../domain/entities/service_point.dart';
import '../../domain/repositories/service_points_repository.dart';

/// Formulario adaptativo para crear un punto de servicio con las 3 modalidades de inicio.
Future<bool?> showCreateServicePointDialog({
  required BuildContext context,
  required List<ServicePoint> existingPoints,
  required Future<Result<List<CarryOverCandidate>>> Function(
    String originPointId,
  )
  onLoadCandidates,
  required Future<String?> Function(CreateServicePointParams params) onSave,
}) {
  return showAppDialog<bool>(
    context: context,
    fullScreenOnMobile: true,
    builder: (_) => _CreateServicePointDialog(
      existingPoints: existingPoints,
      onLoadCandidates: onLoadCandidates,
      onSave: onSave,
    ),
  );
}

class _CreateServicePointDialog extends StatefulWidget {
  const _CreateServicePointDialog({
    required this.existingPoints,
    required this.onLoadCandidates,
    required this.onSave,
  });

  final List<ServicePoint> existingPoints;
  final Future<Result<List<CarryOverCandidate>>> Function(String originPointId)
  onLoadCandidates;
  final Future<String?> Function(CreateServicePointParams params) onSave;

  @override
  State<_CreateServicePointDialog> createState() =>
      _CreateServicePointDialogState();
}

class _CreateServicePointDialogState extends State<_CreateServicePointDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  CarryOverMode _mode = CarryOverMode.startEmpty;
  late String _selectedTimezone = detectDefaultMexicoTimezone();
  String? _originPointId;
  bool _loadingCandidates = false;
  String? _candidatesError;
  List<CarryOverCandidate> _candidates = const [];
  Set<String> _selectedProductIds = {};
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _hasOriginPoints => widget.existingPoints.isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (_hasOriginPoints) {
      _originPointId = widget.existingPoints.first.id;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _onModeChanged(CarryOverMode nextMode) async {
    if (_mode == nextMode) return;
    setState(() {
      _mode = nextMode;
      _errorMessage = null;
    });
    if (nextMode != CarryOverMode.startEmpty && _originPointId != null) {
      await _loadCandidates(_originPointId!);
    }
  }

  Future<void> _loadCandidates(String originPointId) async {
    setState(() {
      _loadingCandidates = true;
      _candidatesError = null;
    });
    final result = await widget.onLoadCandidates(originPointId);
    if (!mounted) return;
    switch (result) {
      case FailureResult(:final failure):
        setState(() {
          _loadingCandidates = false;
          _candidates = const [];
          _selectedProductIds = {};
          _candidatesError = failure.message;
        });
      case Success(:final value):
        setState(() {
          _loadingCandidates = false;
          _candidates = value;
          // Por defecto todos marcados para que el operador solo desmarque perecederos.
          _selectedProductIds = value.map((c) => c.product.id).toSet();
        });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_mode != CarryOverMode.startEmpty && _originPointId == null) {
      setState(() => _errorMessage = 'Selecciona un punto de origen.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final error = await widget.onSave(
      CreateServicePointParams(
        name: _nameController.text,
        startDate: DateTime.now().toUtc(),
        timezone: _selectedTimezone,
        carryOverMode: _mode,
        originPointId: _mode == CarryOverMode.startEmpty
            ? null
            : _originPointId,
        selectedProductIds: _mode == CarryOverMode.startEmpty
            ? const {}
            : _selectedProductIds,
      ),
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = error;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppDialog(
      title: 'Nuevo punto de servicio',
      confirmText: 'Crear punto',
      maxWidth: AppLayout.compactMaxWidth,
      fullScreenOnMobile: true,
      isSubmitting: _isSubmitting,
      errorMessage: _errorMessage,
      onConfirm: _submit,
      content: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Nombre del punto o jornada',
                hintText: 'Ej. Tianguis Domingo, Feria Centro',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingresa un nombre para el punto de servicio.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppInsets.md),
            MexicoTimezoneDropdown(
              initialTimezone: _selectedTimezone,
              enabled: !_isSubmitting,
              onSelected: (tzId) => _selectedTimezone = tzId,
            ),
            const SizedBox(height: AppInsets.lg),
            Text(
              'Modalidad de inicio',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppInsets.sm),
            _ModeOptionCard(
              title: 'Empezar en cero',
              subtitle: 'Todo el catálogo inicia con Bodega = 0 y Venta = 0.',
              selected: _mode == CarryOverMode.startEmpty,
              enabled: !_isSubmitting,
              onTap: () => _onModeChanged(CarryOverMode.startEmpty),
            ),
            const SizedBox(height: AppInsets.sm),
            _ModeOptionCard(
              title: 'Traer sobrante y pasar todo a Bodega',
              subtitle: _hasOriginPoints
                  ? 'Suma Bodega + Venta del punto origen y lo carga en Bodega (Venta = 0).'
                  : 'Disponible cuando exista al menos un punto previo.',
              selected: _mode == CarryOverMode.allToWarehouse,
              enabled: !_isSubmitting && _hasOriginPoints,
              onTap: () => _onModeChanged(CarryOverMode.allToWarehouse),
            ),
            const SizedBox(height: AppInsets.sm),
            _ModeOptionCard(
              title: 'Traer sobrante tal como quedó',
              subtitle: _hasOriginPoints
                  ? 'Conserva los mismos saldos de Bodega y Venta del punto origen.'
                  : 'Disponible cuando exista al menos un punto previo.',
              selected: _mode == CarryOverMode.keepDistribution,
              enabled: !_isSubmitting && _hasOriginPoints,
              onTap: () => _onModeChanged(CarryOverMode.keepDistribution),
            ),
            if (_mode != CarryOverMode.startEmpty && _hasOriginPoints) ...[
              const SizedBox(height: AppInsets.lg),
              SmartDropdownField<String>(
                label: 'Punto de servicio de origen',
                initialValue: _originPointId,
                enabled: !_isSubmitting,
                entries: widget.existingPoints
                    .map(
                      (point) => DropdownMenuEntry<String>(
                        value: point.id,
                        label: point.name,
                      ),
                    )
                    .toList(growable: false),
                onSelected: (value) {
                  if (value == null) return;
                  setState(() => _originPointId = value);
                  _loadCandidates(value);
                },
              ),
              const SizedBox(height: AppInsets.md),
              _buildCarryOverChecklist(theme, colors),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCarryOverChecklist(ThemeData theme, ColorScheme colors) {
    if (_loadingCandidates) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppInsets.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_candidatesError != null) {
      return Text(
        _candidatesError!,
        style: theme.textTheme.bodyMedium?.copyWith(color: colors.error),
      );
    }
    if (_candidates.isEmpty) {
      return Text(
        'El punto origen no tiene sobrantes con saldo positivo. El nuevo punto iniciará en cero.',
        style: theme.textTheme.bodySmall?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Arrastre selectivo (${_selectedProductIds.length}/${_candidates.length})',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: _isSubmitting
                  ? null
                  : () {
                      setState(() {
                        if (_selectedProductIds.length == _candidates.length) {
                          _selectedProductIds = {};
                        } else {
                          _selectedProductIds = _candidates
                              .map((c) => c.product.id)
                              .toSet();
                        }
                      });
                    },
              child: Text(
                _selectedProductIds.length == _candidates.length
                    ? 'Desmarcar todo'
                    : 'Marcar todo',
              ),
            ),
          ],
        ),
        Text(
          'Desmarca los productos que no quieras trasladar al siguiente punto.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppInsets.sm),
        for (final candidate in _candidates)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _selectedProductIds.contains(candidate.product.id),
            onChanged: _isSubmitting
                ? null
                : (checked) {
                    setState(() {
                      if (checked == true) {
                        _selectedProductIds.add(candidate.product.id);
                      } else {
                        _selectedProductIds.remove(candidate.product.id);
                      }
                    });
                  },
            title: Text(
              candidate.product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              _candidateSummary(candidate),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  String _candidateSummary(CarryOverCandidate candidate) {
    final allow = candidate.product.allowDecimals;
    final unit = candidate.product.baseUnit;
    final warehouse = candidate.warehouseStock.format(allowDecimals: allow);
    final sales = candidate.salesStock.format(allowDecimals: allow);
    final total = candidate.totalStock.format(allowDecimals: allow);
    if (_mode == CarryOverMode.allToWarehouse) {
      return 'Total a Bodega: $total $unit (Bodega: $warehouse, Venta: $sales)';
    }
    return 'Bodega: $warehouse $unit · Venta: $sales $unit';
  }
}

class _ModeOptionCard extends StatelessWidget {
  const _ModeOptionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(
          color: selected ? colors.primary : colors.outlineVariant,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(AppInsets.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: !enabled
                    ? colors.outline
                    : (selected ? colors.primary : colors.onSurfaceVariant),
              ),
              const SizedBox(width: AppInsets.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: enabled ? colors.onSurface : colors.outline,
                      ),
                    ),
                    const SizedBox(height: AppInsets.xs),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
