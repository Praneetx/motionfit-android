import 'package:intl/intl.dart';

/// Central date/time helpers.
///
/// Calendar dates are stored as ISO-8601 text (`YYYY-MM-DD`); timestamps as
/// `YYYY-MM-DDTHH:mm:ss`. The app uses the device's local time zone.
class DateUtils {
  const DateUtils._();

  static final RegExp _isoDatePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
  static final RegExp _timestampPattern = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2}):(\d{2})$',
  );

  static final DateFormat _displayDate = DateFormat(
    'EEE, dd MMM yyyy',
    'en_US',
  );
  static final DateFormat _monthLabel = DateFormat('MMMM yyyy', 'en_US');
  static final DateFormat _shortDay = DateFormat('dd MMM', 'en_US');
  static final DateFormat _weekdayShort = DateFormat('EEE', 'en_US');
  static final DateFormat _weekdayLong = DateFormat('EEEE', 'en_US');

  static String todayIso() => formatIso(DateTime.now());

  static String nowTimestamp() {
    final now = DateTime.now();
    return '${formatIso(now)}T${_two(now.hour)}:${_two(now.minute)}:${_two(now.second)}';
  }

  static String _two(int value) => value.toString().padLeft(2, '0');

  static String formatIso(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${_two(date.month)}-${_two(date.day)}';

  /// True when [raw] is a real calendar date in `YYYY-MM-DD` form.
  static bool isValidIsoDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return false;
    }
    return _parseStrictIso(raw.trim()) != null;
  }

  static DateTime parseIsoDate(String raw) {
    final parsed = _parseStrictIso(raw.trim());
    if (parsed == null) {
      throw FormatException('Invalid ISO date', raw);
    }
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  static DateTime? _parseStrictIso(String text) {
    final match = _isoDatePattern.firstMatch(text);
    if (match == null) {
      return null;
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    if (month < 1 || month > 12 || day < 1 || day > 31) {
      return null;
    }
    final candidate = DateTime.utc(year, month, day);
    if (candidate.year != year ||
        candidate.month != month ||
        candidate.day != day) {
      return null;
    }
    return candidate;
  }

  /// True when [value] is a `YYYY-MM-DDTHH:mm:ss` timestamp with a valid date.
  static bool isValidTimestamp(String? value) {
    if (value == null) {
      return false;
    }
    final match = _timestampPattern.firstMatch(value);
    if (match == null) {
      return false;
    }
    if (!isValidIsoDate(value.substring(0, 10))) {
      return false;
    }
    final hour = int.parse(match.group(4)!);
    final minute = int.parse(match.group(5)!);
    final second = int.parse(match.group(6)!);
    return hour >= 0 &&
        hour <= 23 &&
        minute >= 0 &&
        minute <= 59 &&
        second >= 0 &&
        second <= 59;
  }

  /// Converts `2026-07-11` to something like `Sat, 11 Jul 2026`.
  static String formatForDisplay(String? isoDate) {
    try {
      return _displayDate.format(parseIsoDate(isoDate!));
    } catch (_) {
      return isoDate ?? '';
    }
  }

  /// Short label such as `11 Jul` used by chart axes.
  static String shortDay(String? isoDate) {
    try {
      return _shortDay.format(parseIsoDate(isoDate!));
    } catch (_) {
      return isoDate ?? '';
    }
  }

  /// Weekday label such as `Sat`.
  static String weekdayShort(String? isoDate) {
    try {
      return _weekdayShort.format(parseIsoDate(isoDate!));
    } catch (_) {
      return '';
    }
  }

  /// Weekday label such as `Saturday`.
  static String weekdayLong(String? isoDate) {
    try {
      return _weekdayLong.format(parseIsoDate(isoDate!));
    } catch (_) {
      return '';
    }
  }

  /// Monday of the week that contains [date].
  static DateTime startOfWeek(DateTime date) =>
      date.subtract(Duration(days: date.weekday - DateTime.monday));

  /// Sunday of the week that contains [date].
  static DateTime endOfWeek(DateTime date) =>
      date.add(Duration(days: DateTime.sunday - date.weekday));

  static DateTime startOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  static DateTime endOfMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0);

  /// Every ISO date from [start] to [end] inclusive (both must be valid).
  static List<String> isoDatesBetween(DateTime start, DateTime end) {
    final dates = <String>[];
    var cursor = DateTime(start.year, start.month, start.day);
    final last = DateTime(end.year, end.month, end.day);
    while (!cursor.isAfter(last)) {
      dates.add(formatIso(cursor));
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }
    return dates;
  }

  /// Label such as `05 Jul - 11 Jul, 2026`.
  static String formatRange(DateTime start, DateTime end) =>
      '${_shortDay.format(start)} - ${_shortDay.format(end)}, ${end.year}';

  /// Label such as `July 2026`.
  static String formatMonth(DateTime date) => _monthLabel.format(date);
}
