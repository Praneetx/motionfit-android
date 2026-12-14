// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_steps_dao.dart';

// ignore_for_file: type=lint
mixin _$DailyStepsDaoMixin on DatabaseAccessor<MotionfitDatabase> {
  $DailyStepsTableTable get dailyStepsTable => attachedDatabase.dailyStepsTable;
  DailyStepsDaoManager get managers => DailyStepsDaoManager(this);
}

class DailyStepsDaoManager {
  final _$DailyStepsDaoMixin _db;
  DailyStepsDaoManager(this._db);
  $$DailyStepsTableTableTableManager get dailyStepsTable =>
      $$DailyStepsTableTableTableManager(
        _db.attachedDatabase,
        _db.dailyStepsTable,
      );
}
