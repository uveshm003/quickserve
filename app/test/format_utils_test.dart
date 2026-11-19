import 'package:flutter_test/flutter_test.dart';

import 'package:quick_serve_flutter/core/utils/format_utils.dart';

void main() {
  group('formatRupees', () {
    test('small amounts have no separator', () {
      expect(formatRupees(0), '0');
      expect(formatRupees(999), '999');
    });

    test('thousands use Indian grouping', () {
      expect(formatRupees(1234), '1,234');
      expect(formatRupees(12345), '12,345');
      expect(formatRupees(100000), '1,00,000');
      expect(formatRupees(1234567), '12,34,567');
    });

    test('negative amounts keep the sign', () {
      expect(formatRupees(-12345), '-12,345');
    });
  });

  group('formatCurrency', () {
    test('prefixes with the rupee sign', () {
      expect(formatCurrency(12345), '₹12,345');
    });
  });
}
