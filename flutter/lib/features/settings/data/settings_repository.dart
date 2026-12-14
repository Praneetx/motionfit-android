import '../../../core/db/db_constants.dart';
import '../../../core/utils/result.dart';
import '../domain/app_settings.dart';
import 'app_settings_dao.dart';

/// Read/write access to the key/value `app_settings` table. Missing keys fall
/// back to the documented default values.
class SettingsRepository {
  SettingsRepository(this._dao);

  final AppSettingsDao _dao;

  Future<AppSettings> getSettings() async {
    var settings = const AppSettings(
      isReminderEnabled: DatabaseContract.defaultReminderEnabled,
      reminderHour: DatabaseContract.defaultReminderHour,
      reminderMinute: DatabaseContract.defaultReminderMinute,
    );
    try {
      final rows = await _dao.getAll();
      for (final row in rows) {
        settings = _applySetting(settings, row.settingKey, row.settingValue);
      }
    } catch (_) {
      // Return the defaults already applied.
    }
    return settings;
  }

  /// Saves the reminder preference set in a single transaction.
  Future<OperationResult> saveReminder(
    bool enabled,
    int hour,
    int minute,
  ) async {
    if (hour < 0 || hour > 23) {
      return OperationResult.error('Reminder hour must be between 0 and 23.');
    }
    if (minute < 0 || minute > 59) {
      return OperationResult.error('Reminder minute must be between 0 and 59.');
    }
    try {
      await _dao.upsertAll({
        DatabaseContract.settingReminderEnabled: enabled.toString(),
        DatabaseContract.settingReminderHour: hour.toString(),
        DatabaseContract.settingReminderMinute: minute.toString(),
      });
      return OperationResult.ok();
    } catch (_) {
      return OperationResult.error(
        'Could not save reminder settings. Please try again.',
      );
    }
  }

  Future<bool> isAutoStepsEnabled() async =>
      (await getSettings()).isAutoStepsEnabled;

  /// Opts the user into or out of automatic daily step counting.
  Future<OperationResult> setAutoStepsEnabled(bool enabled) =>
      _saveBooleanSetting(DatabaseContract.settingAutoStepsEnabled, enabled);

  Future<bool> isOnboardingCompleted() async =>
      (await getSettings()).isOnboardingCompleted;

  /// Records whether the one-time onboarding has been shown/finished.
  Future<OperationResult> setOnboardingCompleted(bool completed) =>
      _saveBooleanSetting(
        DatabaseContract.settingOnboardingCompleted,
        completed,
      );

  Future<OperationResult> _saveBooleanSetting(String key, bool value) async {
    try {
      await _dao.upsertAll({key: value.toString()});
      return OperationResult.ok();
    } catch (_) {
      return OperationResult.error(
        'Could not save settings. Please try again.',
      );
    }
  }

  static AppSettings _applySetting(
    AppSettings settings,
    String? key,
    String? value,
  ) {
    if (key == null) {
      return settings;
    }
    switch (key) {
      case DatabaseContract.settingReminderEnabled:
        return settings.copyWith(isReminderEnabled: _parseBool(value));
      case DatabaseContract.settingReminderHour:
        final parsed = int.tryParse(value ?? '');
        if (parsed == null) {
          return settings;
        }
        return settings.copyWith(reminderHour: _clamp(parsed, 0, 23));
      case DatabaseContract.settingReminderMinute:
        final parsed = int.tryParse(value ?? '');
        if (parsed == null) {
          return settings;
        }
        return settings.copyWith(reminderMinute: _clamp(parsed, 0, 59));
      case DatabaseContract.settingAutoStepsEnabled:
        return settings.copyWith(isAutoStepsEnabled: _parseBool(value));
      case DatabaseContract.settingOnboardingCompleted:
        return settings.copyWith(isOnboardingCompleted: _parseBool(value));
      default:
        return settings;
    }
  }

  static bool _parseBool(String? value) =>
      (value ?? '').toLowerCase() == 'true';

  static int _clamp(int value, int min, int max) =>
      value < min ? min : (value > max ? max : value);
}
