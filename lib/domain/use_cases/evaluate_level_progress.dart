import 'dart:math' as math;

import 'package:sakuquest/domain/models/resilience_level.dart';

/// Decides the state of every level (US-10, US-11).
///
/// - Levels unlock in order; several can be reached in one evaluation.
/// - A level in [call]'s `achieved` set never becomes unachieved. When its
///   condition is no longer met, it is in refill mode instead.
/// - Without risk items the Level 1 target is unknown, so it is not reached.
/// - Without consumer debt Level 2 is reached as soon as it unlocks.
class EvaluateLevelProgress {
  const EvaluateLevelProgress();

  List<LevelProgress> call({
    required Set<ResilienceLevel> achieved,
    required int incidentFundBalance,
    required int incidentFundTarget,
    required int consumerDebtRemaining,
    required int incomeLossFundBalance,
    required int? incomeLossFundTarget,
  }) {
    final result = <LevelProgress>[];
    var isUnlocked = true;

    void evaluate(ResilienceLevel level, int saved, int? target, int remaining) {
      final isMet = target != null && remaining == 0;
      final LevelState state;
      if (achieved.contains(level)) {
        state = remaining == 0 ? LevelState.achieved : LevelState.refilling;
      } else if (!isUnlocked) {
        state = LevelState.locked;
      } else {
        state = isMet ? LevelState.achieved : LevelState.active;
      }
      final progress = LevelProgress(
        level: level,
        state: state,
        saved: saved,
        target: target,
        remaining: remaining,
      );
      result.add(progress);
      isUnlocked = progress.isAchieved;
    }

    void evaluateFund(ResilienceLevel level, int saved, int? target) {
      // A target of 0 means there is nothing to base the target on yet.
      final known = target == null || target <= 0 ? null : target;
      evaluate(level, saved, known, known == null ? 0 : math.max(0, known - saved));
    }

    evaluateFund(
      ResilienceLevel.incidentFund,
      incidentFundBalance,
      incidentFundTarget,
    );
    evaluate(ResilienceLevel.consumerDebtFree, 0, 0, consumerDebtRemaining);
    evaluateFund(
      ResilienceLevel.incomeLossFund,
      incomeLossFundBalance,
      incomeLossFundTarget,
    );
    return result;
  }
}
