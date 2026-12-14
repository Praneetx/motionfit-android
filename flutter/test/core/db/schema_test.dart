import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/db/database.dart';

import '../../generated_migrations/schema.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('drift generated schema matches the dumped v3 schema', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final root = await verifier.schemaAt(3);
    final db = MotionfitDatabase(root.newConnection());
    await verifier.migrateAndValidate(db, 3);
    await db.close();
  });

  test('fresh in-memory database matches the v3 schema', () async {
    final db = MotionfitDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();
    await db.validateDatabaseSchema();
  });

  test('fresh database installs Room compatibility row', () async {
    final db = MotionfitDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final rows = await db
        .customSelect('SELECT id, identity_hash FROM room_master_table')
        .get();
    expect(rows, hasLength(1));
    expect(rows.single.read<int>('id'), 42);
    expect(
      rows.single.read<String>('identity_hash'),
      '7a04fc733095f299376a3ae782a034f5',
    );
  });

  test('fresh database seeds default goal and settings', () async {
    final db = MotionfitDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final goal = await db.fitnessGoalDao.get();
    expect(goal?.id, 1);
    expect(goal?.dailyStepGoal, 8000);
    expect(goal?.dailyWorkoutMinutesGoal, 30);
    final settings = await db.appSettingsDao.getAll();
    final map = {for (final row in settings) row.settingKey: row.settingValue};
    expect(map, {
      'reminder_enabled': 'false',
      'reminder_hour': '18',
      'reminder_minute': '0',
      'auto_steps_enabled': 'false',
      'onboarding_completed': 'false',
    });
  });
}
