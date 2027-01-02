import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/movements_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';
import 'package:stoko/core/error/failures.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/features/expenses/data/repositories/expenses_repository_impl.dart';
import 'package:stoko/features/expenses/domain/entities/expense_category.dart';
import 'package:stoko/features/expenses/domain/repositories/expenses_repository.dart';
import 'package:stoko/features/inventory/data/repositories/catalogs_repository_impl.dart';
import 'package:stoko/features/inventory/data/repositories/variants_repository_impl.dart';
import 'package:stoko/features/inventory/domain/entities/category.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/package.dart';
import 'package:stoko/features/inventory/domain/entities/product_variant.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/inventory/domain/entities/variant_attribute.dart';
import 'package:stoko/features/inventory/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/inventory/domain/repositories/variants_repository.dart';

void main() {
  late AppDatabase db;
  late CatalogsRepositoryImpl catalogsRepo;
  late VariantsRepositoryImpl variantsRepo;
  late ExpensesRepositoryImpl expensesRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    catalogsRepo = CatalogsRepositoryImpl(db.catalogsDao);
    variantsRepo = VariantsRepositoryImpl(db.variantsDao);
    expensesRepo = ExpensesRepositoryImpl(db.expensesDao);
  });

  tearDown(() async {
    await db.close();
  });

  test('bloquea edición de registros del sistema pero permite desactivar y reactivar', () async {
    // 1. Categoría de producto semilla ("General").
    final general =
        (await catalogsRepo.getCategories() as Success<List<Category>>)
            .value
            .single;
    expect(general.isSystem, isTrue);

    final editCat = await catalogsRepo.updateCategory(
      UpdateCategoryParams(
        id: general.id,
        code: general.code,
        name: 'Modificada',
        description: general.description,
        isActive: true,
      ),
    );
    expect(editCat, isA<FailureResult<Category>>());
    expect((editCat as FailureResult).failure, isA<ValidationFailure>());

    final deactivateCat = await catalogsRepo.updateCategory(
      UpdateCategoryParams(
        id: general.id,
        code: general.code,
        name: general.name,
        description: general.description,
        isActive: false,
      ),
    );
    expect((deactivateCat as Success<Category>).value.isActive, isFalse);

    // 2. Presentación semilla ("Caja").
    final caja = (await catalogsRepo.getPackages() as Success<List<Package>>)
        .value
        .single;
    expect(caja.isSystem, isTrue);

    final editPkg = await catalogsRepo.updatePackage(
      UpdatePackageParams(
        id: caja.id,
        name: 'Caja Editada',
        description: caja.description,
        isActive: true,
      ),
    );
    expect(editPkg, isA<FailureResult<Package>>());

    final deactivatePkg = await catalogsRepo.updatePackage(
      UpdatePackageParams(
        id: caja.id,
        name: caja.name,
        description: caja.description,
        isActive: false,
      ),
    );
    expect((deactivatePkg as Success<Package>).value.isActive, isFalse);

    // 3. Categoría de gasto semilla ("Servicios").
    final servicios =
        (await expensesRepo.getExpenseCategories()
                as Success<List<ExpenseCategory>>)
            .value
            .single;
    expect(servicios.isSystem, isTrue);

    final editExpCat = await expensesRepo.updateExpenseCategory(
      UpdateExpenseCategoryParams(
        id: servicios.id,
        code: servicios.code,
        name: 'Servicios Editados',
        description: servicios.description,
        isActive: true,
      ),
    );
    expect(editExpCat, isA<FailureResult<ExpenseCategory>>());

    final deactivateExpCat = await expensesRepo.updateExpenseCategory(
      UpdateExpenseCategoryParams(
        id: servicios.id,
        code: servicios.code,
        name: servicios.name,
        description: servicios.description,
        isActive: false,
      ),
    );
    expect(
      (deactivateExpCat as Success<ExpenseCategory>).value.isActive,
      isFalse,
    );

    // 4. Atributo ("Tipo") y valor ("Estándar") semilla.
    final tipo =
        (await variantsRepo.getVariantAttributes()
                as Success<List<VariantAttribute>>)
            .value
            .single;
    expect(tipo.isSystem, isTrue);
    expect(tipo.values.single.isSystem, isTrue);

    final editAttr = await variantsRepo.updateVariantAttribute(
      UpdateVariantAttributeParams(
        id: tipo.id,
        name: 'Tipo Editado',
        description: tipo.description,
        isActive: true,
      ),
    );
    expect(editAttr, isA<FailureResult<VariantAttribute>>());

    final editVal = await variantsRepo.updateVariantAttributeValue(
      UpdateVariantAttributeValueParams(
        id: tipo.values.single.id,
        name: 'Básico',
        isActive: true,
      ),
    );
    expect(editVal, isA<FailureResult<VariantAttributeValue>>());

    final deactivateVal = await variantsRepo.updateVariantAttributeValue(
      UpdateVariantAttributeValueParams(
        id: tipo.values.single.id,
        name: tipo.values.single.name,
        isActive: false,
      ),
    );
    expect(
      (deactivateVal as Success<VariantAttributeValue>).value.isActive,
      isFalse,
    );
  });

  test('renombrar valor de variante del usuario propaga label a productos pero conserva bitácora histórica', () async {
    final tipo =
        (await variantsRepo.getVariantAttributes()
                as Success<List<VariantAttribute>>)
            .value
            .single;

    // Usuario agrega "Cuerro" por error de dedo al atributo del sistema "Tipo".
    final cuerro = (await variantsRepo.createVariantAttributeValue(
      CreateVariantAttributeValueParams(attributeId: tipo.id, name: 'Cuerro'),
    ) as Success<VariantAttributeValue>).value;
    expect(cuerro.isSystem, isFalse);

    final cat = (await catalogsRepo.getCategories() as Success<List<Category>>)
        .value
        .single;
    final product = await db.catalogsDao.insertProduct(
      CreateProductDaoParams(
        categoryId: cat.id,
        sku: 'CIN-001',
        name: 'Cinturón',
        baseUnit: 'pza',
      ),
    );
    final point = await db.servicePointsDao.insertServicePoint(
      CreateServicePointDaoParams(
        name: 'Local Principal',
        startDate: DateTime.utc(2026, 12, 30),
      ),
    );

    final savedVariants = (await variantsRepo.saveProductVariants(
      SaveProductVariantsParams(
        productId: product.id,
        trackStockByVariant: true,
        variants: [
          SaveProductVariantItem(
            sku: 'CIN-CUE-001',
            label: 'Cuerro',
            attributeValueIds: [cuerro.id],
          ),
        ],
      ),
    ) as Success<List<ProductVariant>>).value;
    final variant = savedVariants.single;

    // Registra compra y venta con el nombre viejo ("Cuerro").
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: point.id,
        productId: product.id,
        variantId: variant.id,
        variantLabel: variant.label,
        stockVariantId: variant.id,
        type: MovementType.purchase,
        zone: StockZone.sales,
        quantityThousandths: 5000,
        createdAt: DateTime.utc(2026, 12, 30, 10),
      ),
    );

    // Verifica conteo de uso antes de confirmar el cambio.
    final usage = (await variantsRepo.getVariantAttributeValueUsage(
      cuerro.id,
    ) as Success<({int variantCount, int productCount})>).value;
    expect(usage.variantCount, 1);
    expect(usage.productCount, 1);

    // Corrige el error de dedo: "Cuerro" -> "Cuero".
    final renamed = await variantsRepo.updateVariantAttributeValue(
      UpdateVariantAttributeValueParams(
        id: cuerro.id,
        name: 'Cuero',
        isActive: true,
      ),
    );
    expect((renamed as Success<VariantAttributeValue>).value.name, 'Cuero');

    // La variante del producto ahora muestra "Cuero" en Productos/Existencias/Ventas.
    final reloadedVariants = await db.variantsDao.getVariantsForProduct(
      product.id,
    );
    expect(reloadedVariants.single.label, 'Cuero');

    // La bitácora histórica conserva "Cuerro" por auditoría.
    final movements = await db.movementsDao.getMovements(
      MovementFilterDaoParams(servicePointId: point.id),
    );
    expect(movements.single.variantLabel, 'Cuerro');
  });
}
