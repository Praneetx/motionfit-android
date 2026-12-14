import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/utils/validation_utils.dart';

/// Ported from `ValidationUtilsTest.java`.
void main() {
  const max = 1000000;

  group('ValidationUtils', () {
    test('parseNonNegative_acceptsZeroAndPositive', () {
      final zero = ValidationUtils.parseNonNegative('0', max);
      expect(zero.isValid, isTrue);
      expect(zero.error, ValidationError.none);
      expect(zero.value, 0);

      final eightThousand = ValidationUtils.parseNonNegative('8000', max);
      expect(eightThousand.isValid, isTrue);
      expect(eightThousand.error, ValidationError.none);
      expect(eightThousand.value, 8000);
    });

    test('parseNonNegative_trimsSurroundingWhitespace', () {
      final parsed = ValidationUtils.parseNonNegative('  42  ', max);
      expect(parsed.isValid, isTrue);
      expect(parsed.value, 42);
    });

    test('parseNonNegative_rejectsEmpty', () {
      expect(
        ValidationUtils.parseNonNegative(null, max).error,
        ValidationError.empty,
      );
      expect(
        ValidationUtils.parseNonNegative('', max).error,
        ValidationError.empty,
      );
      expect(
        ValidationUtils.parseNonNegative('   ', max).error,
        ValidationError.empty,
      );
    });

    test('parseNonNegative_rejectsNegative', () {
      expect(
        ValidationUtils.parseNonNegative('-5', max).error,
        ValidationError.negative,
      );
    });

    test('parseNonNegative_rejectsMalformed', () {
      expect(
        ValidationUtils.parseNonNegative('abc', max).error,
        ValidationError.notANumber,
      );
      expect(
        ValidationUtils.parseNonNegative('1.5', max).error,
        ValidationError.notANumber,
      );
      expect(
        ValidationUtils.parseNonNegative('1e3', max).error,
        ValidationError.notANumber,
      );
      expect(
        ValidationUtils.parseNonNegative('12 34', max).error,
        ValidationError.notANumber,
      );
    });

    test('parseNonNegative_rejectsTooLarge', () {
      expect(
        ValidationUtils.parseNonNegative('1000001', max).error,
        ValidationError.tooLarge,
      );
      expect(
        ValidationUtils.parseNonNegative('999999999999', max).error,
        ValidationError.tooLarge,
      );
    });

    test('parsePositive_rejectsZero', () {
      expect(
        ValidationUtils.parsePositive('0', max).error,
        ValidationError.zeroNotAllowed,
      );
    });

    test('parsePositive_acceptsPositiveValue', () {
      final parsed = ValidationUtils.parsePositive('30', max);
      expect(parsed.isValid, isTrue);
      expect(parsed.error, ValidationError.none);
      expect(parsed.value, 30);
    });

    test('parsePositive_rejectsNegative', () {
      expect(
        ValidationUtils.parsePositive('-1', max).error,
        ValidationError.negative,
      );
    });
  });
}
