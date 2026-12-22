import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sakuquest/data/repositories/envelope_repository.dart';
import 'package:sakuquest/data/repositories/transaction_repository.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/envelope_with_balance.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/use_cases/calculate_balances.dart';

/// ViewModel of the envelope list: CRUD for envelopes (US-03).
class EnvelopeListViewModel extends ChangeNotifier {
  EnvelopeListViewModel({
    required EnvelopeRepository envelopeRepository,
    required TransactionRepository transactionRepository,
    this._calculateBalances = const CalculateBalances(),
  })  : _envelopeRepository = envelopeRepository {
    _subscriptions.addAll(<StreamSubscription<Object?>>[
      envelopeRepository.watchAll().listen((items) {
        _envelopes = items;
        _recompute();
      }),
      transactionRepository.watchAll().listen((items) {
        _transactions = items;
        _recompute();
      }),
    ]);
  }

  final EnvelopeRepository _envelopeRepository;
  final CalculateBalances _calculateBalances;
  final List<StreamSubscription<Object?>> _subscriptions = [];

  List<Envelope> _envelopes = const [];
  List<Transaction> _transactions = const [];
  List<EnvelopeWithBalance> _items = const [];

  List<EnvelopeWithBalance> get envelopes => _items;

  Future<void> addEnvelope({required String name, required EnvelopeKind kind}) {
    return _envelopeRepository.add(
      Envelope(name: name, kind: kind, sortOrder: _envelopes.length),
    );
  }

  Future<void> updateEnvelope(Envelope envelope) {
    return _envelopeRepository.update(envelope);
  }

  /// An envelope without transactions is deleted. One with transactions is
  /// archived, so the history stays complete, but only when its balance is 0:
  /// otherwise money would disappear from view. Returns an error message, or
  /// null on success.
  Future<String?> deleteEnvelope(int id) async {
    final isUsed = _transactions
        .any((t) => t.fromEnvelopeId == id || t.toEnvelopeId == id);
    if (!isUsed) {
      await _envelopeRepository.delete(id);
      return null;
    }
    final item = _items.firstWhere((item) => item.envelope.id == id);
    if (item.balance != 0) {
      return 'Saldo pos harus Rp0 sebelum dihapus. Pindahkan atau kembalikan '
          'dahulu alokasinya.';
    }
    await _envelopeRepository.update(item.envelope.copyWith(isArchived: true));
    return null;
  }

  void _recompute() {
    final balances = _calculateBalances(_transactions);
    final active = _envelopes.where((e) => !e.isArchived).toList()
      ..sort(compareEnvelopes);
    _items = [
      for (final envelope in active)
        EnvelopeWithBalance(envelope: envelope, balance: balances.of(envelope.id)),
    ];
    notifyListeners();
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}
