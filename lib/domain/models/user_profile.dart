/// Profile conditions from the OJK emergency-fund guideline.
/// A user may match more than one condition (decision Q-2: the largest
/// lower bound of the coverage months wins).
enum ProfileCondition { singleFixedIncome, hasDependents, freelancer, student }

enum Gender { male, female }

/// One profile per installation.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.birthDate,
    this.gender,
    this.photoPath,
    required this.conditions,
    required this.essentialMonthlyExpense,
    required this.coverageMonths,
  });

  final String name;

  /// Calendar date only; the age is derived from it (see `CalculateAge`).
  final DateTime birthDate;
  /// Optional.
  final Gender? gender;

  /// Path of the picked photo on the device, or null (photo is optional).
  final String? photoPath;

  final Set<ProfileCondition> conditions;

  /// P in the Level 3 formula, rupiah per month.
  final int essentialMonthlyExpense;

  /// N in the Level 3 formula ("jumlah bulan bertahan").
  final int coverageMonths;
}
