import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../utils/timezone_controller.dart';

/// Dropdown desplegable estándar y buscable de Stoko:
/// - Se despliega debajo del campo con altura acotada (`maxMenuHeight` / 40% de pantalla)
///   y scroll interno para no cubrir toda la pantalla ni ocultar el campo de escritura.
/// - Soporta filtrado sin acentos por defecto (o personalizado vía `filterCallback`),
///   validación en `Form` y auto-corrección al perder el foco (`onFocusLost`).
class SmartDropdownField<T> extends StatefulWidget {
  const SmartDropdownField({
    super.key,
    required this.label,
    required this.entries,
    required this.onSelected,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.validator,
    this.onFocusLost,
    this.filterCallback,
    this.leadingIcon,
    this.enabled = true,
    this.hintText,
    this.maxMenuHeight = 260,
  });

  final String label;
  final List<DropdownMenuEntry<T>> entries;
  final ValueChanged<T?> onSelected;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final T? initialValue;
  final String? Function(String text)? validator;
  final ValueChanged<String>? onFocusLost;
  final FilterCallback<T>? filterCallback;
  final Widget? leadingIcon;
  final bool enabled;
  final String? hintText;
  final double maxMenuHeight;

  @override
  State<SmartDropdownField<T>> createState() => _SmartDropdownFieldState<T>();
}

class _SmartDropdownFieldState<T> extends State<SmartDropdownField<T>> {
  final GlobalKey<FormFieldState<T>> _fieldKey = GlobalKey<FormFieldState<T>>();
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;

  TextEditingController get _effectiveController =>
      widget.controller ?? (_internalController ??= TextEditingController());

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _syncInternalControllerText();
    _effectiveFocusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant SmartDropdownField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(
        _handleFocusChange,
      );
      _effectiveFocusNode.addListener(_handleFocusChange);
    }
    if (widget.controller == null &&
        oldWidget.initialValue != widget.initialValue) {
      _syncInternalControllerText();
    }
    if (!oldWidget.enabled && widget.enabled) {
      _effectiveFocusNode.canRequestFocus = true;
    }
  }

  void _syncInternalControllerText() {
    if (widget.controller != null) return;
    final match = widget.entries
        .where((e) => e.value == widget.initialValue)
        .firstOrNull;
    if (match != null) {
      _effectiveController.text = match.label;
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChange);
    _internalFocusNode?.dispose();
    _internalController?.dispose();
    super.dispose();
  }

  Future<void> _handleFocusChange() async {
    if (_effectiveFocusNode.hasFocus) return;
    // Pequeño respiro para que `onSelected` se ejecute primero al hacer clic en una opción.
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;
    widget.onFocusLost?.call(_effectiveController.text);
    if (widget.validator != null) {
      _fieldKey.currentState?.validate();
    }
  }

  List<DropdownMenuEntry<T>> _defaultFilter(
    List<DropdownMenuEntry<T>> allEntries,
    String filter,
  ) {
    final normalizedQuery = normalizeTimezoneSearch(filter);
    if (normalizedQuery.isEmpty) return allEntries;
    final tokens = normalizedQuery
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty);
    return allEntries
        .where((entry) {
          final label = normalizeTimezoneSearch(entry.label);
          return tokens.every(label.contains);
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final effectiveMenuHeight = math.min(
      widget.maxMenuHeight,
      MediaQuery.sizeOf(context).height * 0.4,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return FormField<T>(
          key: _fieldKey,
          initialValue: widget.initialValue,
          validator: widget.validator == null
              ? null
              : (_) => widget.validator!(_effectiveController.text),
          builder: (fieldState) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownMenu<T>(
                width: constraints.maxWidth,
                menuHeight: effectiveMenuHeight,
                enabled: widget.enabled,
                controller: _effectiveController,
                focusNode: _effectiveFocusNode,
                enableFilter: true,
                enableSearch: true,
                requestFocusOnTap: true,
                leadingIcon: widget.leadingIcon,
                label: Text(widget.label),
                hintText: widget.hintText,
                initialSelection: widget.initialValue,
                filterCallback: widget.filterCallback ?? _defaultFilter,
                dropdownMenuEntries: widget.entries,
                textStyle: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                menuStyle: MenuStyle(
                  backgroundColor: WidgetStatePropertyAll(
                    theme.cardTheme.color ?? colors.surface,
                  ),
                  surfaceTintColor: const WidgetStatePropertyAll(
                    Colors.transparent,
                  ),
                  elevation: const WidgetStatePropertyAll(8),
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(vertical: AppInsets.xs),
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.card),
                      side: BorderSide(
                        color: colors.outlineVariant.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                ),
                onSelected: (value) {
                  widget.onSelected(value);
                  fieldState.didChange(value);
                  if (widget.validator != null) {
                    _fieldKey.currentState?.validate();
                  }
                },
              ),
              if (fieldState.hasError)
                Padding(
                  padding: const EdgeInsets.only(
                    top: AppInsets.xs + 2,
                    left: AppInsets.lg,
                  ),
                  child: Text(
                    fieldState.errorText!,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
