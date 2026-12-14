/// A single consolidated step total for one calendar date.
class DailySteps {
  const DailySteps({
    this.activityDate,
    this.steps = 0,
    this.source,
    this.id = 0,
    this.lastRawSensor,
    this.createdAt,
    this.updatedAt,
  });

  final String? activityDate;
  final int steps;
  final String? source;
  final int id;
  final int? lastRawSensor;
  final String? createdAt;
  final String? updatedAt;

  /// Value used when the user typed the number manually.
  static const String sourceManual = 'manual';

  /// Value used when the number came from the device step sensor.
  static const String sourceSensor = 'sensor';

  /// Value used when a manual correction becomes the new sensor checkpoint.
  static const String sourceSensorAdjusted = 'sensor_adjusted';
}
