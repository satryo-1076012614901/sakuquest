import 'package:sakuquest/domain/models/user_profile.dart';
import 'package:sakuquest/domain/use_cases/minimum_coverage_months.dart';

/// Result of [SuggestCoverageMonths].
class CoverageSuggestion {
  const CoverageSuggestion({required this.minimum, required this.ageBonus});

  /// OJK lower bound for the profile conditions. Values below it are rejected.
  final int minimum;

  /// Extra months because finding a replacement job gets harder with age.
  final int ageBonus;

  int get suggested => minimum + ageBonus;
}

/// Suggested "jumlah bulan bertahan" = OJK minimum + age bonus.
///
/// Age bonus (developer decision, no external source yet): above 25 years,
/// +2 months for every full 5 years. 25-29 -> 0, 30-34 -> 2, 35-39 -> 4, ...
class SuggestCoverageMonths {
  const SuggestCoverageMonths({
    this.minimumCoverageMonths = const MinimumCoverageMonths(),
  });

  static const int ageBonusStartAge = 25;
  static const int ageBonusStepYears = 5;
  static const int ageBonusMonthsPerStep = 2;

  final MinimumCoverageMonths minimumCoverageMonths;

  int ageBonus(int age) {
    if (age <= ageBonusStartAge) return 0;
    return ((age - ageBonusStartAge) ~/ ageBonusStepYears) * ageBonusMonthsPerStep;
  }

  /// Null when no condition is selected. A missing age gives no bonus.
  CoverageSuggestion? call({required Set<ProfileCondition> conditions, int? age}) {
    final minimum = minimumCoverageMonths(conditions);
    if (minimum == null) return null;
    return CoverageSuggestion(
      minimum: minimum,
      ageBonus: age == null ? 0 : ageBonus(age),
    );
  }
}
