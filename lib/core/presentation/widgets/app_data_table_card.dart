import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';

/// Tabla de datos estándar de Stoko envuelta en `Card` con scroll horizontal
/// seguro, ancho mínimo completo y encabezados escalables hasta 200 % sin overflow.
///
/// Reutilizable en vistas de escritorio/tablet de Reportes, Cortes, Personal e Inventario.
class AppDataTableCard extends StatelessWidget {
  const AppDataTableCard({
    super.key,
    required this.columns,
    required this.rows,
    this.columnSpacing = AppInsets.lg,
    this.horizontalMargin = AppInsets.md,
    this.dataRowMinHeight = 48,
    this.showCheckboxColumn = false,
  });

  final List<DataColumn> columns;
  final List<DataRow> rows;
  final double columnSpacing;
  final double horizontalMargin;
  final double dataRowMinHeight;
  final bool showCheckboxColumn;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              columnSpacing: columnSpacing,
              horizontalMargin: horizontalMargin,
              headingRowHeight: MediaQuery.textScalerOf(context).scale(20) + 24,
              dataRowMinHeight: dataRowMinHeight,
              dataRowMaxHeight: double.infinity,
              dividerThickness: 1,
              showCheckboxColumn: showCheckboxColumn,
              columns: columns,
              rows: rows,
            ),
          ),
        ),
      ),
    );
  }
}
