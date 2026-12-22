import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sakuquest/data/repositories/debt_repository.dart';
import 'package:sakuquest/data/repositories/envelope_repository.dart';
import 'package:sakuquest/data/repositories/transaction_repository.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/use_cases/calculate_balances.dart';
import 'package:sakuquest/domain/use_cases/validate_transfer.dart';
import 'package:sakuquest/ui/core/formatters/rupiah_formatter.dart';
import 'package:sakuquest/ui/transactions/view_models/transaction_draft.dart';

/// ViewModel of the transaction list: income, allocation, expense, transfer,
/// deallocation and debt payments (US-04, US-05, US-06, US-09).
class TransactionListViewModel extends ChangeNotifier {
  TransactionListViewModel({
    required EnvelopeRepository envelopeRepository,
    required TransactionRepository transactionRepository,
    required DebtRepository debtRepository,
    this._calculateBalances = const CalculateBalances(),
    this._validateTransfer = const ValidateTransfer(),
  })  : _transactionRepository = transactionRepository {
    _subscriptions.addAll(<StreamSubscription<Object?>>[
      envelopeRepository.watchAll().listen((items) {
        _allEnvelopes = items;
        _envelopes = items.where((e) => !e.isArchived).toList()
          ..sort(compareEnvelopes);
        notifyListeners();
      }),
      debtRepository.watchAll().listen((items) {
        _debts = items;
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

  List<Envelope> _allEnvelopes = const [];
  List<Envelope> _envelopes = const [];
  List<Debt> _debts = const [];
  List<Transaction> _transactions = const [];
  EnvelopeBalances _balances =
      const EnvelopeBalances(byEnvelope: {}, unallocated: 0);

  /// Newest first.
  List<Transaction> get transactions => _transactions;

  /// Envelopes that can be used for a new transaction (not archived).
  List<Envelope> get envelopes => _envelopes;

  /// Debts that still have principal to pay.
  List<Debt> get payableDebts =>
      _debts.where((debt) => debt.remainingPrincipal > 0).toList();

  int get unallocated => _balances.unallocated;

  int balanceOf(int envelopeId) => _balances.of(envelopeId);

  /// Includes archived envelopes, because old transactions still show them.
  String envelopeName(int? id) {
    for (final envelope in _allEnvelopes) {
      if (envelope.id == id) return envelope.name;
    }
    return '-';
  }

  /// Null when the debt has been deleted.
  String? debtName(int? id) => _debtById(id)?.name;

  Debt? _debtById(int? id) {
    for (final debt in _debts) {
      if (debt.id == id) return debt;
    }
    return null;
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
        debtId: draft.debtId,
        principalAmount: draft.principalAmount,
        note: draft.note,
        occurredAt: DateTime.now().toUtc(),
      ),
    );
    return null;
  }

  Future<void> updateTransaction(Transaction transaction) {
    return _transactionRepository.update(transaction);
  }

  /// Returns an error message, or null on success. Transactions of an archived
  /// envelope are kept, because deleting one would give the hidden envelope a
  /// balance again.
  Future<String?> deleteTransaction(Transaction transaction) async {
    final usesArchived = _allEnvelopes.any(
      (e) =>
          e.isArchived &&
          (e.id == transaction.fromEnvelopeId || e.id == transaction.toEnvelopeId),
    );
    if (usesArchived) {
      return 'Transaksi ini memakai pos yang sudah dihapus dari daftar, '
          'sehingga tidak dapat dihapus.';
    }
    await _transactionRepository.delete(transaction.id);
    return null;
  }

  String? _validate(TransactionDraft draft) {
    if (draft.amount <= 0) return 'Nominal harus lebih dari 0.';
    return switch (draft.type) {
      TransactionType.income => null,
      TransactionType.allocation => _validateAllocation(draft),
      TransactionType.expense => _validateExpense(draft),
      TransactionType.transfer => _validateTransferDraft(draft),
      TransactionType.deallocation => _validateDeallocation(draft),
    };
  }

  String? _validateAllocation(TransactionDraft draft) {
    if (draft.toEnvelopeId == null) return 'Pilih pos tujuan.';
    if (draft.amount <= unallocated) return null;
    return 'Dana yang belum dialokasikan tidak cukup. Tersedia: '
        '${formatRupiah(unallocated)}.';
  }

  String? _validateDeallocation(TransactionDraft draft) {
    final from = draft.fromEnvelopeId;
    if (from == null) return 'Pilih pos asal.';
    if (draft.amount <= balanceOf(from)) return null;
    return 'Saldo pos asal tidak cukup. Saldo tersedia: '
        '${formatRupiah(balanceOf(from))}.';
  }

  String? _validateExpense(TransactionDraft draft) {
    if (draft.fromEnvelopeId == null) return 'Pilih pos asal.';
    if (draft.debtId == null) return null;
    final debt = _debtById(draft.debtId);
    if (debt == null) return 'Utang tidak ditemukan.';
    final principal = draft.principalAmount;
    if (principal == null || principal < 0) return 'Isi porsi pokok.';
    if (principal > draft.amount) {
      return 'Porsi pokok tidak boleh melebihi nominal.';
    }
    if (principal > debt.remainingPrincipal) {
      return 'Porsi pokok melebihi sisa pokok utang: '
          '${formatRupiah(debt.remainingPrincipal)}.';
    }
    return null;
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
