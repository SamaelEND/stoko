import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/utils/text_normalizer.dart';
import 'package:stoko/features/inventory/data/repositories/catalogs_repository_impl.dart';
import 'package:stoko/features/inventory/domain/entities/category.dart';
import 'package:stoko/features/people/domain/entities/person.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/inventory/domain/usecases/category_usecases.dart';
import 'package:stoko/features/people/domain/usecases/person_usecases.dart';
import 'package:stoko/features/inventory/domain/usecases/product_usecases.dart';
import 'package:stoko/features/service_points/data/repositories/service_points_repository_impl.dart';
import 'package:stoko/features/service_points/domain/entities/service_point.dart';
import 'package:stoko/features/service_points/domain/repositories/service_points_repository.dart';
import 'package:stoko/features/service_points/domain/usecases/service_point_usecases.dart';

void main() {
  group('TextNormalizer.toTitleCase', () {
    test('capitaliza cada palabra, acentos y guiones, respetando medidas', () {
      expect(
        TextNormalizer.toTitleCase('  bebidas   frías  '),
        'Bebidas Frías',
      );
      expect(TextNormalizer.toTitleCase('coca-cola 600ml'), 'Coca-Cola 600ml');
      expect(TextNormalizer.toTitleCase('tortillas 2kg'), 'Tortillas 2kg');
      expect(TextNormalizer.toTitleCase('EL GÜERO'), 'El Güero');
      expect(TextNormalizer.toTitleCase('ñoño pérez'), 'Ñoño Pérez');
      expect(TextNormalizer.toTitleCaseOrNull('   '), isNull);
    });
  });

  test('normaliza a Title Case en Categorías, Productos, Personal y Puntos de Servicio (incluido renombrar)', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final catRepo = CatalogsRepositoryImpl(db.catalogsDao);
    final spRepo = ServicePointsRepositoryImpl(
      servicePointsDao: db.servicePointsDao,
      catalogsDao: db.catalogsDao,
    );

    final catRes = await CreateCategoryUseCase(catRepo)(
      const CreateCategoryParams(name: 'bebidas frías'),
    );
    final category = (catRes as Success<Category>).value;
    expect(category.name, 'Bebidas Frías');

    final prodRes = await CreateProductUseCase(catRepo)(
      CreateProductParams(
        categoryId: category.id,
        name: 'coca-cola 600ml',
        baseUnit: 'pza',
      ),
    );
    final product = (prodRes as Success<Product>).value;
    expect(product.name, 'Coca-Cola 600ml');

    final personRes = await CreatePersonUseCase(catRepo)(
      const CreatePersonParams(name: 'juan pérez', alias: 'el güero'),
    );
    final person = (personRes as Success<Person>).value;
    expect(person.name, 'Juan Pérez');
    expect(person.alias, 'El Güero');

    final spRes = await CreateServicePointUseCase(spRepo)(
      CreateServicePointParams(
        name: 'feria de navidad',
        startDate: DateTime.utc(2026, 12, 30),
      ),
    );
    final point = (spRes as Success<ServicePoint>).value;
    expect(point.name, 'Feria De Navidad');

    final renamedRes = await RenameServicePointUseCase(spRepo)(
      RenameServicePointParams(id: point.id, name: '  local   centro  '),
    );
    final renamed = (renamedRes as Success<ServicePoint>).value;
    expect(renamed.name, 'Local Centro');
  });
}
