import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/features/expenses/domain/utils/expense_category_code_generator.dart';

void main() {
  group('ExpenseCategoryCodeGenerator', () {
    test('normaliza a mayúsculas y sugiere prefijo desde el nombre', () {
      expect(ExpenseCategoryCodeGenerator.normalize(' ins-001 '), 'INS-001');
      final suggestion = ExpenseCategoryCodeGenerator.suggestCode(
        name: 'Transporte',
        sequenceNumber: 2,
        existingCodes: const {'INS-001'},
      );
      expect(suggestion.code, 'TRA-002');
      expect(suggestion.hasCollision, isFalse);
    });

    test('resolveCode genera código automático cuando no se captura', () {
      final code = ExpenseCategoryCodeGenerator.resolveCode(
        name: 'Servicios',
        providedCode: '',
        nextSequence: 3,
        existingCodes: const {'INS-001', 'TRA-002'},
      );
      expect(code, 'SER-003');
    });

    test('resolveCode anexa secuencia a prefijo sin número', () {
      final code = ExpenseCategoryCodeGenerator.resolveCode(
        name: 'Mantenimiento',
        providedCode: 'man',
        nextSequence: 4,
        existingCodes: const {'INS-001'},
      );
      expect(code, 'MAN-004');
    });

    test(
      'resolveCode intenta 4 letras cuando el prefijo automático colisiona',
      () {
        final code = ExpenseCategoryCodeGenerator.resolveCode(
          name: 'Servicios',
          providedCode: 'SER-001',
          nextSequence: 2,
          existingCodes: const {'SER-001'},
        );
        expect(code, 'SERV-001');
      },
    );

    test('resolveCode devuelve null si la colisión no se puede resolver', () {
      final code = ExpenseCategoryCodeGenerator.resolveCode(
        name: 'Servicios',
        providedCode: 'ZZZ-001',
        nextSequence: 2,
        existingCodes: const {'ZZZ-001'},
      );
      expect(code, isNull);
    });

    test('nextGlobalSequence toma el siguiente número global', () {
      expect(
        ExpenseCategoryCodeGenerator.nextGlobalSequence(const {
          'INS-001',
          'TRA-007',
          'SER-002',
        }),
        8,
      );
    });
  });
}
