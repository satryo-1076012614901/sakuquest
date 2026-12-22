// A database created by an older app version must keep its data and end up
// with the same schema as a new installation.

import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuquest/data/database/app_database.dart';
import 'package:sakuquest/data/repositories/local_repositories.dart';
import 'package:sakuquest/domain/models/resilience_level.dart';
import 'package:sakuquest/domain/models/transaction.dart';

/// Column names, types and constraints per table.
Future<Map<String, List<Map<String, Object?>>>> describe(AppDatabase database) async {
  final result = <String, List<Map<String, Object?>>>{};
  for (final table in database.allTables) {
    final name = table.actualTableName;
    final columns =
        await database.customSelect('PRAGMA table_info("$name")').get();
    result[name] = [for (final column in columns) column.data];
  }
  return result;
}

void main() {
  // Two separate in-memory databases are compared here.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('version 1 is upgraded without losing data', () async {
    // Arrange: a version 1 database with one envelope and one transaction.
    final v1 = File('spec/schema/v1.sql').readAsStringSync();
    final upgraded = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(v1)
          ..execute(
            "INSERT INTO envelopes (id, name, kind) VALUES (1, 'Dana Insiden', 'incident_fund')",
          )
          ..execute(
            'INSERT INTO transactions (type, amount, to_envelope_id, occurred_at, input_source) '
            "VALUES ('allocation', 50000, 1, 0, 'manual')",
          )
          ..execute('PRAGMA user_version = 1'),
      ),
    );
    final fresh = AppDatabase(NativeDatabase.memory());
    addTearDown(upgraded.close);
    addTearDown(fresh.close);

    // Act
    final transaction =
        (await LocalTransactionRepository(upgraded).getAll()).single;
    final statuses = LocalLevelStatusRepository(upgraded);
    await statuses.save(
      LevelStatus(
        level: ResilienceLevel.incidentFund,
        achievedAt: DateTime.utc(2026, 12, 22),
        isRefilling: false,
        lastTarget: 50000,
      ),
    );

    // Assert
    expect(transaction.type, TransactionType.allocation);
    expect(transaction.amount, 50000);
    expect(transaction.principalAmount, isNull);
    expect((await statuses.watchAll().first).single.lastTarget, 50000);
    expect(await LocalEnvelopeRepository(upgraded).getAll(), hasLength(1));
    expect(await describe(upgraded), await describe(fresh));
  });
}
