import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sakuquest/data/repositories/debt_repository.dart';
import 'package:sakuquest/data/repositories/envelope_repository.dart';
import 'package:sakuquest/data/repositories/profile_repository.dart';
import 'package:sakuquest/data/repositories/risk_item_repository.dart';
import 'package:sakuquest/data/repositories/transaction_repository.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/envelope_with_balance.dart';
import 'package:sakuquest/domain/models/risk_item.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/models/user_profile.dart';
import 'package:sakuquest/domain/use_cases/calculate_balances.dart';
import 'package:sakuquest/domain/use_cases/calculate_level_target.dart';

/// ViewModel of the dashboard: remaining balance per envelope and level targets.
///
/// It listens to five repositories and recomputes its state whenever any of
/// them changes, then calls [notifyListeners] so `Consumer` rebuilds the View.
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({
    required EnvelopeRepository envelopeRepository,
    required TransactionRepository transactionRepository,
    required RiskItemRepository riskItemRepository,
    required DebtRepository debtRepository,
    required ProfileRepository profileRepository,
    this._calculateBalances = const CalculateBalances(),
    this._calculateLevelTarget = const CalculateLevelTarget(),
  }) {
    _subscriptions.addAll(<StreamSubscription<Object?>>[
      envelopeRepository.watchAll().listen((items) {
        _envelopes = items;
        _recompute();
      }),
      transactionRepository.watchAll().listen((items) {
        _transactions = items;
        _recompute();
      }),
      riskItemRepository.watchAll().listen((items) {
        _risks = items;
        _recompute();
      }),
      debtRepository.watchAll().listen((items) {
        _debts = items;
        _recompute();
      }),
      profileRepository.watch().listen((profile) {
        _profile = profile;
        _recompute();
      }),
    ]);
  }

  final CalculateBalances _calculateBalances;
  final CalculateLevelTarget _calculateLevelTarget;
  final List<StreamSubscription<Object?>> _subscriptions = [];

  List<Envelope> _envelopes = const [];
  List<Transaction> _transactions = const [];
  List<RiskItem> _risks = const [];
  List<Debt> _debts = const [];
  UserProfile? _profile;

  List<EnvelopeWithBalance> _envelopeBalances = const [];
  int _unallocated = 0;
  int _incidentFundBalance = 0;
  int _incomeLossFundBalance = 0;
  int _level1Target = 0;
  int _consumerDebtRemaining = 0;
  int? _level3Target;

  List<EnvelopeWithBalance> get envelopes => _envelopeBalances;
  int get unallocated => _unallocated;
  int get incidentFundBalance => _incidentFundBalance;
  int get incomeLossFundBalance => _incomeLossFundBalance;
  int get level1Target => _level1Target;
  int get consumerDebtRemaining => _consumerDebtRemaining;

  /// Null until the profile has been filled in.
  int? get level3Target => _level3Target;

  void _recompute() {
    final balances = _calculateBalances(_transactions);
    final active = _envelopes.where((e) => !e.isArchived).toList()
      ..sort(compareEnvelopes);
    _envelopeBalances = [
      for (final envelope in active)
        EnvelopeWithBalance(envelope: envelope, balance: balances.of(envelope.id)),
    ];
    _unallocated = balances.unallocated;
    _incidentFundBalance = _sumBalance(EnvelopeKind.incidentFund);
    _incomeLossFundBalance = _sumBalance(EnvelopeKind.incomeLossFund);
    _level1Target = _calculateLevelTarget.incidentFund(_risks);
    _consumerDebtRemaining = _calculateLevelTarget.consumerDebtRemaining(_debts);
    final profile = _profile;
    _level3Target = profile == null
        ? null
        : _calculateLevelTarget.incomeLossFund(
            essentialMonthlyExpense: profile.essentialMonthlyExpense,
            debts: _debts,
            coverageMonths: profile.coverageMonths,
          );
    notifyListeners();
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
