import 'package:sakuquest/domain/models/transaction.dart';

/// Result of [CalculateBalances].
class EnvelopeBalances {
  const EnvelopeBalances({required this.byEnvelope, required this.unallocated});

  final Map<int, int> byEnvelope;
  final int unallocated;

  int of(int envelopeId) => byEnvelope[envelopeId] ?? 0;
}

/// Derives every envelope balance and the unallocated amount from transactions.
///
/// balance(envelope) = allocations in + transfers in - transfers out - expenses
///                     - deallocations
/// unallocated       = incomes - allocations + deallocations
class CalculateBalances {
  const CalculateBalances();

  EnvelopeBalances call(Iterable<Transaction> transactions) {
    final byEnvelope = <int, int>{};
    var unallocated = 0;

    void addTo(int? envelopeId, int delta) {
      if (envelopeId == null) return;
      byEnvelope[envelopeId] = (byEnvelope[envelopeId] ?? 0) + delta;
    }

    for (final t in transactions) {
      switch (t.type) {
        case TransactionType.income:
          unallocated += t.amount;
        case TransactionType.allocation:
          unallocated -= t.amount;
          addTo(t.toEnvelopeId, t.amount);
        case TransactionType.expense:
          addTo(t.fromEnvelopeId, -t.amount);
        case TransactionType.transfer:
          addTo(t.fromEnvelopeId, -t.amount);
          addTo(t.toEnvelopeId, t.amount);
        case TransactionType.deallocation:
          unallocated += t.amount;
          addTo(t.fromEnvelopeId, -t.amount);
      }
    }

    return EnvelopeBalances(
      byEnvelope: Map<int, int>.unmodifiable(byEnvelope),
      unallocated: unallocated,
    );
  }
}
