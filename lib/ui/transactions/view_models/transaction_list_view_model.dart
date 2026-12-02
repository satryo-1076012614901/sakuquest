import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sakuquest/data/repositories/envelope_repository.dart';
import 'package:sakuquest/data/repositories/transaction_repository.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/use_cases/calculate_balances.dart';
import 'package:sakuquest/domain/use_cases/validate_transfer.dart';
import 'package:sakuquest/ui/core/formatters/rupiah_formatter.dart';
import 'package:sakuquest/ui/transactions/view_models/transaction_draft.dart';

/// ViewModel of the transaction list: income, allocation, expense and
/// transfer (US-04, US-05, US-06).
class TransactionListViewModel extends ChangeNotifier {
  TransactionListViewModel({
    required EnvelopeRepository envelopeRepository,
    required TransactionRepository transactionRepository,
    this._calculateBalances = const CalculateBalances(),
    this._validateTransfer = const ValidateTransfer(),
  })  : _transactionRepository = transactionRepository {
    _subscriptions.addAll(<StreamSubscription<Object?>>[
      envelopeRepository.watchAll().listen((items) {
        _envelopes = items.where((e) => !e.isArchived).toList()
          ..sort(compareEnvelopes);
        notifyListeners();
      }),
      transactionRepository.watchAll().listen((items) {
        _transactions = items.toList()
          ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
        _balances = _calculateBalances(items);
        notifyListeners();
      }),
    ]);
  }

  final TransactionRepository _transactionRepository;
  final CalculateBalances _calculateBalances;
  final ValidateTransfer _validateTransfer;
  final List<StreamSubscription<Object?>> _subscriptions = [];

  List<Envelope> _envelopes = const [];
  List<Transaction> _transactions = const [];
  EnvelopeBalances _balances =
      const EnvelopeBalances(byEnvelope: {}, unallocated: 0);

  /// Newest first.
  List<Transaction> get transactions => _transactions;
  List<Envelope> get envelopes => _envelopes;
  int get unallocated => _balances.unallocated;

  int balanceOf(int envelopeId) => _balances.of(envelopeId);

  String envelopeName(int? id) {
    for (final envelope in _envelopes) {
      if (envelope.id == id) return envelope.name;
    }
    return '-';
  }

  /// For an expense larger than the envelope balance, returns the available
  /// balance so the View can warn the user. Such an expense is still allowed
  /// (decision Q-4); the envelope balance then becomes negative.
  int? insufficientBalanceFor(TransactionDraft draft) {
    final from = draft.fromEnvelopeId;
    if (draft.type != TransactionType.expense || from == null) return null;
    final balance = balanceOf(from);
    return draft.amount > balance ? balance : null;
  }

  /// Validates and saves. Returns an error message, or null on success.
  Future<String?> addTransaction(TransactionDraft draft) async {
    final error = _validate(draft);
    if (error != null) return error;
    await _transactionRepository.add(
      Transaction(
        type: draft.type,
        amount: draft.amount,
        fromEnvelopeId: draft.fromEnvelopeId,
        toEnvelopeId: draft.toEnvelopeId,
        note: draft.note,
        occurredAt: DateTime.now().toUtc(),
      ),
    );
    return null;
  }

  Future<void> updateTransaction(Transaction transaction) {
    return _transactionRepository.update(transaction);
  }

  Future<void> deleteTransaction(int id) => _transactionRepository.delete(id);

  String? _validate(TransactionDraft draft) {
    if (draft.amount <= 0) return 'Nominal harus lebih dari 0.';
    return switch (draft.type) {
      TransactionType.income => null,
      TransactionType.allocation =>
        draft.toEnvelopeId == null ? 'Pilih pos tujuan.' : null,
      TransactionType.expense =>
        draft.fromEnvelopeId == null ? 'Pilih pos asal.' : null,
      TransactionType.transfer => _validateTransferDraft(draft),
    };
  }

  String? _validateTransferDraft(TransactionDraft draft) {
    final from = draft.fromEnvelopeId;
    final to = draft.toEnvelopeId;
    if (from == null || to == null) return 'Pilih pos asal dan pos tujuan.';
    if (from == to) return 'Pos asal dan pos tujuan harus berbeda.';
    final check = _validateTransfer(fromBalance: balanceOf(from), amount: draft.amount);
    if (check.accepted) return null;
    return 'Saldo pos asal tidak cukup. Saldo tersedia: '
        '${formatRupiah(check.available)}.';
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}
