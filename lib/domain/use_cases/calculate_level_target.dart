import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/risk_item.dart';

/// Pure target formulas for the three resilience levels.
class CalculateLevelTarget {
  const CalculateLevelTarget();

  /// Level 1 target = sum of the estimated cost of every risk item.
  int incidentFund(Iterable<RiskItem> risks) {
    return risks.fold<int>(0, (sum, risk) => sum + risk.estimatedCost);
  }

  /// Level 2 is reached when this value is 0.
  int consumerDebtRemaining(Iterable<Debt> debts) {
    return debts
        .where((debt) => debt.category == DebtCategory.consumer)
        .fold<int>(0, (sum, debt) => sum + debt.remainingPrincipal);
  }

  /// Level 3 target = (P + C) x N, where C is the sum of the monthly
  /// installments of productive debts.
  int incomeLossFund({
    required int essentialMonthlyExpense,
    required Iterable<Debt> debts,
    required int coverageMonths,
  }) {
    final productiveInstallments = debts
        .where((debt) => debt.category == DebtCategory.productive)
        .fold<int>(0, (sum, debt) => sum + debt.monthlyInstallment);
    return (essentialMonthlyExpense + productiveInstallments) * coverageMonths;
  }
}
