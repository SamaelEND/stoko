import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stoko/core/error/failures.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/features/service_points/domain/entities/carry_over_mode.dart';
import 'package:stoko/features/service_points/domain/entities/service_point.dart';
import 'package:stoko/features/service_points/domain/repositories/service_points_repository.dart';
import 'package:stoko/features/service_points/domain/usecases/service_point_usecases.dart';

class _MockServicePointsRepository extends Mock
    implements ServicePointsRepository {}

void main() {
  late _MockServicePointsRepository repository;

  setUpAll(() {
    registerFallbackValue(
      CreateServicePointParams(name: 'Fallback', startDate: DateTime(2026)),
    );
  });

  setUp(() {
    repository = _MockServicePointsRepository();
  });

  test('rechaza crear punto con nombre vacío', () async {
    final useCase = CreateServicePointUseCase(repository);

    final result = await useCase(
      CreateServicePointParams(name: '  ', startDate: DateTime(2026)),
    );

    expect(result, isA<FailureResult<ServicePoint>>());
    expect((result as FailureResult).failure, isA<ValidationFailure>());
    verifyNever(() => repository.createServicePoint(any()));
  });

  test('exige originPointId cuando se elige arrastre de sobrante', () async {
    final useCase = CreateServicePointUseCase(repository);

    final result = await useCase(
      CreateServicePointParams(
        name: 'Domingo',
        startDate: DateTime(2026),
        carryOverMode: CarryOverMode.allToWarehouse,
      ),
    );

    expect(result, isA<FailureResult<ServicePoint>>());
    expect((result as FailureResult).failure, isA<ValidationFailure>());
    verifyNever(() => repository.createServicePoint(any()));
  });
}
