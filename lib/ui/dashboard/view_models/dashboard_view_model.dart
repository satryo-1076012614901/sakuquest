import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sakuquest/data/repositories/debt_repository.dart';
import 'package:sakuquest/data/repositories/envelope_repository.dart';
import 'package:sakuquest/data/repositories/level_status_repository.dart';
import 'package:sakuquest/data/repositories/profile_repository.dart';
import 'package:sakuquest/data/repositories/risk_item_repository.dart';
import 'package:sakuquest/data/repositories/transaction_repository.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/envelope_with_balance.dart';
import 'package:sakuquest/domain/models/resilience_level.dart';
import 'package:sakuquest/domain/models/risk_item.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/models/user_profile.dart';
import 'package:sakuquest/domain/use_cases/calculate_balances.dart';
import 'package:sakuquest/domain/use_cases/calculate_level_target.dart';
import 'package:sakuquest/domain/use_cases/evaluate_level_progress.dart';
import 'package:sakuquest/domain/use_cases/suggest_allocation.dart';

/// ViewModel of the dashboard: remaining balance per envelope, the state of
/// the three levels and the suggested allocation (US-07, US-10, US-11).
///
/// It listens to six repositories. Once every one of them has delivered its
/// data, each change recomputes the state, saves newly reached levels and
/// calls [notifyListeners] so `Consumer` rebuilds the View.
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({
    required EnvelopeRepository envelopeRepository,
    required TransactionRepository transactionRepository,
    required RiskItemRepository riskItemRepository,
    required DebtRepository debtRepository,
    required ProfileRepository profileRepository,
    required LevelStatusRepository levelStatusRepository,
    this._calculateBalances = const CalculateBalances(),
    this._calculateLevelTarget = const CalculateLevelTarget(),
    this._evaluateLevelProgress = const EvaluateLevelProgress(),
    this._suggestAllocation = const SuggestAllocation(),
  })  : _transactionRepository = transactionRepository,
        _levelStatusRepository = levelStatusRepository {
    _listen(envelopeRepository.watchAll(), (items) => _envelopes = items);
    _listen(transactionRepository.watchAll(), (items) => _transactions = items);
    _listen(riskItemRepository.watchAll(), (items) => _risks = items);
    _listen(debtRepository.watchAll(), (items) => _debts = items);
    _listen(profileRepository.watch(), (profile) => _profile = profile);
    _listen(levelStatusRepository.watchAll(), (items) {
      _statuses = {for (final status in items) status.level: status};
    });
  }

  final TransactionRepository _transactionRepository;
  final LevelStatusRepository _levelStatusRepository;
  final CalculateBalances _calculateBalances;
  final CalculateLevelTarget _calculateLevelTarget;
  final EvaluateLevelProgress _evaluateLevelProgress;
  final SuggestAllocation _suggestAllocation;
  final List<StreamSubscription<Object?>> _subscriptions = [];

  /// Number of streams that have not delivered their first value yet.
  int _pending = 0;

  List<Envelope> _envelopes = const [];
  List<Transaction> _transactions = const [];
  List<RiskItem> _risks = const [];
  List<Debt> _debts = const [];
  UserProfile? _profile;
  Map<ResilienceLevel, LevelStatus> _statuses = {};

  List<EnvelopeWithBalance> _envelopeBalances = const [];
  int _unallocated = 0;
  int _consumerDebtRemaining = 0;
  List<LevelProgress> _levels = const [];
  AllocationSuggestion? _suggestion;

  List<EnvelopeWithBalance> get envelopes => _envelopeBalances;
  int get unallocated => _unallocated;
  int get consumerDebtRemaining => _consumerDebtRemaining;

  /// Level 1 to 3 in order. Empty until all data has been loaded.
  List<LevelProgress> get levels => _levels;

  /// Null when there is nothing useful to suggest.
  AllocationSuggestion? get suggestion => _suggestion;

  /// Allocates [suggestion], as confirmed by the user.
  Future<void> applySuggestion(AllocationSuggestion suggestion) async {
    // The data may have changed while the confirmation was open.
    if (suggestion.amount > _unallocated) return;
    await _transactionRepository.add(
      Transaction(
        type: TransactionType.allocation,
        amount: suggestion.amount,
        toEnvelopeId: suggestion.envelope.id,
        occurredAt: DateTime.now().toUtc(),
      ),
    );
  }

  void _listen<T>(Stream<T> stream, void Function(T value) store) {
    var isFirst = true;
    _pending++;
    _subscriptions.add(
      stream.listen((value) {
        store(value);
        if (isFirst) {
          isFirst = false;
          _pending--;
        }
        // Partial data must never be evaluated: with the debts still missing,
        // for example, Level 2 would look reached and be saved for good.
        if (_pending == 0) _recompute();
      }),
    );
  }

  void _recompute() {
    final balances = _calculateBalances(_transactions);
    final active = _envelopes.where((e) => !e.isArchived).toList()
      ..sort(compareEnvelopes);
    _envelopeBalances = [
      for (final envelope in active)
        EnvelopeWithBalance(envelope: envelope, balance: balances.of(envelope.id)),
    ];
    _unallocated = balances.unallocated;
    _consumerDebtRemaining = _calculateLevelTarget.consumerDebtRemaining(_debts);
    final profile = _profile;
    _levels = _evaluateLevelProgress(
      achieved: _statuses.keys.toSet(),
      incidentFundBalance: _sumBalance(EnvelopeKind.incidentFund),
      incidentFundTarget: _calculateLevelTarget.incidentFund(_risks),
      consumerDebtRemaining: _consumerDebtRemaining,
      incomeLossFundBalance: _sumBalance(EnvelopeKind.incomeLossFund),
      incomeLossFundTarget: profile == null
          ? null
          : _calculateLevelTarget.incomeLossFund(
              essentialMonthlyExpense: profile.essentialMonthlyExpense,
              debts: _debts,
              coverageMonths: profile.coverageMonths,
            ),
    );
    _suggestion = _suggestAllocation(
      levels: _levels,
      envelopes: active,
      unallocated: _unallocated,
    );
    _saveChangedStatuses();
    notifyListeners();
  }

  void _saveChangedStatuses() {
    for (final progress in _levels.where((level) => level.isAchieved)) {
      final saved = _statuses[progress.level];
      final status = LevelStatus(
        level: progress.level,
        achievedAt: saved?.achievedAt ?? DateTime.now().toUtc(),
        isRefilling: progress.state == LevelState.refilling,
        lastTarget: progress.target ?? 0,
      );
      if (saved != null &&
          saved.isRefilling == status.isRefilling &&
          saved.lastTarget == status.lastTarget) {
        continue;
      }
      // Remembered right away, so the next change does not save it again.
      _statuses[progress.level] = status;
      unawaited(_levelStatusRepository.save(status));
    }
  }

  int _sumBalance(EnvelopeKind kind) => _envelopeBalances
      .where((item) => item.envelope.kind == kind)
      .fold<int>(0, (sum, item) => sum + item.balance);

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}
