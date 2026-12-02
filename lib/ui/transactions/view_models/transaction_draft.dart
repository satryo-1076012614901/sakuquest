import 'package:sakuquest/domain/models/transaction.dart';

/// Data entered in the transaction form, before it is validated and saved.
class TransactionDraft {
  const TransactionDraft({
    required this.type,
    required this.amount,
    this.fromEnvelopeId,
    this.toEnvelopeId,
    this.note,
  });

  final TransactionType type;
  final int amount;
  final int? fromEnvelopeId;
  final int? toEnvelopeId;
  final String? note;
}
