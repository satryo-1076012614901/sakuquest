import 'package:drift/drift.dart';
import 'package:sakuquest/data/database/app_database.dart';
import 'package:sakuquest/data/database/tables.dart';
import 'package:sakuquest/data/repositories/debt_repository.dart';
import 'package:sakuquest/data/repositories/envelope_repository.dart';
import 'package:sakuquest/data/repositories/level_status_repository.dart';
import 'package:sakuquest/data/repositories/local_crud_repository.dart';
import 'package:sakuquest/data/repositories/profile_repository.dart';
import 'package:sakuquest/data/repositories/risk_item_repository.dart';
import 'package:sakuquest/data/repositories/transaction_repository.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/resilience_level.dart';
import 'package:sakuquest/domain/models/risk_item.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/models/user_profile.dart';

// Nullable fields are written with Value(...), so null clears the column
// instead of leaving the old value in place.

class LocalEnvelopeRepository
    extends LocalCrudRepository<Envelope, Envelopes, EnvelopeRow>
    implements EnvelopeRepository {
  const LocalEnvelopeRepository(super.database);

  @override
  TableInfo<Envelopes, EnvelopeRow> get table => database.envelopes;

  @override
  GeneratedColumn<int> get idColumn => database.envelopes.id;

  @override
  int idOf(Envelope item) => item.id;

  @override
  Envelope withId(Envelope item, int id) => item.copyWith(id: id);

  @override
  Envelope toDomain(EnvelopeRow row) => Envelope(
        id: row.id,
        name: row.name,
        kind: row.kind,
        sortOrder: row.sortOrder,
        isArchived: row.isArchived,
      );

  @override
  Insertable<EnvelopeRow> toCompanion(Envelope item) => EnvelopesCompanion.insert(
        name: item.name,
        kind: item.kind,
        sortOrder: Value(item.sortOrder),
        isArchived: Value(item.isArchived),
      );
}

class LocalTransactionRepository
    extends LocalCrudRepository<Transaction, Transactions, TransactionRow>
    implements TransactionRepository {
  const LocalTransactionRepository(super.database);

  @override
  TableInfo<Transactions, TransactionRow> get table => database.transactions;

  @override
  GeneratedColumn<int> get idColumn => database.transactions.id;

  @override
  int idOf(Transaction item) => item.id;

  @override
  Transaction withId(Transaction item, int id) => item.copyWith(id: id);

  @override
  Transaction toDomain(TransactionRow row) => Transaction(
        id: row.id,
        type: row.type,
        amount: row.amount,
        fromEnvelopeId: row.fromEnvelopeId,
        toEnvelopeId: row.toEnvelopeId,
        debtId: row.debtId,
        principalAmount: row.principalAmount,
        note: row.note,
        occurredAt: row.occurredAt,
        inputSource: row.inputSource,
      );

  @override
  Insertable<TransactionRow> toCompanion(Transaction item) =>
      TransactionsCompanion.insert(
        type: item.type,
        amount: item.amount,
        fromEnvelopeId: Value(item.fromEnvelopeId),
        toEnvelopeId: Value(item.toEnvelopeId),
        debtId: Value(item.debtId),
        principalAmount: Value(item.principalAmount),
        note: Value(item.note),
        occurredAt: item.occurredAt,
        inputSource: item.inputSource,
      );

  // The transaction and the debt change together or not at all.

  @override
  Future<Transaction> add(Transaction item) => database.transaction(() async {
        await _changePrincipal(item, -1);
        return super.add(item);
      });

  @override
  Future<void> update(Transaction item) => database.transaction(() async {
        await _restorePrincipal(item.id);
        await _changePrincipal(item, -1);
        await super.update(item);
      });

  @override
  Future<void> delete(int id) => database.transaction(() async {
        await _restorePrincipal(id);
        await super.delete(id);
      });

  Future<void> _restorePrincipal(int transactionId) async {
    final row = await (database.select(database.transactions)
          ..where((t) => t.id.equals(transactionId)))
        .getSingleOrNull();
    if (row != null) await _changePrincipal(toDomain(row), 1);
  }

  Future<void> _changePrincipal(Transaction item, int sign) async {
    final debtId = item.debtId;
    final principal = item.principalAmount;
    if (debtId == null || principal == null) return;
    await (database.update(database.debts)..where((d) => d.id.equals(debtId)))
        .write(
      DebtsCompanion.custom(
        remainingPrincipal:
            database.debts.remainingPrincipal + Constant(sign * principal),
      ),
    );
  }
}

