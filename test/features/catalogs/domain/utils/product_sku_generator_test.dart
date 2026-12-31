import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/features/catalogs/domain/utils/product_sku_generator.dart';

void main() {
  group('ProductSkuGenerator', () {
    test(
      'extrae de 1 a 4 letras según el nombre real (Pan, Té, Coca-Cola)',
      () {
        expect(ProductSkuGenerator.extractPrefix('Coca-Cola 600ml'), 'COCA');
        expect(ProductSkuGenerator.extractPrefix('Pan'), 'PAN');
        expect(ProductSkuGenerator.extractPrefix('Té'), 'TE');
        expect(ProductSkuGenerator.extractPrefix('Sal'), 'SAL');
        expect(ProductSkuGenerator.extractPrefix('A'), 'A');
        expect(ProductSkuGenerator.extractPrefix('12345'), '1234');
        expect(ProductSkuGenerator.extractPrefix('---'), 'PRD');
      },
    );

    test(
      'genera SKUs incrementales globales únicos para nombres similares',
      () {
        final first = ProductSkuGenerator.nextIncrementalSku(
          productName: 'Coca-Cola 355ml',
          existingSkus: const [],
        );
        expect(first, 'COCA-001');

        final second = ProductSkuGenerator.nextIncrementalSku(
          productName: 'Coca-Cola 600ml',
          existingSkus: [first],
        );
        expect(second, 'COCA-002');

        final third = ProductSkuGenerator.nextIncrementalSku(
          productName: 'Pan',
          existingSkus: [first, second],
        );
        expect(third, 'PAN-003');
      },
    );

    test('matchesSearchTokens busca por múltiples palabras en SKU, nombre y categoría', () {
      final fields = ['COCA-002', 'Coca-Cola 600ml', 'Refrescos', 'pza'];
      expect(ProductSkuGenerator.matchesSearchTokens('coc', fields), isTrue);
      expect(
        ProductSkuGenerator.matchesSearchTokens('coc 600', fields),
        isTrue,
      );
      expect(
        ProductSkuGenerator.matchesSearchTokens('coca-002', fields),
        isTrue,
      );
      expect(
        ProductSkuGenerator.matchesSearchTokens('coc 355', fields),
        isFalse,
      );
    });
  });
}
