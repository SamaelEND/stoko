import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/features/service_points/domain/entities/service_point.dart';
import 'package:stoko/features/service_points/domain/repositories/service_points_repository.dart';
import 'package:stoko/features/service_points/domain/usecases/service_point_usecases.dart';
import 'package:stoko/features/service_points/presentation/cubit/service_points_cubit.dart';
import 'package:stoko/features/service_points/presentation/cubit/service_points_state.dart';

class _MockServicePointsRepository extends Mock
    implements ServicePointsRepository {}

void main() {
  late _MockServicePointsRepository repository;
  late ServicePointsCubit cubit;

  final point1 = ServicePoint(
    id: '1',
    name: 'Feria Sábado',
    startDate: DateTime(2026, 12, 1),
  );
  final point2 = ServicePoint(
    id: '2',
    name: 'Tianguis Domingo',
    startDate: DateTime(2026, 12, 2),
  );

  setUp(() {
    repository = _MockServicePointsRepository();
    when(() => repository.getActiveServicePointId())
        .thenAnswer((_) async => null);
    when(() => repository.setActiveServicePointId(any()))
        .thenAnswer((_) async {});

    cubit = ServicePointsCubit(
      getServicePoints: GetServicePointsUseCase(repository),
      getCarryOverCandidates: GetCarryOverCandidatesUseCase(repository),
      createServicePoint: CreateServicePointUseCase(repository),
      closeServicePoint: CloseServicePointUseCase(repository),
      getActiveServicePointId: GetActiveServicePointIdUseCase(repository),
      setActiveServicePointId: SetActiveServicePointIdUseCase(repository),
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  blocTest<ServicePointsCubit, ServicePointsState>(
    'loadAll carga puntos y selecciona automáticamente el primero activo',
    setUp: () {
      when(() => repository.getServicePoints())
          .thenAnswer((_) async => Success([point2, point1]));
    },
    build: () => cubit,
    act: (c) => c.loadAll(),
    expect: () => [
      const ServicePointsState(status: ServicePointsStatus.loading),
      ServicePointsState(
        status: ServicePointsStatus.loaded,
        servicePoints: [point2, point1],
        activePointId: '2',
      ),
    ],
  );
}
