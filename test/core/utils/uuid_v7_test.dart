import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/utils/uuid_v7.dart';

void main() {
  test('genera UUIDv7 válidos, únicos y ordenables cronológicamente', () {
    final generated = List<String>.generate(200, (_) => UuidV7.generate());

    expect(generated.toSet(), hasLength(200));
    for (final id in generated) {
      expect(UuidV7.isValid(id), isTrue, reason: 'ID inválido: $id');
      expect(id.length, 36);
    }
    // Orden lexicográfico estricto (monotónico).
    for (var i = 1; i < generated.length; i++) {
      expect(
        generated[i].compareTo(generated[i - 1]) > 0,
        isTrue,
        reason: '${generated[i]} debe ser mayor que ${generated[i - 1]}',
      );
    }
  });
}
