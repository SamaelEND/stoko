import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/presentation/widgets/app_data_table_card.dart';
import 'package:stoko/features/inventory/data/repositories/catalogs_repository_impl.dart';
import 'package:stoko/features/inventory/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/people/presentation/views/people_view.dart';
import 'package:stoko/features/inventory/presentation/widgets/catalog_cards.dart';

import '../../../inventory/presentation/views/catalogs_test_helpers.dart';

void main() {
  testWidgets(
    'PeopleView usa AppDataTableCard en escritorio, PersonCard en móvil y confirma al desactivar',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = CatalogsRepositoryImpl(db.catalogsDao);
      final cubit = buildCatalogsCubit(repository);
      addTearDown(cubit.close);

      await cubit.createPerson(
        const CreatePersonParams(name: 'María López', alias: 'Mari'),
      );

      // Escritorio: tabla con confirmar desactivar.
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(wrapCatalogsApp(cubit, const PeopleView()));
      await tester.pumpAndSettle();
      expect(find.byType(AppDataTableCard), findsOneWidget);
      expect(find.byType(PersonCard), findsNothing);
      expect(find.text('María López'), findsOneWidget);
      expect(find.text('Mari'), findsOneWidget);

      await tester.tap(find.byTooltip('Desactivar persona'));
      await tester.pumpAndSettle();
      expect(find.text('Desactivar persona'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(cubit.state.people.first.isActive, isTrue);

      await tester.tap(find.byTooltip('Desactivar persona'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Desactivar'));
      await tester.pumpAndSettle();
      expect(cubit.state.people.first.isActive, isFalse);

      // Móvil: conserva PersonCard.
      await cubit.togglePersonActive(cubit.state.people.first);
      tester.view.physicalSize = const Size(360, 640);
      await tester.pumpWidget(wrapCatalogsApp(cubit, const PeopleView()));
      await tester.pumpAndSettle();
      expect(find.byType(PersonCard), findsOneWidget);
      expect(find.byType(AppDataTableCard), findsNothing);
    },
  );
}
