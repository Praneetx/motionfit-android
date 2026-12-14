import 'package:drift/drift.dart';

import '../../../core/db/database.dart';
import '../../../core/db/tables.dart';

part 'app_settings_dao.g.dart';

@DriftAccessor(tables: [AppSettingsTable])
class AppSettingsDao extends DatabaseAccessor<MotionfitDatabase>
    with _$AppSettingsDaoMixin {
  AppSettingsDao(super.attachedDatabase);

  static AppSettingRow _map(QueryRow row) {
    return AppSettingRow(
      settingKey: row.read<String>('setting_key'),
      settingValue: row.readNullable<String>('setting_value'),
    );
  }

  Future<List<AppSettingRow>> getAll() async {
    final rows = await customSelect(
      'SELECT * FROM app_settings',
      readsFrom: {appSettingsTable},
    ).get();
    return rows.map(_map).toList();
  }

  Stream<List<AppSettingRow>> watchAll() {
    return customSelect(
      'SELECT * FROM app_settings',
      readsFrom: {appSettingsTable},
    ).watch().map((rows) => rows.map(_map).toList());
  }

  Future<int> upsert(String key, String value) {
    return customUpdate(
      'INSERT OR REPLACE INTO app_settings (setting_key, setting_value) '
      'VALUES (?, ?)',
      variables: [Variable<String>(key), Variable<String>(value)],
      updates: {appSettingsTable},
    );
  }

  Future<void> upsertAll(Map<String, String> values) {
    return attachedDatabase.transaction(() async {
      for (final entry in values.entries) {
        await upsert(entry.key, entry.value);
      }
    });
  }
}
