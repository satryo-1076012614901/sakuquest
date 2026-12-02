/// An incident the user wants to be ready for (e.g. phone screen repair).
/// The sum of all estimated costs is the Level 1 (incident fund) target.
class RiskItem {
  const RiskItem({this.id = 0, required this.name, required this.estimatedCost});

  final int id;
  final String name;

  /// Rupiah, integer.
  final int estimatedCost;

  RiskItem copyWith({int? id, String? name, int? estimatedCost}) {
    return RiskItem(
      id: id ?? this.id,
      name: name ?? this.name,
      estimatedCost: estimatedCost ?? this.estimatedCost,
    );
  }
}
