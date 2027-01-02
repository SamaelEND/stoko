import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/features/inventory/domain/utils/product_sku_generator.dart';

void main() {
  group('ProductSkuGenerator', () {
    test('extrae hasta 3 letras por palabra (máx. 3 palabras) omitiendo medidas numéricas', () {
      expect(ProductSkuGenerator.extractPrefix('Gorra Plana'), 'GOR-PLA');
      expect(
        ProductSkuGenerator.extractPrefix('Gorra Plana Abierta'),
        'GOR-PLA-ABI',
      );
      expect(
        ProductSkuGenerator.extractPrefix('Gorra Plana Abierta Negra M'),
        'GOR-PLA-ABI',
      );
      expect(ProductSkuGenerator.extractPrefix('Coca-Cola 600ml'), 'COC-COL');
      expect(ProductSkuGenerator.extractPrefix('Agua 600ml'), 'AGU');
      expect(ProductSkuGenerator.extractPrefix('Bolsa 25x35'), 'BOL');
      expect(ProductSkuGenerator.extractPrefix('Pan'), 'PAN');
      expect(ProductSkuGenerator.extractPrefix('Té'), 'TE');
      expect(ProductSkuGenerator.extractPrefix('Sal'), 'SAL');
      expect(ProductSkuGenerator.extractPrefix('A'), 'A');
      expect(ProductSkuGenerator.extractPrefix('12345'), '123');
      expect(ProductSkuGenerator.extractPrefix('---'), 'PRD');
    });

    test(
      'genera SKUs incrementales globales únicos para nombres similares',
      () {
        final first = ProductSkuGenerator.nextIncrementalSku(
          productName: 'Coca-Cola 355ml',
          existingSkus: const [],
        );
        expect(first, 'COC-COL-001');

        final second = ProductSkuGenerator.nextIncrementalSku(
          productName: 'Coca-Cola 600ml',
          existingSkus: [first],
        );
        expect(second, 'COC-COL-002');

        final third = ProductSkuGenerator.nextIncrementalSku(
          productName: 'Pan',
          existingSkus: [first, second],
        );
        expect(third, 'PAN-003');
      },
    );

    test(
      'suggestSku responde en vivo al nombre vacío y con varias palabras',
      () {
        final empty = ProductSkuGenerator.suggestSku(
          productName: '',
          sequenceNumber: 4,
          existingSkus: const [],
        );
        expect(empty.sku, '004');
        expect(empty.hasCollision, isFalse);

        final multi = ProductSkuGenerator.suggestSku(
          productName: 'Gorra Plana Cerrada',
          sequenceNumber: 4,
          existingSkus: const ['GOR-PLA-CER-004'],
        );
        expect(multi.sku, 'GOR-PLA-CER-004');
        expect(multi.hasCollision, isTrue);
      },
    );

    test('matchesSearchTokens busca por múltiples palabras en SKU, nombre y categoría', () {
      final fields = ['COC-COL-002', 'Coca-Cola 600ml', 'Refrescos', 'pza'];
      expect(ProductSkuGenerator.matchesSearchTokens('coc', fields), isTrue);
      expect(
        ProductSkuGenerator.matchesSearchTokens('coc 600', fields),
        isTrue,
      );
      expect(
        ProductSkuGenerator.matchesSearchTokens('coc-col-002', fields),
        isTrue,
      );
      expect(
        ProductSkuGenerator.matchesSearchTokens('coc 355', fields),
        isFalse,
      );
    });
  });
}
