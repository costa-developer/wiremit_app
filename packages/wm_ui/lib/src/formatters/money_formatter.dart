/// Formats money held as whole minor units (cents) as "USD 1,240.50".
/// Integers avoid the rounding drift that doubles have with money.
abstract final class MoneyFormatter {
  static String format(int minorUnits, {String currency = 'USD'}) {
    return '$currency ${formatNumber(minorUnits)}';
  }

  /// "1,240.50" with no currency code.
  static String formatNumber(int minorUnits) {
    final negative = minorUnits < 0;
    final abs = minorUnits.abs();
    final whole = abs ~/ 100;
    final cents = (abs % 100).toString().padLeft(2, '0');
    final grouped = whole.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ',',
        );
    return '${negative ? '-' : ''}$grouped.$cents';
  }
}
