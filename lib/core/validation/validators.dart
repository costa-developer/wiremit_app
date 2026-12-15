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

  static const int maxIdentityFileBytes = 5 * 1024 * 1024;
  static const Set<String> identityFileTypes = {'jpg', 'jpeg', 'png', 'pdf'};

  /// Returns an error message, or null when the file can be uploaded.
  static String? identityFile({required String name, required int sizeBytes}) {
    final dot = name.lastIndexOf('.');
    final extension = dot == -1 ? '' : name.substring(dot + 1).toLowerCase();
    if (!identityFileTypes.contains(extension)) {
      return 'Use a JPG, PNG or PDF file.';
    }
    if (sizeBytes <= 0) return 'That file looks empty. Choose another one.';
    if (sizeBytes > maxIdentityFileBytes) {
      return 'That file is larger than 5 MB. Choose a smaller one.';
    }
    return null;
  }
}