class LocalRiskItemRepository
    extends LocalCrudRepository<RiskItem, RiskItems, RiskItemRow>
    implements RiskItemRepository {
  const LocalRiskItemRepository(super.database);

  @override
  TableInfo<RiskItems, RiskItemRow> get table => database.riskItems;

  @override
  GeneratedColumn<int> get idColumn => database.riskItems.id;

  @override
  int idOf(RiskItem item) => item.id;

  @override
  RiskItem withId(RiskItem item, int id) => item.copyWith(id: id);

  @override
  RiskItem toDomain(RiskItemRow row) =>
      RiskItem(id: row.id, name: row.name, estimatedCost: row.estimatedCost);

  @override
  Insertable<RiskItemRow> toCompanion(RiskItem item) =>
      RiskItemsCompanion.insert(name: item.name, estimatedCost: item.estimatedCost);
}

class LocalDebtRepository extends LocalCrudRepository<Debt, Debts, DebtRow>
    implements DebtRepository {
  const LocalDebtRepository(super.database);

  @override
  TableInfo<Debts, DebtRow> get table => database.debts;

  @override
  GeneratedColumn<int> get idColumn => database.debts.id;

  @override
  int idOf(Debt item) => item.id;

  @override
  Debt withId(Debt item, int id) => item.copyWith(id: id);

  @override
  Debt toDomain(DebtRow row) => Debt(
        id: row.id,
        name: row.name,
        category: row.category,
        remainingPrincipal: row.remainingPrincipal,
        monthlyInstallment: row.monthlyInstallment,
        dueDate: row.dueDate,
      );

  @override
  Insertable<DebtRow> toCompanion(Debt item) => DebtsCompanion.insert(
        name: item.name,
        category: item.category,
        remainingPrincipal: item.remainingPrincipal,
        monthlyInstallment: item.monthlyInstallment,
        dueDate: Value(item.dueDate),
      );
}

class LocalLevelStatusRepository implements LevelStatusRepository {
  const LocalLevelStatusRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<List<LevelStatus>> watchAll() => _database
      .select(_database.levelStatuses)
      .map(
        (row) => LevelStatus(
          level: row.level,
          achievedAt: row.achievedAt,
          isRefilling: row.isRefilling,
          lastTarget: row.lastTarget,
        ),
      )
      .watch();

  @override
  Future<void> save(LevelStatus status) async {
    await _database.into(_database.levelStatuses).insertOnConflictUpdate(
          LevelStatusesCompanion.insert(
            level: status.level,
            achievedAt: status.achievedAt,
            isRefilling: status.isRefilling,
            lastTarget: status.lastTarget,
          ),
        );
  }
}

class LocalProfileRepository implements ProfileRepository {
  const LocalProfileRepository(this._database);

  static const _singleRowId = 1;

  final AppDatabase _database;

  @override
  Stream<UserProfile?> watch() => _database
      .select(_database.userProfiles)
      .watchSingleOrNull()
      .map((row) => row == null ? null : _toDomain(row));

  @override
  Future<void> save(UserProfile profile) async {
    await _database.into(_database.userProfiles).insertOnConflictUpdate(
          UserProfilesCompanion.insert(
            id: const Value(_singleRowId),
            name: profile.name,
            birthDate: profile.birthDate,
            gender: Value(profile.gender),
            photoPath: Value(profile.photoPath),
            conditions: profile.conditions,
            essentialMonthlyExpense: profile.essentialMonthlyExpense,
            coverageMonths: profile.coverageMonths,
          ),
        );
  }

  UserProfile _toDomain(UserProfileRow row) => UserProfile(
        name: row.name,
        birthDate: row.birthDate,
        gender: row.gender,
        photoPath: row.photoPath,
        conditions: row.conditions,
        essentialMonthlyExpense: row.essentialMonthlyExpense,
        coverageMonths: row.coverageMonths,
      );
}
