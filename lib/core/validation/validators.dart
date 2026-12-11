/// Input validation shared by the screens. Pure functions, easy to test.
abstract final class Validators {
  /// Returns an error message, or null when the one-time code is valid.
  static String? otp(String value, {int length = 6}) {
    final code = value.trim();
    if (code.isEmpty) return 'Enter the $length-digit code.';
    if (!RegExp(r'^\d+$').hasMatch(code)) return 'The code uses numbers only.';
    if (code.length != length) return 'Enter all $length digits.';
    return null;
  }
}
