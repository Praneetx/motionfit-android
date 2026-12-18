import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

const MethodChannel _platformChannel = MethodChannel(
  'io.github.praneetx.motionfit/platform',
);

/// Resolves the exact database file path used by the native Android app.
///
/// Android returns `Context.getDatabasePath("fitness_tracker.db")` so an
/// existing native install is upgraded in place. Other platforms store the
/// file in the application support directory.
Future<String> resolveDatabasePath() async {
  try {
    final path = await _platformChannel.invokeMethod<String>('getDatabasePath');
    if (path != null && path.isNotEmpty) {
      return path;
    }
  } on MissingPluginException {
    // Fall through to the platform-neutral location (tests, desktop previews).
  }
  final directory = await getApplicationSupportDirectory();
  return p.join(directory.path, 'fitness_tracker.db');
}

LazyDatabase openNativeConnection() {
  return LazyDatabase(() async {
    final dbPath = await resolveDatabasePath();
    final file = File(dbPath);
    await file.parent.create(recursive: true);
    try {
      final tempDirectory = await getTemporaryDirectory();
      sqlite3.sqlite3.tempDirectory = tempDirectory.path;
    } catch (_) {
      // Temp directory is an optimisation only; opening still works without it.
    }
    return NativeDatabase.createInBackground(
      file,
      setup: (database) {
        database.execute('PRAGMA busy_timeout = 5000');
        database.execute('PRAGMA journal_mode = WAL');
      },
    );
  });
}
