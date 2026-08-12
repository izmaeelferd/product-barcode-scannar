import 'package:flutter_test/flutter_test.dart';
import 'package:sku_scanner/core/utils/sku_validator.dart';

void main() {
  group('SkuValidator', () {
    test('trims whitespace but preserves case and characters', () {
      expect(SkuValidator.normalize('  AW-1025  '), 'AW-1025');
      expect(SkuValidator.normalize('GAK-32'), 'GAK-32');
    });

    test('rejects empty SKU', () {
      expect(SkuValidator.validate(''), isNotNull);
      expect(SkuValidator.validate('   '), isNotNull);
    });

    test('accepts a valid SKU', () {
      expect(SkuValidator.validate('AW-1025'), isNull);
    });
  });
}
