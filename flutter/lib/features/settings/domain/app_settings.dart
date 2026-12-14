/// Local reminder and automatic-tracking preferences from `app_settings`.
class AppSettings {
  const AppSettings({
    this.isReminderEnabled = false,
    this.reminderHour = 0,
    this.reminderMinute = 0,
    this.isAutoStepsEnabled = false,
    this.isOnboardingCompleted = false,
  });

  final bool isReminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final bool isAutoStepsEnabled;
  final bool isOnboardingCompleted;

  AppSettings copyWith({
    bool? isReminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool? isAutoStepsEnabled,
    bool? isOnboardingCompleted,
  }) {
    return AppSettings(
      isReminderEnabled: isReminderEnabled ?? this.isReminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      isAutoStepsEnabled: isAutoStepsEnabled ?? this.isAutoStepsEnabled,
      isOnboardingCompleted:
          isOnboardingCompleted ?? this.isOnboardingCompleted,
    );
  }
}
