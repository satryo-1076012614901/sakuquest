import 'dart:math' as math;

import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/resilience_level.dart';

/// Result of [SuggestAllocation].
class AllocationSuggestion {
  const AllocationSuggestion({
    required this.envelope,
    required this.amount,
    required this.isRefill,
  });

  final Envelope envelope;
  final int amount;
  final bool isRefill;
}

/// Suggests where unallocated money should go first: the lowest level in
/// refill mode, otherwise the active level. The amount is the smaller of what
/// that level still needs and what is unallocated.
///
/// The debt level has no envelope. While it has priority there is no
/// suggestion, because the money should pay off debt instead of being saved.
class SuggestAllocation {
  const SuggestAllocation();

  AllocationSuggestion? call({
    required List<LevelProgress> levels,
    required Iterable<Envelope> envelopes,
    required int unallocated,
  }) {
    final priority = _firstIn(LevelState.refilling, levels) ??
        _firstIn(LevelState.active, levels);
    if (priority == null) return null;

    final kind = switch (priority.level) {
      ResilienceLevel.incidentFund => EnvelopeKind.incidentFund,
      ResilienceLevel.consumerDebtFree => null,
      ResilienceLevel.incomeLossFund => EnvelopeKind.incomeLossFund,
    };
    final amount = math.min(priority.remaining, unallocated);
    if (kind == null || amount <= 0) return null;

    for (final envelope in envelopes) {
      if (envelope.kind == kind && !envelope.isArchived) {
        return AllocationSuggestion(
          envelope: envelope,
          amount: amount,
          isRefill: priority.state == LevelState.refilling,
        );
      }
    }
    return null;
  }

  static LevelProgress? _firstIn(LevelState state, List<LevelProgress> levels) {
    for (final level in levels) {
      if (level.state == state) return level;
    }
    return null;
  }
}
