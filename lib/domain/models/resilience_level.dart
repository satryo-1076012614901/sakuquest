/// The three resilience levels, in the order in which they unlock.
enum ResilienceLevel { incidentFund, consumerDebtFree, incomeLossFund }

/// Saved record of a level that has been reached. A reached level is never
/// taken away again; using its money only switches it to refill mode.
class LevelStatus {
  const LevelStatus({
    required this.level,
    required this.achievedAt,
    required this.isRefilling,
    required this.lastTarget,
  });

  final ResilienceLevel level;

  /// Stored in UTC.
  final DateTime achievedAt;
  final bool isRefilling;

  /// Target in rupiah at the last evaluation (0 for the debt level).
  final int lastTarget;
}

enum LevelState { locked, active, achieved, refilling }

/// Current state of one level, derived by `EvaluateLevelProgress`.
class LevelProgress {
  const LevelProgress({
    required this.level,
    required this.state,
    required this.saved,
    required this.target,
    required this.remaining,
  });

  final ResilienceLevel level;
  final LevelState state;

  /// Balance of the level envelopes. Always 0 for the debt level.
  final int saved;

  /// Null when it cannot be computed yet (no risk items, no profile).
  /// The debt level has the target 0: no consumer debt left.
  final int? target;

  /// Rupiah still to save, or for the debt level, still to pay off.
  final int remaining;

  bool get isAchieved =>
      state == LevelState.achieved || state == LevelState.refilling;
}
