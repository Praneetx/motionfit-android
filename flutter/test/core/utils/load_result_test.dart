import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/utils/result.dart';

/// Ported from `LoadResultTest.java`: the small success/data/error result.
void main() {
  group('LoadResult', () {
    test('successCarriesDataWithoutAnError', () {
      final result = LoadResult<String>.success('steps');

      expect(result.isSuccess, isTrue);
      expect(result.data, 'steps');
      expect(result.errorMessage, isNull);
    });

    test('errorCarriesAMessageWithoutData', () {
      final result = LoadResult<String>.error('offline');

      expect(result.isSuccess, isFalse);
      expect(result.data, isNull);
      expect(result.errorMessage, 'offline');
    });
  });
}
