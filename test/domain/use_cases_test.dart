import 'package:flutter_test/flutter_test.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/risk_item.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/models/user_profile.dart';
import 'package:sakuquest/domain/use_cases/calculate_balances.dart';
import 'package:sakuquest/domain/use_cases/calculate_level_target.dart';
import 'package:sakuquest/domain/use_cases/minimum_coverage_months.dart';
import 'package:sakuquest/domain/use_cases/validate_transfer.dart';

// Cases come from the acceptance criteria and test vectors in 03-domain-spec.md.
void main() {
  final now = DateTime.utc(2026, 12, 2);

  group('CalculateBalances', () {
    test('income, allocation, expense and transfer update balances', () {
      // Arrange
      final transactions = [
        Transaction(type: TransactionType.income, amount: 1000000, occurredAt: now),
        Transaction(
          type: TransactionType.allocation,
          amount: 300000,
          toEnvelopeId: 1,
          occurredAt: now,
        ),
        Transaction(
          type: TransactionType.allocation,
          amount: 50000,
          toEnvelopeId: 2,
          occurredAt: now,
        ),
        Transaction(
          type: TransactionType.transfer,
          amount: 100000,
          fromEnvelopeId: 1,
          toEnvelopeId: 2,
          occurredAt: now,
        ),
        Transaction(
          type: TransactionType.expense,
          amount: 20000,
          fromEnvelopeId: 2,
          occurredAt: now,
        ),
      ];

      // Act
      final balances = const CalculateBalances()(transactions);

      // Assert
      expect(balances.unallocated, 650000);
      expect(balances.of(1), 200000);
      expect(balances.of(2), 130000);
      expect(balances.of(99), 0);
    });
  });

  group('ValidateTransfer (US-06)', () {
    test('TR-01: transfer within the balance is accepted', () {
      // Act
      final check = const ValidateTransfer()(fromBalance: 300000, amount: 100000);

      // Assert
      expect(check.accepted, isTrue);
    });

    test('TR-02: transfer above the balance is rejected with the available amount', () {
      // Act
      final check = const ValidateTransfer()(fromBalance: 50000, amount: 100000);

      // Assert
      expect(check.accepted, isFalse);
      expect(check.available, 50000);
    });
  });

  group('CalculateLevelTarget', () {
    const calculate = CalculateLevelTarget();

    test('L1-01 and L1-02: Level 1 target is the sum of risk costs', () {
      // Arrange
      final risks = [
        const RiskItem(name: 'Ganti layar HP', estimatedCost: 1500000),
        const RiskItem(name: 'Servis motor', estimatedCost: 800000),
        const RiskItem(name: 'Berobat', estimatedCost: 700000),
      ];

      // Act & Assert
      expect(calculate.incidentFund(risks), 3000000);
      expect(
        calculate.incidentFund([
          ...risks,
          const RiskItem(name: 'Servis laptop kerja', estimatedCost: 1000000),
        ]),
        4000000,
      );
    });

    test('L3-01: Level 3 target = (P + productive installments) x N', () {
      // Arrange
      const debts = [
        Debt(
          name: 'Cicilan motor kerja',
          category: DebtCategory.productive,
          remainingPrincipal: 6000000,
          monthlyInstallment: 500000,
        ),
        Debt(
          name: 'Paylater',
          category: DebtCategory.consumer,
          remainingPrincipal: 900000,
          monthlyInstallment: 300000,
        ),
      ];

      // Act
      final target = calculate.incomeLossFund(
        essentialMonthlyExpense: 3000000,
        debts: debts,
        coverageMonths: 3,
      );

      // Assert: the consumer installment is not part of C.
      expect(target, 10500000);
      expect(calculate.consumerDebtRemaining(debts), 900000);
    });
  });

  group('MinimumCoverageMonths (decision Q-2)', () {
    const minimum = MinimumCoverageMonths();

    test('uses the lower bound of a single condition', () {
      expect(minimum({ProfileCondition.singleFixedIncome}), 3);
      expect(minimum({ProfileCondition.student}), 1);
    });

    test('uses the largest lower bound when conditions overlap', () {
      expect(
        minimum({ProfileCondition.student, ProfileCondition.freelancer}),
        6,
      );
    });

    test('returns null when no condition is selected', () {
      expect(minimum(<ProfileCondition>{}), isNull);
    });
  });
}
