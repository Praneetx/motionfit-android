import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/utils/date_utils.dart';

/// Ported from `DateUtilsTest.java`: pure date helpers.
void main() {
  group('DateUtils', () {
    test('todayIso_hasExpectedFormatAndIsValid', () {
      final today = DateUtils.todayIso();
      expect(
        today,
        matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')),
        reason: 'today must be YYYY-MM-DD but was $today',
      );
      expect(DateUtils.isValidIsoDate(today), isTrue);
    });

    test('isValidIsoDate_acceptsRealDates', () {
      expect(DateUtils.isValidIsoDate('2026-07-11'), isTrue);
      expect(DateUtils.isValidIsoDate('2024-02-29'), isTrue); // leap day
    });

    test('isValidIsoDate_rejectsBadInput', () {
      expect(DateUtils.isValidIsoDate(null), isFalse);
      expect(DateUtils.isValidIsoDate(''), isFalse);
      expect(DateUtils.isValidIsoDate('   '), isFalse);
      expect(
        DateUtils.isValidIsoDate('2026-13-01'),
        isFalse,
      ); // month 13 does not exist
      expect(
        DateUtils.isValidIsoDate('2026-02-30'),
        isFalse,
      ); // February has no 30th
      expect(
        DateUtils.isValidIsoDate('2025-02-29'),
        isFalse,
      ); // 2025 is not a leap year
      expect(DateUtils.isValidIsoDate('11-07-2026'), isFalse); // wrong order
      expect(
        DateUtils.isValidIsoDate('2026/07/11'),
        isFalse,
      ); // wrong separator
    });

    test('weekBoundaries_areMondayToSunday', () {
      final samples = [
        DateTime(2026, 7, 11),
        DateTime(2026, 1, 1),
        DateTime(2025, 12, 31),
      ];
      for (final sample in samples) {
        final start = DateUtils.startOfWeek(sample);
        final end = DateUtils.endOfWeek(sample);

        expect(start.weekday, DateTime.monday);
        expect(end.weekday, DateTime.sunday);
        expect(start.add(const Duration(days: 6)), end);
        expect(
          sample.isBefore(start),
          isFalse,
          reason: 'start must not be after the sample',
        );
        expect(
          sample.isAfter(end),
          isFalse,
          reason: 'end must not be before the sample',
        );
      }
    });

    test('monthBoundaries_handleLeapYears', () {
      expect(
        DateUtils.endOfMonth(DateTime(2026, 2, 10)),
        DateTime(2026, 2, 28),
      );
      expect(
        DateUtils.endOfMonth(DateTime(2024, 2, 10)),
        DateTime(2024, 2, 29),
      );
      expect(DateUtils.endOfMonth(DateTime(2026, 7, 4)), DateTime(2026, 7, 31));
      expect(
        DateUtils.startOfMonth(DateTime(2026, 7, 19)),
        DateTime(2026, 7, 1),
      );
    });

    test('isoDatesBetween_includesBothEnds', () {
      final dates = DateUtils.isoDatesBetween(
        DateTime(2026, 7, 1),
        DateTime(2026, 7, 5),
      );
      expect(dates, hasLength(5));
      expect(dates[0], '2026-07-01');
      expect(dates[4], '2026-07-05');
    });

    test('isoDatesBetween_crossesMonthBoundary', () {
      final dates = DateUtils.isoDatesBetween(
        DateTime(2026, 1, 30),
        DateTime(2026, 2, 2),
      );
      expect(dates, hasLength(4));
      expect(dates[0], '2026-01-30');
      expect(dates[2], '2026-02-01');
      expect(dates[3], '2026-02-02');
    });

    test('formatForDisplay_isHumanReadable', () {
      final text = DateUtils.formatForDisplay('2026-07-11');
      expect(text, contains('11'));
      expect(text, contains('Jul'));
      expect(text, contains('2026'));
    });
  });
}
