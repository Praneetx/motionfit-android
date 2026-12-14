// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'running_session_dao.dart';

// ignore_for_file: type=lint
mixin _$RunningSessionDaoMixin on DatabaseAccessor<MotionfitDatabase> {
  $RunningSessionsTableTable get runningSessionsTable =>
      attachedDatabase.runningSessionsTable;
  RunningSessionDaoManager get managers => RunningSessionDaoManager(this);
}

class RunningSessionDaoManager {
  final _$RunningSessionDaoMixin _db;
  RunningSessionDaoManager(this._db);
  $$RunningSessionsTableTableTableManager get runningSessionsTable =>
      $$RunningSessionsTableTableTableManager(
        _db.attachedDatabase,
        _db.runningSessionsTable,
      );
}
