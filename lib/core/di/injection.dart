import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/backup/data/repositories/backup_repository_impl.dart';
import '../../features/backup/domain/repositories/backup_repository.dart';
import '../../features/backup/domain/usecases/backup_usecases.dart';
import '../../features/backup/presentation/cubit/backup_cubit.dart';
import '../../features/catalogs/data/repositories/catalogs_repository_impl.dart';
import '../../features/catalogs/domain/repositories/catalogs_repository.dart';
import '../../features/catalogs/domain/usecases/category_usecases.dart';
import '../../features/catalogs/domain/usecases/person_usecases.dart';
import '../../features/catalogs/domain/usecases/product_usecases.dart';
import '../../features/catalogs/presentation/cubit/catalogs_cubit.dart';
import '../../features/expenses/data/repositories/expenses_repository_impl.dart';
import '../../features/expenses/domain/repositories/expenses_repository.dart';
import '../../features/expenses/domain/usecases/expense_category_usecases.dart';
import '../../features/expenses/domain/usecases/expense_usecases.dart';
import '../../features/expenses/presentation/cubit/expenses_cubit.dart';
import '../../features/inventory/data/repositories/inventory_repository_impl.dart';
import '../../features/inventory/domain/repositories/inventory_repository.dart';
import '../../features/inventory/domain/usecases/inventory_usecases.dart';
import '../../features/inventory/presentation/cubit/inventory_cubit.dart';
import '../../features/inventory/presentation/cubit/sale_cart_cubit.dart';
import '../../features/reports/data/repositories/reports_repository_impl.dart';
import '../../features/reports/domain/repositories/reports_repository.dart';
import '../../features/reports/domain/usecases/report_usecases.dart';
import '../../features/reports/presentation/cubit/reports_cubit.dart';
import '../../features/service_points/data/repositories/service_points_repository_impl.dart';
import '../../features/service_points/domain/repositories/service_points_repository.dart';
import '../../features/service_points/domain/usecases/service_point_usecases.dart';
import '../../features/service_points/presentation/cubit/service_points_cubit.dart';
import '../database/app_database.dart';
import '../database/daos/catalogs_dao.dart';
import '../database/daos/expenses_dao.dart';
import '../database/daos/movements_dao.dart';
import '../database/daos/reports_dao.dart';
import '../database/daos/service_points_dao.dart';
import '../database/daos/work_sessions_dao.dart';
import '../theme/theme_controller.dart';
import '../utils/timezone_controller.dart';

final GetIt getIt = GetIt.instance;

/// Notificador de época de base de datos: se incrementa al restaurar un respaldo `.db`
/// para recrear los Cubits del shell sobre la nueva instancia de [AppDatabase].
final ValueNotifier<int> databaseEpoch = ValueNotifier<int>(0);

SharedPreferences? _configuredPreferences;

/// Reabre [AppDatabase] y re-registra dependencias tras restaurar un archivo `.db`.
Future<void> reopenDatabaseDependencies({AppDatabase? database}) async {
  await getIt.reset(dispose: false);
  await configureDependencies(
    database: database,
    preferences: _configuredPreferences,
  );
  databaseEpoch.value++;
}

