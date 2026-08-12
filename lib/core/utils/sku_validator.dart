class SkuValidator {
  SkuValidator._();

  /// Trims whitespace only. Never rewrites case or characters chosen by the user.
  static String normalize(String raw) => raw.trim();

  static String? validate(String raw) {
    final value = normalize(raw);
    if (value.isEmpty) {
      return 'Please enter your SKU code.';
    }
    return null;
  }
}
