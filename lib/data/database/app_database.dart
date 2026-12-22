import 'package:drift/drift.dart';
import 'package:sakuquest/data/database/converters.dart';
import 'package:sakuquest/data/database/tables.dart';
import 'package:sakuquest/data/default_envelopes.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/resilience_level.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/models/user_profile.dart';

part 'app_database.g.dart';

/// Local database of the app. How the file is opened and encrypted is decided
/// by the [QueryExecutor] (see `encrypted_database.dart`), so tests can use an
/// in-memory database.
///
/// Every schema change must raise [schemaVersion], add a migration step and
/// add a new SQL file in `spec/schema/`.
@DriftDatabase(
  tables: [
    UserProfiles,
    Envelopes,
    Debts,
    RiskItems,
    Transactions,
    LevelStatuses,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async {
          await migrator.createAll();
          await batch(
            (batch) => batch.insertAll(envelopes, [
              for (final envelope in defaultEnvelopes)
                EnvelopesCompanion.insert(
                  name: envelope.name,
                  kind: envelope.kind,
                  sortOrder: Value(envelope.sortOrder),
                ),
            ]),
          );
        },
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            await migrator.createTable(levelStatuses);
            await migrator.addColumn(transactions, transactions.principalAmount);
          }
        },
        // SQLite only enforces foreign keys when this is set per connection.
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );
}
