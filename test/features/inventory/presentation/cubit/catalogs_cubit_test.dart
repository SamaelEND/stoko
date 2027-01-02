import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stoko/core/error/failures.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/features/inventory/domain/entities/category.dart';
import 'package:stoko/features/inventory/domain/entities/package.dart';
import 'package:stoko/features/people/domain/entities/person.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/inventory/domain/usecases/category_usecases.dart';
import 'package:stoko/features/inventory/domain/usecases/package_usecases.dart';
import 'package:stoko/features/people/domain/usecases/person_usecases.dart';
import 'package:stoko/features/inventory/domain/usecases/product_usecases.dart';
import 'package:stoko/features/inventory/presentation/cubit/catalogs_cubit.dart';
import 'package:stoko/features/inventory/presentation/cubit/catalogs_state.dart';

class _MockCatalogsRepository extends Mock implements CatalogsRepository {}

CatalogsCubit _buildCubit(
  CatalogsRepository repository, {
  bool withCategoryTracking = false,
}) {
  return CatalogsCubit(
    getCategories: GetCategoriesUseCase(repository),
    createCategory: CreateCategoryUseCase(repository),
    updateCategory: UpdateCategoryUseCase(repository),
    getPackages: GetPackagesUseCase(repository),
    createPackage: CreatePackageUseCase(repository),
    updatePackage: UpdatePackageUseCase(repository),
    getProducts: GetProductsUseCase(repository),
    getLastSelectedProductCategory: withCategoryTracking
        ? GetLastSelectedProductCategoryUseCase(repository)
        : null,
    setLastSelectedProductCategory: withCategoryTracking
        ? SetLastSelectedProductCategoryUseCase(repository)
        : null,
    createProduct: CreateProductUseCase(repository),
    updateProduct: UpdateProductUseCase(repository),
    updateProductSalePrice: UpdateProductSalePriceUseCase(repository),
    updateProductPackages: UpdateProductPackagesUseCase(repository),
    getPeople: GetPeopleUseCase(repository),
    createPerson: CreatePersonUseCase(repository),
    updatePerson: UpdatePersonUseCase(repository),
  );
}

