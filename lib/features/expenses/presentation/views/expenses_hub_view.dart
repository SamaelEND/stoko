import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_navigation_routes.dart';
import '../../../../core/utils/responsive.dart';
import 'expense_categories_view.dart';
import 'expenses_dashboard_view.dart';

/// Sub-secciones del módulo Gastos sincronizadas entre el submenú del sidebar
/// en escritorio y la barra inferior (`NavigationBar`) en móvil.
enum ExpenseSection {
  list,
  categories;

  String get route => switch (this) {
    ExpenseSection.list => AppNavigationRoutes.expensesList,
    ExpenseSection.categories => AppNavigationRoutes.expensesCategories,
  };

  static ExpenseSection fromQuery(String? value) => switch (value) {
    'categories' => ExpenseSection.categories,
    _ => ExpenseSection.list,
  };
}

/// Contenedor del módulo Gastos (historial y categorías de gasto):
/// - En escritorio/tablet: muestra solo la sección activa (navegada desde el sidebar).
/// - En móvil/compacto: agrega `NavigationBar` inferior con las 2 sub-secciones.
class ExpensesHubView extends StatefulWidget {
  const ExpensesHubView({
    super.key,
    this.initialSection = ExpenseSection.list,
    required this.onGoToServicePoints,
  });

  final ExpenseSection initialSection;
  final VoidCallback onGoToServicePoints;

  @override
  State<ExpensesHubView> createState() => _ExpensesHubViewState();
}

class _ExpensesHubViewState extends State<ExpensesHubView> {
  static const List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: Icon(Icons.payments_outlined),
      selectedIcon: Icon(Icons.payments_rounded),
      label: 'Gastos',
    ),
    NavigationDestination(
      icon: Icon(Icons.category_outlined),
      selectedIcon: Icon(Icons.category_rounded),
      label: 'Categorías',
    ),
  ];

  late ExpenseSection _currentSection = widget.initialSection;

  @override
  void didUpdateWidget(covariant ExpensesHubView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSection != widget.initialSection &&
        _currentSection != widget.initialSection) {
      _currentSection = widget.initialSection;
    }
  }

  void _selectSection(ExpenseSection section) {
    if (_currentSection == section) return;
    setState(() => _currentSection = section);
    GoRouter.maybeOf(context)?.go(section.route);
  }

  @override
  Widget build(BuildContext context) {
    final stack = IndexedStack(
      index: _currentSection.index,
      children: [
        ExpensesDashboardView(
          onGoToServicePoints: widget.onGoToServicePoints,
          onGoToCategories: () => _selectSection(ExpenseSection.categories),
        ),
        ExpenseCategoriesView(onGoToServicePoints: widget.onGoToServicePoints),
      ],
    );

    if (context.isCompact) {
      return Scaffold(
        body: SafeArea(bottom: false, child: stack),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentSection.index,
          onDestinationSelected: (index) =>
              _selectSection(ExpenseSection.values[index]),
          destinations: _destinations,
        ),
      );
    }

    return stack;
  }
}
