import 'package:drift/drift.dart';
import 'package:sakuquest/data/database/converters.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/resilience_level.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/models/user_profile.dart';

// Row classes get a "Row" suffix so they do not clash with the domain models.
// Money columns are integers in rupiah. Envelope balances are never stored.

@DataClassName('UserProfileRow')
class UserProfiles extends Table {
  @override
  String get tableName => 'user_profile';

  /// Always 1: there is one profile per installation.
  // Drift reads this as a column definition; the getter never runs like this.
  // ignore: recursive_getters
  IntColumn get id => integer().check(id.equals(1))();
  TextColumn get name => text()();
  TextColumn get birthDate => text().map(const CalendarDateConverter())();
  TextColumn get gender =>
      text().map(const SnakeCaseEnumConverter(Gender.values)).nullable()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get conditions => text().map(const ProfileConditionsConverter())();
  IntColumn get essentialMonthlyExpense => integer()();
  IntColumn get coverageMonths => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('EnvelopeRow')
class Envelopes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get kind =>
      text().map(const SnakeCaseEnumConverter(EnvelopeKind.values))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
}

@DataClassName('DebtRow')
class Debts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get category =>
      text().map(const SnakeCaseEnumConverter(DebtCategory.values))();
  IntColumn get remainingPrincipal => integer()();
  IntColumn get monthlyInstallment => integer()();
  TextColumn get dueDate =>
      text().map(const CalendarDateConverter()).nullable()();
}

@DataClassName('RiskItemRow')
class RiskItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get estimatedCost => integer()();
}

@DataClassName('TransactionRow')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type =>
      text().map(const SnakeCaseEnumConverter(TransactionType.values))();
  // ignore: recursive_getters
  IntColumn get amount => integer().check(amount.isBiggerThanValue(0))();

  /// The foreign keys stop an envelope that has transactions from being
  /// deleted, which would silently change the history.
  IntColumn get fromEnvelopeId =>
      integer().nullable().references(Envelopes, #id)();
  IntColumn get toEnvelopeId =>
      integer().nullable().references(Envelopes, #id)();
  IntColumn get debtId => integer()
      .nullable()
      .references(Debts, #id, onDelete: KeyAction.setNull)();
  TextColumn get note => text().nullable()();
  IntColumn get occurredAt => integer().map(const UtcDateTimeConverter())();
  TextColumn get inputSource =>
      text().map(const SnakeCaseEnumConverter(InputSource.values))();

  /// Added in schema version 2.
  IntColumn get principalAmount => integer().nullable()();
}

/// One row per level that has been reached. Rows are never deleted.
/// Added in schema version 2.
@DataClassName('LevelStatusRow')
class LevelStatuses extends Table {
  @override
  String get tableName => 'level_status';

  TextColumn get level =>
      text().map(const SnakeCaseEnumConverter(ResilienceLevel.values))();
  IntColumn get achievedAt => integer().map(const UtcDateTimeConverter())();
  BoolColumn get isRefilling => boolean()();
  IntColumn get lastTarget => integer()();

  @override
  Set<Column<Object>> get primaryKey => {level};
}
