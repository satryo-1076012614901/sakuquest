import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sakuquest/data/repositories/debt_repository.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/use_cases/calculate_level_target.dart';

/// ViewModel of the debt list (US-09).
class DebtListViewModel extends ChangeNotifier {
  DebtListViewModel({
    required DebtRepository debtRepository,
    this._calculateLevelTarget = const CalculateLevelTarget(),
  })  : _repository = debtRepository {
    _subscription = debtRepository.watchAll().listen((items) {
      _items = items;
      notifyListeners();
    });
  }

  final DebtRepository _repository;
  final CalculateLevelTarget _calculateLevelTarget;
  late final StreamSubscription<List<Debt>> _subscription;

  List<Debt> _items = const [];

  List<Debt> get items => _items;

  /// Level 2 is reached when this is 0.
  int get consumerDebtRemaining =>
      _calculateLevelTarget.consumerDebtRemaining(_items);

  /// C in the Level 3 formula.
  int get productiveMonthlyInstallments => _items
      .where((debt) => debt.category == DebtCategory.productive)
      .fold<int>(0, (sum, debt) => sum + debt.monthlyInstallment);

  Future<void> addDebt({
    required String name,
    required DebtCategory category,
    required int remainingPrincipal,
    required int monthlyInstallment,
  }) {
    return _repository.add(
      Debt(
        name: name,
        category: category,
        remainingPrincipal: remainingPrincipal,
        monthlyInstallment: monthlyInstallment,
      ),
    );
  }

  Future<void> updateDebt(Debt debt) => _repository.update(debt);

  Future<void> deleteDebt(int id) => _repository.delete(id);

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
