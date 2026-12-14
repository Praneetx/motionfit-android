// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fitness_goal_dao.dart';

// ignore_for_file: type=lint
mixin _$FitnessGoalDaoMixin on DatabaseAccessor<MotionfitDatabase> {
  $FitnessGoalsTableTable get fitnessGoalsTable =>
      attachedDatabase.fitnessGoalsTable;
  FitnessGoalDaoManager get managers => FitnessGoalDaoManager(this);
}

class FitnessGoalDaoManager {
  final _$FitnessGoalDaoMixin _db;
  FitnessGoalDaoManager(this._db);
  $$FitnessGoalsTableTableTableManager get fitnessGoalsTable =>
      $$FitnessGoalsTableTableTableManager(
        _db.attachedDatabase,
        _db.fitnessGoalsTable,
      );
}
