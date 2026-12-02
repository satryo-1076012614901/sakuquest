/// Kinds of envelopes. Level envelopes hold the savings of a resilience level.
enum EnvelopeKind { general, incidentFund, consumerDebt, incomeLossFund }

/// A virtual budget envelope ("pos anggaran").
///
/// The balance is never stored on the envelope. It is always derived from
/// transactions (see `CalculateBalances`), so there is a single source of truth.
class Envelope {
  const Envelope({
    this.id = 0,
    required this.name,
    required this.kind,
    this.sortOrder = 0,
    this.isArchived = false,
  });

  /// 0 means "not saved yet"; the repository assigns the real id.
  final int id;
  final String name;
  final EnvelopeKind kind;
  final int sortOrder;
  final bool isArchived;

  Envelope copyWith({
    int? id,
    String? name,
    EnvelopeKind? kind,
    int? sortOrder,
    bool? isArchived,
  }) {
    return Envelope(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}

/// Orders envelopes by [Envelope.sortOrder], then by name.
int compareEnvelopes(Envelope a, Envelope b) {
  final byOrder = a.sortOrder.compareTo(b.sortOrder);
  return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
}
