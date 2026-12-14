/// Why a piece of text was rejected.
enum ValidationError {
  none,
  empty,
  notANumber,
  negative,
  zeroNotAllowed,
  tooLarge,
}

/// Result of parsing one text field.
class ParsedInt {
  const ParsedInt.internal(this.value, this.error);

  final int value;
  final ValidationError error;

  bool get isValid => error == ValidationError.none;
}

/// Input validation helpers shared by every form in the app.
class ValidationUtils {
  const ValidationUtils._();

  static const int maxSteps = 1000000;
  static const int maxMinutes = 24 * 60;
  static const int maxStepGoal = 1000000;
  static const int maxMinutesGoal = 24 * 60;

  static ParsedInt _invalid(ValidationError error) =>
      ParsedInt.internal(0, error);

  static bool _isAllDigits(String text) {
    if (text.isEmpty) {
      return false;
    }
    for (final codeUnit in text.codeUnits) {
      if (codeUnit < 0x30 || codeUnit > 0x39) {
        return false;
      }
    }
    return true;
  }

  /// Parses a whole number that must be zero or greater.
  static ParsedInt parseNonNegative(String? raw, int max) {
    final text = (raw ?? '').trim();
    if (text.isEmpty) {
      return _invalid(ValidationError.empty);
    }
    if (text[0] == '-') {
      final digits = text.substring(1);
      return _invalid(
        _isAllDigits(digits)
            ? ValidationError.negative
            : ValidationError.notANumber,
      );
    }
    if (!_isAllDigits(text)) {
      return _invalid(ValidationError.notANumber);
    }
    final value = int.tryParse(text);
    if (value == null || value > max) {
      return _invalid(ValidationError.tooLarge);
    }
    return ParsedInt.internal(value, ValidationError.none);
  }

  /// Parses a whole number that must be strictly greater than zero.
  static ParsedInt parsePositive(String? raw, int max) {
    final parsed = parseNonNegative(raw, max);
    if (!parsed.isValid) {
      return parsed;
    }
    if (parsed.value == 0) {
      return _invalid(ValidationError.zeroNotAllowed);
    }
    return parsed;
  }
}
