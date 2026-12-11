import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

void main() {
  group('MoneyFormatter', () {
    test('formats the sample balance', () {
      expect(MoneyFormatter.format(124050), 'USD 1,240.50');
    });

    test('pads cents to two digits', () {
      expect(MoneyFormatter.format(10005), 'USD 100.05');
      expect(MoneyFormatter.format(5), 'USD 0.05');
    });

    test('formats zero', () {
      expect(MoneyFormatter.format(0), 'USD 0.00');
    });

    test('groups thousands and millions', () {
      expect(MoneyFormatter.format(100000000), 'USD 1,000,000.00');
      expect(MoneyFormatter.format(99999), 'USD 999.99');
      expect(MoneyFormatter.format(100000), 'USD 1,000.00');
    });

    test('handles negative amounts', () {
      expect(MoneyFormatter.format(-124050), 'USD -1,240.50');
    });

    test('supports another currency code', () {
      expect(MoneyFormatter.format(50000, currency: 'ZAR'), 'ZAR 500.00');
    });
  });
}
