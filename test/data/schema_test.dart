// The SQL files in spec/schema/ are reused by another implementation, so they
// must match the schema that Drift really creates.

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuquest/data/database/app_database.dart';

void main() {
  test('spec/schema matches the current Drift schema', () async {
    // Arrange
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final file = File('spec/schema/v${database.schemaVersion}.sql');

    // Act
    final rows = await database
        .customSelect(
          "SELECT sql FROM sqlite_master WHERE sql IS NOT NULL "
          "AND name NOT LIKE 'sqlite_%' ORDER BY rowid",
        )
        .get();
    final actual = rows.map((row) => '${row.read<String>('sql')};\n').join('\n');

    // To write the file after a schema change:
    // flutter test test/data/schema_test.dart --dart-define=UPDATE_SCHEMA=true
    if (const bool.fromEnvironment('UPDATE_SCHEMA')) {
      await file.writeAsString(actual);
    }

    // Assert
    final expected = (await file.readAsString()).replaceAll('\r\n', '\n');
    expect(actual, expected);
  });
}
