import 'dart:math' as math;

import 'package:sakuquest/domain/models/user_profile.dart';

/// Lower bound of N (months) per profile condition, from the OJK guideline.
const Map<ProfileCondition, int> coverageMonthsLowerBound = {
  ProfileCondition.singleFixedIncome: 3,
  ProfileCondition.hasDependents: 6,
  ProfileCondition.freelancer: 6,
  ProfileCondition.student: 1,
};

/// Initial and minimum N for a profile. When several conditions apply,
/// the largest lower bound wins (decision Q-2). Returns null when no
/// condition is selected.
class MinimumCoverageMonths {
  const MinimumCoverageMonths();

  int? call(Set<ProfileCondition> conditions) {
    if (conditions.isEmpty) return null;
    return conditions.map((c) => coverageMonthsLowerBound[c]!).reduce(math.max);
  }
}
