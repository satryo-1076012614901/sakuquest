import 'package:sakuquest/domain/models/transaction.dart';

/// Data entered in the transaction form, before it is validated and saved.
class TransactionDraft {
  const TransactionDraft({
    required this.type,
    required this.amount,
    this.fromEnvelopeId,
    this.toEnvelopeId,
    this.debtId,
    this.principalAmount,
    this.note,
  });

  final TransactionType type;
  final int amount;
  final int? fromEnvelopeId;
  final int? toEnvelopeId;

  /// The debt that an expense pays, and the part of the amount that lowers
  /// its principal. Both are null for any other transaction.
  final int? debtId;
  final int? principalAmount;
  final String? note;
}
