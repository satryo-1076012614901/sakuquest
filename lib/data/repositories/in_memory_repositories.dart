import 'dart:async';

import 'package:sakuquest/data/repositories/debt_repository.dart';
import 'package:sakuquest/data/repositories/envelope_repository.dart';
import 'package:sakuquest/data/repositories/in_memory_crud_repository.dart';
import 'package:sakuquest/data/repositories/profile_repository.dart';
import 'package:sakuquest/data/repositories/risk_item_repository.dart';
import 'package:sakuquest/data/repositories/transaction_repository.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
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
  @override
  int idOf(Transaction item) => item.id;

  @override
  Transaction withId(Transaction item, int id) => item.copyWith(id: id);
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
