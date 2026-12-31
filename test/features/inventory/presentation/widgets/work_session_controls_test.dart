import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/presentation/widgets/app_page_header.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/features/catalogs/domain/entities/person.dart';
import 'package:stoko/features/inventory/presentation/widgets/sale_row_card.dart';
import 'package:stoko/features/inventory/presentation/widgets/work_session_controls.dart';
import 'package:stoko/features/service_points/domain/entities/work_session.dart';
import 'package:stoko/features/service_points/domain/entities/work_shift.dart';

void main() {
  testWidgets(
    'en móvil abre BottomSheet con fecha, hora y descripción opcional',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      String? submittedDescription;
      int? submittedOperatorId;
      DateTime? submittedOpenedAt;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () => showOpenWorkSessionModal(
                    context: context,
                    servicePointName: 'Sucursal Centro',
                    people: const [Person(id: 7, name: 'Ana', canAttend: true)],
                    onSubmit:
                        ({
                          description,
                          operatorPersonId,
                          required openedAt,
                        }) async {
                          submittedDescription = description;
                          submittedOperatorId = operatorPersonId;
                          submittedOpenedAt = openedAt;
                          return null;
                        },
                  ),
                  child: const Text('Iniciar sesión'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();

      expect(find.text('Fecha de inicio'), findsOneWidget);
      expect(find.text('Hora de inicio'), findsOneWidget);
      expect(find.byType(BottomSheet), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Descripción de la jornada (opcional)'),
        'Turno noche',
      );
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.widgetWithText(FilledButton, 'Iniciar sesión'),
        ),
      );
      await tester.pumpAndSettle();

      expect(submittedDescription, 'Turno noche');
      expect(submittedOperatorId, 7);
      expect(submittedOpenedAt, isNotNull);
    },
  );

  testWidgets(
    'sin personal habilitado guía hacia Personal y bloquea iniciar sesión',
    (tester) async {
      var wentToPeople = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () => showOpenWorkSessionModal(
                    context: context,
                    servicePointName: 'Sucursal Centro',
                    people: const [],
                    onGoToPeople: () => wentToPeople = true,
                    onSubmit: ({
                      description,
                      operatorPersonId,
                      required openedAt,
                    }) async => null,
                  ),
                  child: const Text('Iniciar sesión'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();

      expect(
        find.text('Aún no hay personal habilitado para atender turnos.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Ir a Personal'));
      await tester.pumpAndSettle();
      expect(wentToPeople, isTrue);
    },
  );

  test('formatActiveSessionHeaderText reemplaza turno y responsable al cambiar de turno', () {
    final session = WorkSession(
      id: 1,
      servicePointId: 1,
      description: 'Turno mañana',
      openedAt: DateTime.utc(2026, 12, 30, 14),
    );
    final morningShift = WorkShift(
      id: 1,
      sessionId: 1,
      personId: 1,
      label: 'Turno mañana',
      openedAt: DateTime.utc(2026, 12, 30, 14),
    );
    final afternoonShift = WorkShift(
      id: 2,
      sessionId: 1,
      personId: 2,
      label: 'Turno tarde',
      openedAt: DateTime.utc(2026, 12, 30, 20),
    );

    final morningHeader = formatActiveSessionHeaderText(
      session,
      activeShift: morningShift,
      activeOperatorName: 'Manolo',
      isFirstShift: true,
      timezoneId: 'America/Merida',
    );
    expect(morningHeader, contains('Turno mañana'));
    expect(morningHeader, contains('Manolo'));

    final afternoonHeader = formatActiveSessionHeaderText(
      session,
      activeShift: afternoonShift,
      activeOperatorName: 'Melchor',
      isFirstShift: false,
      timezoneId: 'America/Merida',
    );
    expect(afternoonHeader, contains('Turno tarde'));
    expect(afternoonHeader, contains('Melchor'));
    expect(afternoonHeader, isNot(contains('Turno mañana')));
    expect(afternoonHeader, isNot(contains('Manolo')));
  });

  test('formatActiveSessionHeaderText reemplaza turno y responsable al cambiar de turno', () {
    final session = WorkSession(
      id: 1,
      servicePointId: 1,
      description: 'Turno mañana',
      openedAt: DateTime.utc(2026, 12, 30, 14),
    );
    final morningShift = WorkShift(
      id: 1,
      sessionId: 1,
      personId: 1,
      label: 'Turno mañana',
      openedAt: DateTime.utc(2026, 12, 30, 14),
    );
    final afternoonShift = WorkShift(
      id: 2,
      sessionId: 1,
      personId: 2,
      label: 'Turno tarde',
      openedAt: DateTime.utc(2026, 12, 30, 20),
    );

    final morningHeader = formatActiveSessionHeaderText(
      session,
      activeShift: morningShift,
      activeOperatorName: 'Manolo',
      isFirstShift: true,
      timezoneId: 'America/Merida',
    );
    expect(morningHeader, contains('Turno mañana'));
    expect(morningHeader, contains('Manolo'));

    final afternoonHeader = formatActiveSessionHeaderText(
      session,
      activeShift: afternoonShift,
      activeOperatorName: 'Melchor',
      isFirstShift: false,
      timezoneId: 'America/Merida',
    );
    expect(afternoonHeader, contains('Turno tarde'));
    expect(afternoonHeader, contains('Melchor'));
    expect(afternoonHeader, isNot(contains('Turno mañana')));
    expect(afternoonHeader, isNot(contains('Manolo')));
  });

  testWidgets(
    'en escritorio abre Dialog modal y agrupa acciones secundarias en tres puntitos',
    (tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var closedTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  AppPageHeader(
                    sectionLabel: 'Operación',
                    title: 'Ventas',
                    titleBadges: [
                      WorkSessionStatusChip(
                        session: WorkSession(
                          id: 1,
                          servicePointId: 1,
                          description: 'Turno tarde',
                          openedAt: DateTime.utc(2026, 12, 30, 17, 30),
                        ),
                      ),
                    ],
                    actions: buildSalesDesktopHeaderActions(
                      onNewSale: () {},
                      onInternalUse: () {},
                      onHideSales: () {},
                      onCloseSession: () => closedTapped = true,
                    ),
                  ),
                  FilledButton(
                    onPressed: () => showOpenWorkSessionModal(
                      context: context,
                      servicePointName: 'Sucursal Centro',
                      onSubmit: ({
                        description,
                        operatorPersonId,
                        required openedAt,
                      }) async => null,
                    ),
                    child: const Text('Iniciar sesión'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.textContaining('Turno tarde'), findsOneWidget);

      // Abrir modal desde el cuerpo abre Dialog en escritorio
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      // Menú de tres puntitos contiene Uso interno, Ocultar ventas y Cerrar sesión
      await tester.tap(find.byTooltip('Más opciones'));
      await tester.pumpAndSettle();
      expect(find.text('Uso interno'), findsOneWidget);
      expect(find.text('Ocultar ventas'), findsOneWidget);
      expect(find.text('Cerrar sesión'), findsOneWidget);

      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(closedTapped, isTrue);
    },
  );

  const sizes = [
    Size(360, 640), // móvil
    Size(800, 360), // móvil horizontal
    Size(600, 960), // tablet pequeña
    Size(1366, 768), // escritorio
  ];

  for (final size in sizes) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'Cabecera de Ventas con sesión sin desbordes en $size x$scale',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final session = WorkSession(
            id: 1,
            servicePointId: 1,
            description: 'Turno tarde-noche fin de semana',
            openedAt: DateTime.utc(2026, 12, 30, 17, 30),
          );

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: Column(
                  children: [
                    AppPageHeader(
                      sectionLabel: 'Operación',
                      title: 'Ventas',
                      subtitle: size.width < 600
                          ? formatActiveSessionHeaderText(session)
                          : null,
                      titleBadges: [
                        if (size.width >= 600)
                          WorkSessionStatusChip(session: session),
                      ],
                      trailing: size.width < 600
                          ? buildSalesMobileOverflowMenu(
                              onNewSale: () {},
                              onInternalUse: () {},
                              onCloseSession: () {},
                            )
                          : null,
                      actions: size.width < 600
                          ? const []
                          : buildSalesDesktopHeaderActions(
                              onNewSale: () {},
                              onInternalUse: () {},
                              onHideSales: () {},
                              onCloseSession: () {},
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
