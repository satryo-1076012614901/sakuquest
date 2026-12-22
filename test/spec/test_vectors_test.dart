// Runs the shared JSON test vectors in spec/test_vectors/ against the Dart
// use cases. Another implementation of the same rules can reuse the files.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/resilience_level.dart';
import 'package:sakuquest/domain/models/risk_item.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/models/user_profile.dart';
import 'package:sakuquest/domain/use_cases/calculate_balances.dart';
import 'package:sakuquest/domain/use_cases/calculate_level_target.dart';
import 'package:sakuquest/domain/use_cases/evaluate_level_progress.dart';
import 'package:sakuquest/domain/use_cases/suggest_allocation.dart';
import 'package:sakuquest/domain/use_cases/suggest_coverage_months.dart';
import 'package:sakuquest/domain/use_cases/validate_transfer.dart';

typedef Json = Map<String, dynamic>;

/// Declares one test per case of `spec/test_vectors/<rule>.json`. [run] maps
/// the input of a case to a result with the same shape as `expected`.
void testVectors(String rule, Json? Function(Json input) run) {
  final file = File('spec/test_vectors/$rule.json');
  final content = jsonDecode(file.readAsStringSync()) as Json;
  group(rule, () {
    for (final testCase in (content['cases'] as List).cast<Json>()) {
      test(testCase['id'], () {
        expect(run(testCase['input'] as Json), testCase['expected']);
      });
    }
  });
}

Json runTransfer(Json input) {
  const from = 1;
  const to = 2;
  final amount = input['amount'] as int;
  final check =
      const ValidateTransfer()(fromBalance: input['fromBalance'], amount: amount);
  if (!check.accepted) return {'accepted': false, 'available': check.available};

  final now = DateTime.utc(2026);
  final balances = const CalculateBalances()([
    for (final (envelope, balance) in [
      (from, input['fromBalance'] as int),
      (to, input['toBalance'] as int),
    ])
      if (balance > 0)
        Transaction(
          type: TransactionType.allocation,
          amount: balance,
          toEnvelopeId: envelope,
          occurredAt: now,
        ),
    Transaction(
      type: TransactionType.transfer,
      amount: amount,
      fromEnvelopeId: from,
      toEnvelopeId: to,
      occurredAt: now,
    ),
  ]);
  return {
    'accepted': true,
    'fromBalance': balances.of(from),
    'toBalance': balances.of(to),
  };
}

Json runBalances(Json input) {
  final balances = const CalculateBalances()([
    for (final item in (input['transactions'] as List).cast<Json>())
      Transaction(
        type: TransactionType.values.byName(item['type']),
        amount: item['amount'],
        fromEnvelopeId: item['from'],
        toEnvelopeId: item['to'],
        occurredAt: DateTime.utc(2026),
      ),
  ]);
  return {
    'unallocated': balances.unallocated,
    'envelopes': {
      for (final MapEntry(:key, :value) in balances.byEnvelope.entries)
        '$key': value,
    },
  };
}

Json runLevelProgress(Json input) {
  final levels = const EvaluateLevelProgress()(
    achieved: (input['achieved'] as List)
        .cast<String>()
        .map(ResilienceLevel.values.byName)
        .toSet(),
    incidentFundBalance: input['incidentFundBalance'],
    incidentFundTarget: input['incidentFundTarget'],
    consumerDebtRemaining: input['consumerDebtRemaining'],
    incomeLossFundBalance: input['incomeLossFundBalance'],
    incomeLossFundTarget: input['incomeLossFundTarget'],
  );
  return {
    'states': [for (final level in levels) level.state.name],
    'remaining': [for (final level in levels) level.remaining],
  };
}

Json? runSuggestAllocation(Json input) {
  final suggestion = const SuggestAllocation()(
    levels: [
      for (final level in ResilienceLevel.values)
        LevelProgress(
          level: level,
          state: LevelState.values.byName(input['states'][level.index]),
          saved: 0,
          target: 0,
          remaining: input['remaining'][level.index],
        ),
    ],
    envelopes: const [
      Envelope(id: 1, name: 'Dana Insiden', kind: EnvelopeKind.incidentFund),
      Envelope(id: 2, name: 'Dana PHK', kind: EnvelopeKind.incomeLossFund),
    ],
    unallocated: input['unallocated'],
  );
  if (suggestion == null) return null;
  return {
    'envelope': suggestion.envelope.kind.name,
    'amount': suggestion.amount,
    'isRefill': suggestion.isRefill,
  };
}

void main() {
  const levelTarget = CalculateLevelTarget();

  testVectors('level1_target', (input) {
    final risks = (input['riskCosts'] as List)
        .cast<int>()
        .map((cost) => RiskItem(name: 'risk', estimatedCost: cost));
    return {'target': levelTarget.incidentFund(risks)};
  });

  testVectors('level3_target', (input) {
    final debts = (input['productiveInstallments'] as List).cast<int>().map(
          (installment) => Debt(
            name: 'debt',
            category: DebtCategory.productive,
            remainingPrincipal: 0,
            monthlyInstallment: installment,
          ),
        );
    return {
      'target': levelTarget.incomeLossFund(
        essentialMonthlyExpense: input['essentialMonthlyExpense'],
        debts: debts,
        coverageMonths: input['coverageMonths'],
      ),
    };
  });

  testVectors('transfer', runTransfer);
  testVectors('balances', runBalances);
  testVectors('level_progress', runLevelProgress);
  testVectors('suggest_allocation', runSuggestAllocation);

  testVectors('coverage_months_suggestion', (input) {
    final suggestion = const SuggestCoverageMonths()(
      conditions: (input['conditions'] as List)
          .cast<String>()
          .map(ProfileCondition.values.byName)
          .toSet(),
      age: input['age'],
    );
    if (suggestion == null) return null;
    return {
      'minimum': suggestion.minimum,
      'ageBonus': suggestion.ageBonus,
      'suggested': suggestion.suggested,
    };
  });
}
