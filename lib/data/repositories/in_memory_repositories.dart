import 'dart:async';

import 'package:sakuquest/data/repositories/debt_repository.dart';
import 'package:sakuquest/data/repositories/envelope_repository.dart';
import 'package:sakuquest/data/repositories/in_memory_crud_repository.dart';
import 'package:sakuquest/data/repositories/level_status_repository.dart';
import 'package:sakuquest/data/repositories/profile_repository.dart';
import 'package:sakuquest/data/repositories/risk_item_repository.dart';
import 'package:sakuquest/data/repositories/transaction_repository.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/resilience_level.dart';
import 'package:sakuquest/domain/models/risk_item.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/models/user_profile.dart';

class InMemoryEnvelopeRepository extends InMemoryCrudRepository<Envelope>
    implements EnvelopeRepository {
  @override
  int idOf(Envelope item) => item.id;

  @override
  Envelope withId(Envelope item, int id) => item.copyWith(id: id);
}

class InMemoryTransactionRepository extends InMemoryCrudRepository<Transaction>
    implements TransactionRepository {
  InMemoryTransactionRepository({required this._debts});

  final DebtRepository _debts;

  @override
  int idOf(Transaction item) => item.id;

  @override
  Transaction withId(Transaction item, int id) => item.copyWith(id: id);

  @override
  Future<Transaction> add(Transaction item) async {
    await _changePrincipal(item, -1);
    return super.add(item);
  }

  @override
  Future<void> update(Transaction item) async {
    await _restorePrincipal(item.id);
    await _changePrincipal(item, -1);
    await super.update(item);
  }

  @override
  Future<void> delete(int id) async {
    await _restorePrincipal(id);
    await super.delete(id);
  }

  Future<void> _restorePrincipal(int id) async {
    for (final item in await getAll()) {
      if (item.id == id) await _changePrincipal(item, 1);
    }
  }

  Future<void> _changePrincipal(Transaction item, int sign) async {
    for (final debt in await _debts.getAll()) {
      if (debt.id != item.debtId) continue;
      final change = sign * (item.principalAmount ?? 0);
      await _debts.update(
        debt.copyWith(remainingPrincipal: debt.remainingPrincipal + change),
      );
    }
  }
}

class InMemoryRiskItemRepository extends InMemoryCrudRepository<RiskItem>
    implements RiskItemRepository {
  @override
  int idOf(RiskItem item) => item.id;

  @override
  RiskItem withId(RiskItem item, int id) => item.copyWith(id: id);
}

class InMemoryDebtRepository extends InMemoryCrudRepository<Debt>
    implements DebtRepository {
  @override
  int idOf(Debt item) => item.id;

  @override
  Debt withId(Debt item, int id) => item.copyWith(id: id);
}

class InMemoryLevelStatusRepository implements LevelStatusRepository {
  final Map<ResilienceLevel, LevelStatus> _statuses = {};
  final StreamController<List<LevelStatus>> _changes =
      StreamController<List<LevelStatus>>.broadcast();

  @override
  Stream<List<LevelStatus>> watchAll() async* {
    yield _statuses.values.toList();
    yield* _changes.stream;
  }

  @override
  Future<void> save(LevelStatus status) async {
    _statuses[status.level] = status;
    _changes.add(_statuses.values.toList());
  }
}

class InMemoryProfileRepository implements ProfileRepository {
  UserProfile? _profile;
  final StreamController<UserProfile?> _changes =
      StreamController<UserProfile?>.broadcast();

  @override
  Stream<UserProfile?> watch() async* {
    yield _profile;
    yield* _changes.stream;
  }

  @override
  Future<void> save(UserProfile profile) async {
    _profile = profile;
    _changes.add(profile);
  }
}
