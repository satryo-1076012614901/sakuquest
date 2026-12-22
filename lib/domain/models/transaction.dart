/// income: adds to "unallocated".
/// allocation: moves money from "unallocated" into one envelope.
/// expense: spends money from one envelope.
/// transfer: moves money between two envelopes (reallocation).
/// deallocation: moves money from one envelope back to "unallocated".
enum TransactionType { income, allocation, expense, transfer, deallocation }

/// Where the transaction came from. Only [manual] is used in the MVP so far.
enum InputSource { manual, ruleParser, llm, ocr }

/// A money movement. [amount] is always a positive integer in rupiah;
/// the direction is defined by [type], never by the sign of the amount.
class Transaction {
  const Transaction({
    this.id = 0,
    required this.type,
    required this.amount,
    this.fromEnvelopeId,
    this.toEnvelopeId,
    this.debtId,
    this.principalAmount,
    this.note,
    required this.occurredAt,
    this.inputSource = InputSource.manual,
  }) : assert(amount > 0, 'amount must be a positive rupiah integer');

  final int id;
  final TransactionType type;
  final int amount;
  final int? fromEnvelopeId;
  final int? toEnvelopeId;

  /// Only for an expense that pays a debt.
  final int? debtId;

  /// Part of [amount] that lowers the debt's remaining principal. The rest is
  /// interest or fees.
  final int? principalAmount;
  final String? note;

  /// Stored in UTC.
  final DateTime occurredAt;
  final InputSource inputSource;

  Transaction copyWith({
    int? id,
    TransactionType? type,
    int? amount,
    int? fromEnvelopeId,
    int? toEnvelopeId,
    int? debtId,
    int? principalAmount,
    String? note,
    DateTime? occurredAt,
    InputSource? inputSource,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      fromEnvelopeId: fromEnvelopeId ?? this.fromEnvelopeId,
      toEnvelopeId: toEnvelopeId ?? this.toEnvelopeId,
      debtId: debtId ?? this.debtId,
      principalAmount: principalAmount ?? this.principalAmount,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      inputSource: inputSource ?? this.inputSource,
    );
  }
}
