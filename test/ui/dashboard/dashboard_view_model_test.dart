// Unit tests for DashboardViewModel: when levels are reached and saved, refill
// mode (acceptance criteria of US-11) and the suggested allocation.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sakuquest/app/dependencies.dart';
import 'package:sakuquest/data/repositories/in_memory_repositories.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/resilience_level.dart';
import 'package:sakuquest/domain/models/risk_item.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/models/user_profile.dart';
import 'package:sakuquest/ui/dashboard/view_models/dashboard_view_model.dart';

/// Delivers its first list only when the test says so, like a slow query.
class SlowDebtRepository extends InMemoryDebtRepository {
  final ready = Completer<void>();

  @override
  Stream<List<Debt>> watchAll() async* {
    await ready.future;
    yield* super.watchAll();
  }
}

void main() {
  late AppRepositories repositories;
  late DashboardViewModel viewModel;
  late int incidentFundId;

  DashboardViewModel createViewModel({InMemoryDebtRepository? debts}) =>
      DashboardViewModel(
        envelopeRepository: repositories.envelopes,
        transactionRepository: repositories.transactions,
        riskItemRepository: repositories.risks,
        debtRepository: debts ?? repositories.debts,
        profileRepository: repositories.profile,
        levelStatusRepository: repositories.levelStatuses,
      );

  Future<void> record(TransactionType type, int amount, {int? from, int? to}) async {
    await repositories.transactions.add(
      Transaction(
        type: type,
        amount: amount,
        fromEnvelopeId: from,
        toEnvelopeId: to,
        occurredAt: DateTime.utc(2026, 12, 22),
      ),
    );
    await pumpEventQueue();
  }

  List<LevelState> states() => viewModel.levels.map((l) => l.state).toList();

  Future<List<LevelStatus>> savedStatuses() =>
      repositories.levelStatuses.watchAll().first;

  // Shared "Arrange": target Level 1 is Rp3.000.000, one consumer debt.
  setUp(() async {
    repositories = AppRepositories.inMemory();
    incidentFundId = (await repositories.envelopes.getAll())
        .firstWhere((e) => e.kind == EnvelopeKind.incidentFund)
        .id;
    await repositories.risks
        .add(const RiskItem(name: 'Ganti layar HP', estimatedCost: 3000000));
    await repositories.debts.add(
      const Debt(
        name: 'Paylater',
        category: DebtCategory.consumer,
        remainingPrincipal: 500000,
        monthlyInstallment: 100000,
      ),
    );
    await repositories.profile.save(
      UserProfile(
        name: 'Raka',
        birthDate: DateTime(2000, 1, 15),
        conditions: const {ProfileCondition.singleFixedIncome},
        essentialMonthlyExpense: 3000000,
        coverageMonths: 3,
      ),
    );
    viewModel = createViewModel();
    await pumpEventQueue();
  });

  tearDown(() => viewModel.dispose());

  test('Level 1 is reached and saved when the balance equals the target', () async {
    // Arrange
    await record(TransactionType.income, 5000000);
    expect(await savedStatuses(), isEmpty);

    // Act
    await record(TransactionType.allocation, 3000000, to: incidentFundId);

    // Assert
    expect(states(), [LevelState.achieved, LevelState.active, LevelState.locked]);
    final saved = (await savedStatuses()).single;
    expect(saved.level, ResilienceLevel.incidentFund);
    expect(saved.isRefilling, isFalse);
    expect(saved.lastTarget, 3000000);
  });

  test('using the incident fund keeps Level 1 and starts refill mode', () async {
    // Arrange
    await record(TransactionType.income, 5000000);
    await record(TransactionType.allocation, 3000000, to: incidentFundId);
    final achievedAt = (await savedStatuses()).single.achievedAt;

    // Act
    await record(TransactionType.expense, 1200000, from: incidentFundId);

    // Assert: still reached, refill target Rp1.200.000, first in line for money.
    expect(states().first, LevelState.refilling);
    expect(viewModel.levels.first.isAchieved, isTrue);
    expect(viewModel.levels.first.remaining, 1200000);
    final saved = (await savedStatuses()).single;
    expect(saved.isRefilling, isTrue);
    expect(saved.achievedAt, achievedAt);
    final suggestion = viewModel.suggestion!;
    expect(suggestion.envelope.id, incidentFundId);
    expect(suggestion.amount, 1200000);
    expect(suggestion.isRefill, isTrue);
  });

  test('applying the suggestion ends refill mode', () async {
    // Arrange
    await record(TransactionType.income, 5000000);
    await record(TransactionType.allocation, 3000000, to: incidentFundId);
    await record(TransactionType.expense, 1200000, from: incidentFundId);

    // Act
    await viewModel.applySuggestion(viewModel.suggestion!);
    await pumpEventQueue();

    // Assert
    expect(states().first, LevelState.achieved);
    expect((await savedStatuses()).single.isRefilling, isFalse);
    expect(viewModel.unallocated, 800000);
  });

  test('a suggestion that is no longer covered is not applied', () async {
    // Arrange
    await record(TransactionType.income, 1000000);
    final outdated = viewModel.suggestion!;
    await record(TransactionType.allocation, 600000, to: incidentFundId);

    // Act
    await viewModel.applySuggestion(outdated);
    await pumpEventQueue();

    // Assert
    expect(viewModel.unallocated, 400000);
  });

  test('a reached level is still reached after a restart', () async {
    // Arrange
    await record(TransactionType.income, 5000000);
    await record(TransactionType.allocation, 3000000, to: incidentFundId);
    await record(TransactionType.expense, 1200000, from: incidentFundId);
    viewModel.dispose();

    // Act
    viewModel = createViewModel();
    await pumpEventQueue();

    // Assert
    expect(states().first, LevelState.refilling);
  });

  test('nothing is evaluated or saved while data is still loading', () async {
    // Arrange: Level 1 is reached, and the debts arrive last.
    await record(TransactionType.income, 5000000);
    await record(TransactionType.allocation, 3000000, to: incidentFundId);
    viewModel.dispose();
    final slowDebts = SlowDebtRepository();
    await slowDebts.add((await repositories.debts.getAll()).single);

    // Act
    viewModel = createViewModel(debts: slowDebts);
    await pumpEventQueue();
    final levelsWhileLoading = viewModel.levels;
    slowDebts.ready.complete();
    await pumpEventQueue();

    // Assert: Level 2 was never saved as reached by mistake.
    expect(levelsWhileLoading, isEmpty);
    expect(states()[1], LevelState.active);
    expect(
      (await savedStatuses()).map((s) => s.level),
      [ResilienceLevel.incidentFund],
    );
  });
}
