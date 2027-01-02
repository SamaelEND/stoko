/// Rutas centralizadas de Stoko para navegación declarativa con `go_router`.
abstract final class AppNavigationRoutes {
  static const String sales = '/sales';

  static const String inventory = '/inventory';
  static const String inventorySectionParam = 'section';
  static const String inventoryStock = '/inventory?section=stock';
  static const String inventoryCatalog = '/inventory?section=catalog';
  static const String inventoryPresentations =
      '/inventory?section=presentations';
  static const String inventoryVariants = '/inventory?section=variants';
  static const String inventoryCategories = '/inventory?section=categories';

  static const String expenses = '/expenses';
  static const String expensesSectionParam = 'section';
  static const String expensesList = '/expenses?section=list';
  static const String expensesCategories = '/expenses?section=categories';

  static const String people = '/people';

  static const String reports = '/reports';
  static const String reportsSectionParam = 'tab';
  static const String reportsReconciliation = '/reports?tab=reconciliation';
  static const String reportsSales = '/reports?tab=sales';
  static const String reportsLog = '/reports?tab=log';
  static const String reportsConsumption = '/reports?tab=consumption';

  static const String settings = '/settings';
  static const String servicePoints = '/service-points';
  static const String backup = '/backup';
}
