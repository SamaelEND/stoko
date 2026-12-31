import 'package:material_ui/material_ui.dart';

import '../../utils/timezone_controller.dart';
import 'smart_dropdown_field.dart';

/// Selector reutilizable y buscable de zonas horarias de México (IANA),
/// construido sobre [SmartDropdownField].
/// Filtra por coincidencias parciales ignorando acentos y mayúsculas
/// (ej. escribir "merida" o "yucatan" muestra "Península (Mérida / Yucatán / Campeche)").
class MexicoTimezoneDropdown extends StatefulWidget {
  const MexicoTimezoneDropdown({
    super.key,
    required this.initialTimezone,
    required this.onSelected,
    this.enabled = true,
    this.labelText = 'Zona horaria operativa *',
  });

  final String initialTimezone;
  final ValueChanged<String> onSelected;
  final bool enabled;
  final String labelText;

  @override
  State<MexicoTimezoneDropdown> createState() => _MexicoTimezoneDropdownState();
}

class _MexicoTimezoneDropdownState extends State<MexicoTimezoneDropdown> {
  late final TextEditingController _controller;
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = kMexicoTimezones.contains(widget.initialTimezone)
        ? widget.initialTimezone
        : kDefaultMexicoTimezone;
    _controller = TextEditingController(text: formatTimezoneLabel(_selected));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = kMexicoTimezones
        .map(
          (tzId) => DropdownMenuEntry<String>(
            value: tzId,
            label: formatTimezoneLabel(tzId),
          ),
        )
        .toList(growable: false);

    return SmartDropdownField<String>(
      label: widget.labelText,
      hintText: 'Escribe ciudad o estado (ej. Mérida, CDMX)',
      controller: _controller,
      initialValue: _selected,
      enabled: widget.enabled,
      entries: entries,
      filterCallback: (allEntries, filter) {
        final trimmed = filter.trim();
        if (trimmed.isEmpty) return allEntries;
        return allEntries
            .where((entry) => matchesMexicoTimezone(entry.value, trimmed))
            .toList(growable: false);
      },
      onSelected: (value) {
        if (value == null) return;
        setState(() => _selected = value);
        widget.onSelected(value);
      },
      validator: (text) {
        final trimmed = text.trim();
        if (trimmed.isEmpty) {
          return 'Selecciona una zona horaria.';
        }
        final matches = kMexicoTimezones.any(
          (tzId) =>
              normalizeTimezoneSearch(formatTimezoneLabel(tzId)) ==
                  normalizeTimezoneSearch(trimmed) ||
              matchesMexicoTimezone(tzId, trimmed),
        );
        return matches ? null : 'Selecciona una zona horaria válida de México.';
      },
      onFocusLost: (text) {
        final trimmed = text.trim();
        if (trimmed.isEmpty) return;
        final match = kMexicoTimezones
            .where((tzId) => matchesMexicoTimezone(tzId, trimmed))
            .firstOrNull;
        if (match != null) {
          _controller.text = formatTimezoneLabel(match);
          if (_selected != match) {
            setState(() => _selected = match);
            widget.onSelected(match);
          }
        }
      },
    );
  }
}