/// Registra la base de datos, DAOs, repositorios, casos de uso y Cubits en `get_it`.
Future<void> configureDependencies({
  AppDatabase? database,
  SharedPreferences? preferences,
}) async {
  ensureTimezonesInitialized();
  if (preferences != null) {
    _configuredPreferences = preferences;
    initThemeMode(preferences);
  }
  final db = database ?? AppDatabase();
  if (!getIt.isRegistered<AppDatabase>()) {
    getIt.registerSingleton<AppDatabase>(
      db,
      dispose: (instance) => instance.close(),
    );
  }
  if (!getIt.isRegistered<CatalogsDao>()) {
    getIt.registerLazySingleton<CatalogsDao>(
      () => getIt<AppDatabase>().catalogsDao,
    );
  }
  if (!getIt.isRegistered<ServicePointsDao>()) {
    getIt.registerLazySingleton<ServicePointsDao>(
      () => getIt<AppDatabase>().servicePointsDao,
    );
  }
  if (!getIt.isRegistered<MovementsDao>()) {
    getIt.registerLazySingleton<MovementsDao>(
      () => getIt<AppDatabase>().movementsDao,
    );
  }
  if (!getIt.isRegistered<ExpensesDao>()) {
    getIt.registerLazySingleton<ExpensesDao>(
      () => getIt<AppDatabase>().expensesDao,
    );
  }
  if (!getIt.isRegistered<ReportsDao>()) {
    getIt.registerLazySingleton<ReportsDao>(
      () => getIt<AppDatabase>().reportsDao,
    );
  }
  if (!getIt.isRegistered<WorkSessionsDao>()) {
    getIt.registerLazySingleton<WorkSessionsDao>(
      () => getIt<AppDatabase>().workSessionsDao,
    );
  }

  // Feature: Catalogs
  if (!getIt.isRegistered<CatalogsRepository>()) {
    getIt.registerLazySingleton<CatalogsRepository>(
      () => CatalogsRepositoryImpl(
        getIt<CatalogsDao>(),
        preferences: _configuredPreferences,
      ),
    );
  }
  if (!getIt.isRegistered<GetCategoriesUseCase>()) {
    getIt.registerLazySingleton<GetCategoriesUseCase>(
      () => GetCategoriesUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetCategoryCodesUseCase>()) {
    getIt.registerLazySingleton<GetCategoryCodesUseCase>(
      () => GetCategoryCodesUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<CreateCategoryUseCase>()) {
    getIt.registerLazySingleton<CreateCategoryUseCase>(
      () => CreateCategoryUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<UpdateCategoryUseCase>()) {
    getIt.registerLazySingleton<UpdateCategoryUseCase>(
      () => UpdateCategoryUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetProductsUseCase>()) {
    getIt.registerLazySingleton<GetProductsUseCase>(
      () => GetProductsUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetProductSkusUseCase>()) {
    getIt.registerLazySingleton<GetProductSkusUseCase>(
      () => GetProductSkusUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetLastSelectedProductCategoryUseCase>()) {
    getIt.registerLazySingleton<GetLastSelectedProductCategoryUseCase>(
      () => GetLastSelectedProductCategoryUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<SetLastSelectedProductCategoryUseCase>()) {
    getIt.registerLazySingleton<SetLastSelectedProductCategoryUseCase>(
      () => SetLastSelectedProductCategoryUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<CreateProductUseCase>()) {
    getIt.registerLazySingleton<CreateProductUseCase>(
      () => CreateProductUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<UpdateProductUseCase>()) {
    getIt.registerLazySingleton<UpdateProductUseCase>(
      () => UpdateProductUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetPeopleUseCase>()) {
    getIt.registerLazySingleton<GetPeopleUseCase>(
      () => GetPeopleUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<CreatePersonUseCase>()) {
    getIt.registerLazySingleton<CreatePersonUseCase>(
      () => CreatePersonUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<UpdatePersonUseCase>()) {
    getIt.registerLazySingleton<UpdatePersonUseCase>(
      () => UpdatePersonUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<CatalogsCubit>()) {
    getIt.registerFactory<CatalogsCubit>(
      () => CatalogsCubit(
        getCategories: getIt<GetCategoriesUseCase>(),
        getCategoryCodes: getIt<GetCategoryCodesUseCase>(),
        createCategory: getIt<CreateCategoryUseCase>(),
        updateCategory: getIt<UpdateCategoryUseCase>(),
        getProducts: getIt<GetProductsUseCase>(),
        getProductSkus: getIt<GetProductSkusUseCase>(),
        getLastSelectedProductCategory:
            getIt<GetLastSelectedProductCategoryUseCase>(),
        setLastSelectedProductCategory:
            getIt<SetLastSelectedProductCategoryUseCase>(),
        createProduct: getIt<CreateProductUseCase>(),
        updateProduct: getIt<UpdateProductUseCase>(),
        getPeople: getIt<GetPeopleUseCase>(),
        createPerson: getIt<CreatePersonUseCase>(),
        updatePerson: getIt<UpdatePersonUseCase>(),
      ),
    );
  }

  // Feature: Service Points
  if (!getIt.isRegistered<ServicePointsRepository>()) {
    getIt.registerLazySingleton<ServicePointsRepository>(
      () => ServicePointsRepositoryImpl(
        servicePointsDao: getIt<ServicePointsDao>(),
        catalogsDao: getIt<CatalogsDao>(),
        workSessionsDao: getIt<WorkSessionsDao>(),
        preferences: preferences,
      ),
    );
  }
  if (!getIt.isRegistered<GetServicePointsUseCase>()) {
    getIt.registerLazySingleton<GetServicePointsUseCase>(
      () => GetServicePointsUseCase(getIt<ServicePointsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetCarryOverCandidatesUseCase>()) {
    getIt.registerLazySingleton<GetCarryOverCandidatesUseCase>(
      () => GetCarryOverCandidatesUseCase(getIt<ServicePointsRepository>()),
    );
  }
  if (!getIt.isRegistered<CreateServicePointUseCase>()) {
    getIt.registerLazySingleton<CreateServicePointUseCase>(
      () => CreateServicePointUseCase(getIt<ServicePointsRepository>()),
    );
  }
  if (!getIt.isRegistered<RenameServicePointUseCase>()) {
    getIt.registerLazySingleton<RenameServicePointUseCase>(
      () => RenameServicePointUseCase(getIt<ServicePointsRepository>()),
    );
  }
  if (!getIt.isRegistered<CloseServicePointUseCase>()) {
    getIt.registerLazySingleton<CloseServicePointUseCase>(
      () => CloseServicePointUseCase(getIt<ServicePointsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetActiveServicePointIdUseCase>()) {
    getIt.registerLazySingleton<GetActiveServicePointIdUseCase>(
      () => GetActiveServicePointIdUseCase(getIt<ServicePointsRepository>()),
    );
  }
  if (!getIt.isRegistered<SetActiveServicePointIdUseCase>()) {
    getIt.registerLazySingleton<SetActiveServicePointIdUseCase>(
      () => SetActiveServicePointIdUseCase(getIt<ServicePointsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetWorkSessionsUseCase>()) {
    getIt.registerLazySingleton<GetWorkSessionsUseCase>(
      () => GetWorkSessionsUseCase(getIt<ServicePointsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetWorkShiftsUseCase>()) {
    getIt.registerLazySingleton<GetWorkShiftsUseCase>(
      () => GetWorkShiftsUseCase(getIt<ServicePointsRepository>()),
    );
  }
  if (!getIt.isRegistered<OpenWorkSessionUseCase>()) {
    getIt.registerLazySingleton<OpenWorkSessionUseCase>(
      () => OpenWorkSessionUseCase(getIt<ServicePointsRepository>()),
    );
  }
  if (!getIt.isRegistered<SwitchWorkShiftUseCase>()) {
    getIt.registerLazySingleton<SwitchWorkShiftUseCase>(
      () => SwitchWorkShiftUseCase(getIt<ServicePointsRepository>()),
    );
  }
  if (!getIt.isRegistered<CloseWorkSessionUseCase>()) {
    getIt.registerLazySingleton<CloseWorkSessionUseCase>(
      () => CloseWorkSessionUseCase(getIt<ServicePointsRepository>()),
    );
  }
  if (!getIt.isRegistered<ServicePointsCubit>()) {
    getIt.registerFactory<ServicePointsCubit>(
      () => ServicePointsCubit(
        getServicePoints: getIt<GetServicePointsUseCase>(),
        getCarryOverCandidates: getIt<GetCarryOverCandidatesUseCase>(),
        createServicePoint: getIt<CreateServicePointUseCase>(),
        renameServicePoint: getIt<RenameServicePointUseCase>(),
        closeServicePoint: getIt<CloseServicePointUseCase>(),
        getActiveServicePointId: getIt<GetActiveServicePointIdUseCase>(),
        setActiveServicePointId: getIt<SetActiveServicePointIdUseCase>(),
      ),
    );
  }

  // Feature: Inventory
  if (!getIt.isRegistered<InventoryRepository>()) {
    getIt.registerLazySingleton<InventoryRepository>(
      () => InventoryRepositoryImpl(
        movementsDao: getIt<MovementsDao>(),
        servicePointsDao: getIt<ServicePointsDao>(),
        catalogsDao: getIt<CatalogsDao>(),
      ),
    );
  }
  if (!getIt.isRegistered<GetPointInventoryUseCase>()) {
    getIt.registerLazySingleton<GetPointInventoryUseCase>(
      () => GetPointInventoryUseCase(getIt<InventoryRepository>()),
    );
  }
  if (!getIt.isRegistered<GetRecentMovementsUseCase>()) {
    getIt.registerLazySingleton<GetRecentMovementsUseCase>(
      () => GetRecentMovementsUseCase(getIt<InventoryRepository>()),
    );
  }
  if (!getIt.isRegistered<RegisterMovementUseCase>()) {
    getIt.registerLazySingleton<RegisterMovementUseCase>(
      () => RegisterMovementUseCase(getIt<InventoryRepository>()),
    );
  }
  if (!getIt.isRegistered<RegisterSaleUseCase>()) {
    getIt.registerLazySingleton<RegisterSaleUseCase>(
      () => RegisterSaleUseCase(getIt<InventoryRepository>()),
    );
  }
  if (!getIt.isRegistered<RegisterPhysicalCountUseCase>()) {
    getIt.registerLazySingleton<RegisterPhysicalCountUseCase>(
      () => RegisterPhysicalCountUseCase(getIt<InventoryRepository>()),
    );
  }
  if (!getIt.isRegistered<InventoryCubit>()) {
    getIt.registerFactory<InventoryCubit>(
      () => InventoryCubit(
        getPointInventory: getIt<GetPointInventoryUseCase>(),
        getRecentMovements: getIt<GetRecentMovementsUseCase>(),
        registerMovement: getIt<RegisterMovementUseCase>(),
        registerSale: getIt<RegisterSaleUseCase>(),
        registerPhysicalCount: getIt<RegisterPhysicalCountUseCase>(),
      ),
    );
  }
  if (!getIt.isRegistered<SaleCartCubit>()) {
    getIt.registerFactory<SaleCartCubit>(SaleCartCubit.new);
  }
  // Feature: Expenses
  if (!getIt.isRegistered<ExpensesRepository>()) {
    getIt.registerLazySingleton<ExpensesRepository>(
      () => ExpensesRepositoryImpl(getIt<ExpensesDao>()),
    );
  }
  if (!getIt.isRegistered<GetExpensesUseCase>()) {
    getIt.registerLazySingleton<GetExpensesUseCase>(
      () => GetExpensesUseCase(getIt<ExpensesRepository>()),
    );
  }
  if (!getIt.isRegistered<GetExpenseSummaryUseCase>()) {
    getIt.registerLazySingleton<GetExpenseSummaryUseCase>(
      () => GetExpenseSummaryUseCase(getIt<ExpensesRepository>()),
    );
  }
  if (!getIt.isRegistered<CreateExpenseUseCase>()) {
    getIt.registerLazySingleton<CreateExpenseUseCase>(
      () => CreateExpenseUseCase(getIt<ExpensesRepository>()),
    );
  }
  if (!getIt.isRegistered<UpdateExpenseUseCase>()) {
    getIt.registerLazySingleton<UpdateExpenseUseCase>(
      () => UpdateExpenseUseCase(getIt<ExpensesRepository>()),
    );
  }
  if (!getIt.isRegistered<DeleteExpenseUseCase>()) {
    getIt.registerLazySingleton<DeleteExpenseUseCase>(
      () => DeleteExpenseUseCase(getIt<ExpensesRepository>()),
    );
  }
  if (!getIt.isRegistered<GetExpenseCategoriesUseCase>()) {
    getIt.registerLazySingleton<GetExpenseCategoriesUseCase>(
      () => GetExpenseCategoriesUseCase(getIt<ExpensesRepository>()),
    );
  }
  if (!getIt.isRegistered<GetExpenseCategoryCodesUseCase>()) {
    getIt.registerLazySingleton<GetExpenseCategoryCodesUseCase>(
      () => GetExpenseCategoryCodesUseCase(getIt<ExpensesRepository>()),
    );
  }
  if (!getIt.isRegistered<CreateExpenseCategoryUseCase>()) {
    getIt.registerLazySingleton<CreateExpenseCategoryUseCase>(
      () => CreateExpenseCategoryUseCase(getIt<ExpensesRepository>()),
    );
  }
  if (!getIt.isRegistered<UpdateExpenseCategoryUseCase>()) {
    getIt.registerLazySingleton<UpdateExpenseCategoryUseCase>(
      () => UpdateExpenseCategoryUseCase(getIt<ExpensesRepository>()),
    );
  }
  if (!getIt.isRegistered<ExpensesCubit>()) {
    getIt.registerFactory<ExpensesCubit>(
      () => ExpensesCubit(
        getExpenses: getIt<GetExpensesUseCase>(),
        getExpenseSummary: getIt<GetExpenseSummaryUseCase>(),
        createExpense: getIt<CreateExpenseUseCase>(),
        updateExpense: getIt<UpdateExpenseUseCase>(),
        deleteExpense: getIt<DeleteExpenseUseCase>(),
        getExpenseCategories: getIt<GetExpenseCategoriesUseCase>(),
        getExpenseCategoryCodes: getIt<GetExpenseCategoryCodesUseCase>(),
        createExpenseCategory: getIt<CreateExpenseCategoryUseCase>(),
        updateExpenseCategory: getIt<UpdateExpenseCategoryUseCase>(),
        getWorkSessions: getIt<GetWorkSessionsUseCase>(),
        getWorkShifts: getIt<GetWorkShiftsUseCase>(),
      ),
    );
  }

  // Feature: Reports
  if (!getIt.isRegistered<ReportsRepository>()) {
    getIt.registerLazySingleton<ReportsRepository>(
      () => ReportsRepositoryImpl(
        reportsDao: getIt<ReportsDao>(),
        movementsDao: getIt<MovementsDao>(),
        servicePointsDao: getIt<ServicePointsDao>(),
        catalogsDao: getIt<CatalogsDao>(),
      ),
    );
  }
  if (!getIt.isRegistered<GetMovementLogUseCase>()) {
    getIt.registerLazySingleton<GetMovementLogUseCase>(
      () => GetMovementLogUseCase(getIt<ReportsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetConsumptionByPersonUseCase>()) {
    getIt.registerLazySingleton<GetConsumptionByPersonUseCase>(
      () => GetConsumptionByPersonUseCase(getIt<ReportsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetReconciliationReportUseCase>()) {
    getIt.registerLazySingleton<GetReconciliationReportUseCase>(
      () => GetReconciliationReportUseCase(getIt<ReportsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetReconciliationSnapshotsUseCase>()) {
    getIt.registerLazySingleton<GetReconciliationSnapshotsUseCase>(
      () => GetReconciliationSnapshotsUseCase(getIt<ReportsRepository>()),
    );
  }
  if (!getIt.isRegistered<SaveReconciliationSnapshotUseCase>()) {
    getIt.registerLazySingleton<SaveReconciliationSnapshotUseCase>(
      () => SaveReconciliationSnapshotUseCase(getIt<ReportsRepository>()),
    );
  }
  if (!getIt.isRegistered<ReportsCubit>()) {
    getIt.registerFactory<ReportsCubit>(
      () => ReportsCubit(
        getReconciliationReport: getIt<GetReconciliationReportUseCase>(),
        getMovementLog: getIt<GetMovementLogUseCase>(),
        getConsumptionByPerson: getIt<GetConsumptionByPersonUseCase>(),
        getReconciliationSnapshots: getIt<GetReconciliationSnapshotsUseCase>(),
        saveReconciliationSnapshot: getIt<SaveReconciliationSnapshotUseCase>(),
        getWorkSessions: getIt<GetWorkSessionsUseCase>(),
        getWorkShifts: getIt<GetWorkShiftsUseCase>(),
        openWorkSession: getIt<OpenWorkSessionUseCase>(),
        switchWorkShift: getIt<SwitchWorkShiftUseCase>(),
        closeWorkSession: getIt<CloseWorkSessionUseCase>(),
      ),
    );
  }

  // Feature: Backup
  if (!getIt.isRegistered<BackupRepository>()) {
    getIt.registerLazySingleton<BackupRepository>(
      () => BackupRepositoryImpl(
        getDatabase: () => getIt<AppDatabase>(),
        onDatabaseReopen: reopenDatabaseDependencies,
        resolveDatabaseFile: database != null
            ? () async => File('stoko_test_memory.db')
            : null,
        preferences: _configuredPreferences,
      ),
    );
  }
  if (!getIt.isRegistered<GetBackupInfoUseCase>()) {
    getIt.registerLazySingleton<GetBackupInfoUseCase>(
      () => GetBackupInfoUseCase(getIt<BackupRepository>()),
    );
  }
  if (!getIt.isRegistered<ExportBackupUseCase>()) {
    getIt.registerLazySingleton<ExportBackupUseCase>(
      () => ExportBackupUseCase(getIt<BackupRepository>()),
    );
  }
  if (!getIt.isRegistered<RestoreBackupUseCase>()) {
    getIt.registerLazySingleton<RestoreBackupUseCase>(
      () => RestoreBackupUseCase(getIt<BackupRepository>()),
    );
  }
  if (!getIt.isRegistered<BackupCubit>()) {
    getIt.registerFactory<BackupCubit>(
      () => BackupCubit(
        getBackupInfo: getIt<GetBackupInfoUseCase>(),
        exportBackup: getIt<ExportBackupUseCase>(),
        restoreBackup: getIt<RestoreBackupUseCase>(),
      ),
    );
  }
}
