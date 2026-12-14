import 'package:intl/intl.dart';

/// Small formatting helpers for numbers and durations.
class FormatUtils {
  const FormatUtils._();

  static String intText(int value) =>
      NumberFormat.decimalPattern(Intl.getCurrentLocale()).format(value);

  static String longText(int value) =>
      NumberFormat.decimalPattern(Intl.getCurrentLocale()).format(value);

  /// Formats a 24-hour time such as `18:05`.
  static String timeText(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  /// Formats an elapsed duration as `mm:ss`, or `h:mm:ss` after an hour.
  static String clockText(int durationMs) {
    final totalSeconds = (durationMs < 0 ? 0 : durationMs) ~/ 1000;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// A TalkBack-friendly duration such as `12 minutes 5 seconds`.
  static String durationSpokenText(int durationMs) {
    final totalSeconds = (durationMs < 0 ? 0 : durationMs) ~/ 1000;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final buffer = StringBuffer();
    if (hours > 0) {
      buffer
        ..write(hours)
        ..write(hours == 1 ? ' hour ' : ' hours ');
    }
    if (minutes > 0 || hours > 0) {
      buffer
        ..write(minutes)
        ..write(minutes == 1 ? ' minute ' : ' minutes ');
    }
    buffer
      ..write(seconds)
      ..write(seconds == 1 ? ' second' : ' seconds');
    return buffer.toString();
  }
}
