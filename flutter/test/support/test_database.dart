import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/db/database.dart';

/// Opens a fresh in-memory database with the production v3 schema and defaults.
Future<MotionfitDatabase> openTestDatabase() async {
  final db = MotionfitDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  await db.customSelect('SELECT 1').get();
  return db;
}