void main() {
  late _MockCatalogsRepository repository;
  late CatalogsCubit cubit;

  const sampleCategory = Category(id: '1', code: 'REF-001', name: 'Refrescos');
  const samplePackage = Package(id: '5', name: 'Caja');
  const sampleProduct = Product(
    id: '10',
    categoryId: '1',
    name: 'Coca-Cola 600ml',
    baseUnit: 'pza',
  );
  const samplePerson = Person(id: '20', name: 'Pedro');

  setUpAll(() {
    registerFallbackValue(const CreateCategoryParams(name: 'Fallback'));
    registerFallbackValue(
      const UpdateCategoryParams(
        id: '1',
        code: 'FAL-001',
        name: 'Fallback',
        isActive: true,
      ),
    );
    registerFallbackValue(const CreatePackageParams(name: 'Fallback'));
    registerFallbackValue(
      const UpdatePackageParams(id: '1', name: 'Fallback', isActive: true),
    );
    registerFallbackValue(
      const CreateProductParams(
        categoryId: '1',
        name: 'Fallback',
        baseUnit: 'pza',
      ),
    );
    registerFallbackValue(
      const UpdateProductParams(
        id: '1',
        categoryId: '1',
        name: 'Fallback',
        baseUnit: 'pza',
        allowDecimals: false,
        isActive: true,
      ),
    );
    registerFallbackValue(const UpdateProductSalePriceParams(id: '1'));
    registerFallbackValue(
      const UpdateProductPackagesParams(
        productId: '1',
        allowDecimals: false,
        packages: [],
      ),
    );
    registerFallbackValue(const CreatePersonParams(name: 'Fallback'));
    registerFallbackValue(
      const UpdatePersonParams(id: '1', name: 'Fallback', isActive: true),
    );
  });

  setUp(() {
    repository = _MockCatalogsRepository();
    cubit = _buildCubit(repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  blocTest<CatalogsCubit, CatalogsState>(
    'loadAll emite loading y luego loaded con las 4 colecciones',
    setUp: () {
      when(() => repository.getCategories())
          .thenAnswer((_) async => const Success([sampleCategory]));
      when(() => repository.getPackages())
          .thenAnswer((_) async => const Success([samplePackage]));
      when(() => repository.getProducts())
          .thenAnswer((_) async => const Success([sampleProduct]));
      when(() => repository.getPeople())
          .thenAnswer((_) async => const Success([samplePerson]));
    },
    build: () => cubit,
    act: (c) => c.loadAll(),
    expect: () => const [
      CatalogsState(status: CatalogsStatus.loading),
      CatalogsState(
        status: CatalogsStatus.loaded,
        categories: [sampleCategory],
        packages: [samplePackage],
        products: [sampleProduct],
        people: [samplePerson],
      ),
    ],
  );

  blocTest<CatalogsCubit, CatalogsState>(
    'loadAll emite failure cuando falla la lectura inicial',
    setUp: () {
      when(() => repository.getCategories()).thenAnswer(
        (_) async => const FailureResult(DatabaseFailure('Error SQLite')),
      );
      when(() => repository.getPackages())
          .thenAnswer((_) async => const Success([]));
      when(() => repository.getProducts())
          .thenAnswer((_) async => const Success([]));
      when(() => repository.getPeople())
          .thenAnswer((_) async => const Success([]));
    },
    build: () => cubit,
    act: (c) => c.loadAll(),
    expect: () => const [
      CatalogsState(status: CatalogsStatus.loading),
      CatalogsState(
        status: CatalogsStatus.failure,
        errorMessage: 'Error SQLite',
      ),
    ],
  );

  blocTest<CatalogsCubit, CatalogsState>(
    'loadAll carga la última categoría seleccionada para productos',
    setUp: () {
      when(() => repository.getCategories())
          .thenAnswer((_) async => const Success([sampleCategory]));
      when(() => repository.getPackages())
          .thenAnswer((_) async => const Success([]));
      when(() => repository.getProducts())
          .thenAnswer((_) async => const Success([]));
      when(() => repository.getPeople())
          .thenAnswer((_) async => const Success([]));
      when(() => repository.getLastSelectedProductCategoryId())
          .thenAnswer((_) async => '1');
    },
    build: () => _buildCubit(repository, withCategoryTracking: true),
    act: (c) => c.loadAll(),
    expect: () => const [
      CatalogsState(status: CatalogsStatus.loading),
      CatalogsState(
        status: CatalogsStatus.loaded,
        categories: [sampleCategory],
        lastSelectedProductCategoryId: '1',
      ),
    ],
  );

  test(
    'createCategory retorna error sin perder los datos cargados si falla',
    () async {
      when(() => repository.getCategories())
          .thenAnswer((_) async => const Success([sampleCategory]));
      when(() => repository.getPackages())
          .thenAnswer((_) async => const Success([]));
      when(() => repository.getProducts())
          .thenAnswer((_) async => const Success([sampleProduct]));
      when(() => repository.getPeople())
          .thenAnswer((_) async => const Success([samplePerson]));
      when(() => repository.createCategory(any())).thenAnswer(
        (_) async => const FailureResult(
          ValidationFailure('Ya existe una categoría con ese nombre.'),
        ),
      );

      await cubit.loadAll();
      final error = await cubit.createCategory(
        const CreateCategoryParams(name: 'Refrescos'),
      );

      expect(error, 'Ya existe una categoría con ese nombre.');
      expect(cubit.state.isSubmitting, isFalse);
      expect(cubit.state.categories, [sampleCategory]);
    },
  );

  test('togglePackageActive invierte el estado activo', () async {
    var packages = const [samplePackage];
    when(() => repository.getCategories())
        .thenAnswer((_) async => const Success([]));
    when(() => repository.getPackages())
        .thenAnswer((_) async => Success(packages));
    when(() => repository.getProducts())
        .thenAnswer((_) async => const Success([]));
    when(() => repository.getPeople())
        .thenAnswer((_) async => const Success([]));
    when(() => repository.updatePackage(any())).thenAnswer((_) async {
      packages = const [Package(id: '5', name: 'Caja', isActive: false)];
      return Success(packages.single);
    });

    await cubit.loadAll();
    final error = await cubit.togglePackageActive(samplePackage);

    expect(error, isNull);
    expect(cubit.state.packages.single.isActive, isFalse);
  });

  test(
    'rememberProductCategory persiste la última categoría elegida',
    () async {
      final trackingCubit = _buildCubit(repository, withCategoryTracking: true);
      addTearDown(trackingCubit.close);
      when(() => repository.getCategories())
          .thenAnswer((_) async => const Success([sampleCategory]));
      when(() => repository.getPackages())
          .thenAnswer((_) async => const Success([]));
      when(() => repository.getProducts())
          .thenAnswer((_) async => const Success([]));
      when(() => repository.getPeople())
          .thenAnswer((_) async => const Success([]));
      when(() => repository.getLastSelectedProductCategoryId())
          .thenAnswer((_) async => null);
      when(() => repository.setLastSelectedProductCategoryId(any()))
          .thenAnswer((_) async {});

      await trackingCubit.loadAll();
      await trackingCubit.rememberProductCategory('1');

      expect(trackingCubit.state.lastSelectedProductCategoryId, '1');
      verify(() => repository.setLastSelectedProductCategoryId('1')).called(1);
    },
  );

  test('loadAll emite failure si ocurre una excepción inesperada y evita carga infinita', () async {
    final trackingCubit = _buildCubit(repository, withCategoryTracking: true);
    addTearDown(trackingCubit.close);
    when(() => repository.getCategories())
        .thenAnswer((_) async => const Success([sampleCategory]));
    when(() => repository.getPackages())
        .thenAnswer((_) async => const Success([]));
    when(() => repository.getProducts())
        .thenAnswer((_) async => const Success([]));
    when(() => repository.getPeople())
        .thenAnswer((_) async => const Success([]));
    when(() => repository.getLastSelectedProductCategoryId())
        .thenThrow(StateError('preferencia corrupta'));

    await trackingCubit.loadAll();

    expect(trackingCubit.state.status, CatalogsStatus.failure);
    expect(trackingCubit.state.errorMessage, isNotNull);
  });

  test(
    'loadAll emite failure si ocurre una excepción inesperada y evita carga infinita',
    () async {
      final trackingCubit = _buildCubit(repository, withCategoryTracking: true);
      addTearDown(trackingCubit.close);
      when(() => repository.getCategories())
          .thenAnswer((_) async => const Success([sampleCategory]));
      when(() => repository.getPackages())
          .thenAnswer((_) async => const Success([]));
      when(() => repository.getProducts())
          .thenAnswer((_) async => const Success([]));
      when(() => repository.getPeople())
          .thenAnswer((_) async => const Success([]));
      when(() => repository.getLastSelectedProductCategoryId())
          .thenThrow(StateError('preferencia corrupta'));

      await trackingCubit.loadAll();

      expect(trackingCubit.state.status, CatalogsStatus.failure);
      expect(trackingCubit.state.errorMessage, isNotNull);
    },
  );
}
