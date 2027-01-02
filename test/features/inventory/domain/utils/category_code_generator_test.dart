import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/features/inventory/domain/utils/category_code_generator.dart';

void main() {
  group('CategoryCodeGenerator', () {
    test('normaliza códigos a mayúsculas y recorta espacios', () {
      expect(CategoryCodeGenerator.normalize('  ref-001  '), 'REF-001');
      expect(CategoryCodeGenerator.normalize('agu-custom'), 'AGU-CUSTOM');
    });

    test('anexa sufijo incremental cuando el usuario ingresa solo letras', () {
      expect(CategoryCodeGenerator.ensureTrailingSequence('beb', 3), 'BEB-003');
      expect(
        CategoryCodeGenerator.ensureTrailingSequence('  beb- ', 3),
        'BEB-003',
      );
      expect(
        CategoryCodeGenerator.ensureTrailingSequence('jug-99', 3),
        'JUG-99',
      );
    });

    test('extrae prefijo de 3 o 4 letras limpiando acentos', () {
      expect(CategoryCodeGenerator.extractPrefix('Refrescos'), 'REF');
      expect(
        CategoryCodeGenerator.extractPrefix('Refrescos', length: 4),
        'REFR',
      );
      expect(CategoryCodeGenerator.extractPrefix('Águas Frescas'), 'AGU');
      expect(CategoryCodeGenerator.extractPrefix('Ñoquis'), 'NOQ');
    });

    test('calcula el siguiente número incremental global', () {
      expect(CategoryCodeGenerator.nextGlobalSequence(const []), 1);
      expect(
        CategoryCodeGenerator.nextGlobalSequence(const ['REF-001', 'AGU-002']),
        3,
      );
      expect(
        CategoryCodeGenerator.nextGlobalSequence(const ['PAN-010', 'REF-003']),
        11,
      );
    });

    test('suggestCode muestra solo número si no hay nombre, antepone 3 letras y hace fallback a 4 si colisiona', () {
      final empty = CategoryCodeGenerator.suggestCode(
        categoryName: '',
        sequenceNumber: 1,
        existingCodes: const [],
      );
      expect(empty.code, '001');
      expect(empty.hasCollision, isFalse);

      final threeLetters = CategoryCodeGenerator.suggestCode(
        categoryName: 'Refrescos',
        sequenceNumber: 1,
        existingCodes: const [],
      );
      expect(threeLetters.code, 'REF-001');
      expect(threeLetters.hasCollision, isFalse);

      // Si REF-001 ya existe, automáticamente toma 4 letras: REFR-001.
      final fourLetters = CategoryCodeGenerator.suggestCode(
        categoryName: 'Refrescos',
        sequenceNumber: 1,
        existingCodes: const ['REF-001'],
      );
      expect(fourLetters.code, 'REFR-001');
      expect(fourLetters.hasCollision, isFalse);

      // Si 3 y 4 letras ya existen, avisa colisión para que el usuario ajuste.
      final collision = CategoryCodeGenerator.suggestCode(
        categoryName: 'Refrescos',
        sequenceNumber: 1,
        existingCodes: const ['REF-001', 'REFR-001'],
      );
      expect(collision.hasCollision, isTrue);
    });
  });
}
