/// Productive: housing, vehicles used for work, electronics used for work.
/// Everything else is consumer debt. The user labels each debt.
enum DebtCategory { consumer, productive }

class Debt {
  const Debt({
    this.id = 0,
    required this.name,
    required this.category,
    required this.remainingPrincipal,
    required this.monthlyInstallment,
    this.dueDate,
  });

  final int id;
  final String name;
  final DebtCategory category;

  /// Rupiah. Lowered by expenses that pay this debt; the user can also correct
  /// it by hand.
  final int remainingPrincipal;

  /// Rupiah per month. Productive installments are part of the Level 3 formula.
  final int monthlyInstallment;
  final DateTime? dueDate;

  Debt copyWith({
    int? id,
    String? name,
    DebtCategory? category,
    int? remainingPrincipal,
    int? monthlyInstallment,
    DateTime? dueDate,
  }) {
    return Debt(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      remainingPrincipal: remainingPrincipal ?? this.remainingPrincipal,
      monthlyInstallment: monthlyInstallment ?? this.monthlyInstallment,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}
