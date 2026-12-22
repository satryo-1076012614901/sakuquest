// Unit tests for TransactionListViewModel: validating and saving a
// transaction draft (income, allocation, expense, transfer between envelopes).
//
// Why this is a good isolated unit:
// - The ViewModel only depends on two repository interfaces, which are
//   replaced below by small hand-written fakes. No database, platform channel
//   or widget is involved.
// - The logic has clear inputs (a TransactionDraft and the existing
//   transactions) and clear outputs (an error message or null, the saved
//   transaction and the derived envelope balances).
// - It contains several branches worth checking: one per transaction type,
//   plus the transfer rules (both envelopes chosen, different envelopes,
//   enough balance in the source envelope).

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sakuquest/data/repositories/envelope_repository.dart';
import 'package:sakuquest/data/repositories/in_memory_repositories.dart';
import 'package:sakuquest/data/repositories/transaction_repository.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/ui/transactions/view_models/transaction_draft.dart';
import 'package:sakuquest/ui/transactions/view_models/transaction_list_view_model.dart';

// ---------------------------------------------------------------------------
// Test doubles
// ---------------------------------------------------------------------------

/// Envelope repository that always returns the same fixed list.
class FakeEnvelopeRepository implements EnvelopeRepository {
  FakeEnvelopeRepository(this._envelopes);

  final List<Envelope> _envelopes;

  @override
  Stream<List<Envelope>> watchAll() => Stream.value(_envelopes);

  @override
  Future<List<Envelope>> getAll() async => _envelopes;

  @override
  Future<Envelope> add(Envelope item) => throw UnimplementedError();

  @override
  Future<void> update(Envelope item) => throw UnimplementedError();

  @override
  Future<void> delete(int id) => throw UnimplementedError();
}

/// Transaction repository that keeps transactions in a list, records every
/// added transaction in [added] and emits the new list after each change,
/// like the real repository contract.
class FakeTransactionRepository implements TransactionRepository {
  FakeTransactionRepository([List<Transaction> initial = const []])
      : _items = [...initial];

  final List<Transaction> _items;
  final List<Transaction> added = [];
  final _changes = StreamController<List<Transaction>>.broadcast();

  @override
  Stream<List<Transaction>> watchAll() async* {
    yield List.unmodifiable(_items);
    yield* _changes.stream;
  }

  @override
  Future<List<Transaction>> getAll() async => List.unmodifiable(_items);

  @override
  Future<Transaction> add(Transaction item) async {
    final saved = item.copyWith(id: _items.length + 1);
    _items.add(saved);
    added.add(saved);
    _changes.add(List.unmodifiable(_items));
    return saved;
  }

  @override
  Future<void> update(Transaction item) => throw UnimplementedError();

  @override
  Future<void> delete(int id) => throw UnimplementedError();
}

// ---------------------------------------------------------------------------
// Test data and helpers
// ---------------------------------------------------------------------------

const foodEnvelopeId = 1;
const transportEnvelopeId = 2;

const envelopes = [
  Envelope(id: foodEnvelopeId, name: 'Makan', kind: EnvelopeKind.general),
  Envelope(id: transportEnvelopeId, name: 'Transport', kind: EnvelopeKind.general),
];

/// Existing history: income Rp1.000.000, Rp300.000 allocated to "Makan".
/// Result: "Makan" = Rp300.000, "Transport" = Rp0, unallocated = Rp700.000.
final initialTransactions = [
  Transaction(
    id: 1,
    type: TransactionType.income,
    amount: 1000000,
    occurredAt: DateTime.utc(2026, 12, 1),
  ),
  Transaction(
    id: 2,
    type: TransactionType.allocation,
    amount: 300000,
    toEnvelopeId: foodEnvelopeId,
    occurredAt: DateTime.utc(2026, 12, 1),
  ),
];

/// Lets the repository streams deliver their events to the ViewModel.
Future<void> flushStreams() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeTransactionRepository transactionRepository;
  late TransactionListViewModel viewModel;

  // Every test starts from the same known state (shared part of "Arrange").
  setUp(() async {
    transactionRepository = FakeTransactionRepository(initialTransactions);
    viewModel = TransactionListViewModel(
      envelopeRepository: FakeEnvelopeRepository(envelopes),
      transactionRepository: transactionRepository,
      debtRepository: InMemoryDebtRepository(),
    );
    await flushStreams();
  });

  tearDown(() => viewModel.dispose());

  group('addTransaction: invalid drafts are rejected and not saved', () {
    test('rejects an amount of 0', () async {
      // Arrange
      const draft = TransactionDraft(type: TransactionType.income, amount: 0);

      // Act
      final error = await viewModel.addTransaction(draft);

      // Assert
      expect(error, 'Nominal harus lebih dari 0.');
      expect(transactionRepository.added, isEmpty);
    });

    test('rejects an allocation without a target envelope', () async {
      // Arrange
      const draft = TransactionDraft(type: TransactionType.allocation, amount: 50000);

      // Act
      final error = await viewModel.addTransaction(draft);

      // Assert
      expect(error, 'Pilih pos tujuan.');
      expect(transactionRepository.added, isEmpty);
    });

    test('rejects an expense without a source envelope', () async {
      // Arrange
      const draft = TransactionDraft(type: TransactionType.expense, amount: 25000);

      // Act
      final error = await viewModel.addTransaction(draft);

      // Assert
      expect(error, 'Pilih pos asal.');
      expect(transactionRepository.added, isEmpty);
    });

    test('rejects a transfer without a target envelope', () async {
      // Arrange
      const draft = TransactionDraft(
        type: TransactionType.transfer,
        amount: 50000,
        fromEnvelopeId: foodEnvelopeId,
      );

      // Act
      final error = await viewModel.addTransaction(draft);

      // Assert
      expect(error, 'Pilih pos asal dan pos tujuan.');
      expect(transactionRepository.added, isEmpty);
    });

    test('rejects a transfer to the same envelope', () async {
      // Arrange
      const draft = TransactionDraft(
        type: TransactionType.transfer,
        amount: 50000,
        fromEnvelopeId: foodEnvelopeId,
        toEnvelopeId: foodEnvelopeId,
      );

      // Act
      final error = await viewModel.addTransaction(draft);

      // Assert
      expect(error, 'Pos asal dan pos tujuan harus berbeda.');
      expect(transactionRepository.added, isEmpty);
    });

    test('rejects a transfer above the source balance and shows the available amount',
        () async {
      // Arrange: "Makan" only holds Rp300.000.
      const draft = TransactionDraft(
        type: TransactionType.transfer,
        amount: 300001,
        fromEnvelopeId: foodEnvelopeId,
        toEnvelopeId: transportEnvelopeId,
      );

      // Act
      final error = await viewModel.addTransaction(draft);

      // Assert
      expect(error, 'Saldo pos asal tidak cukup. Saldo tersedia: Rp300.000.');
      expect(transactionRepository.added, isEmpty);
      expect(viewModel.balanceOf(foodEnvelopeId), 300000);
    });
  });

  group('addTransaction: valid drafts are saved and balances are updated', () {
    test('accepts a transfer of exactly the source balance', () async {
      // Arrange: boundary value, the whole Rp300.000 of "Makan" is moved.
      const draft = TransactionDraft(
        type: TransactionType.transfer,
        amount: 300000,
        fromEnvelopeId: foodEnvelopeId,
        toEnvelopeId: transportEnvelopeId,
      );

      // Act
      final error = await viewModel.addTransaction(draft);
      await flushStreams();

      // Assert
      expect(error, isNull);
      expect(transactionRepository.added, hasLength(1));
      expect(viewModel.balanceOf(foodEnvelopeId), 0);
      expect(viewModel.balanceOf(transportEnvelopeId), 300000);
      expect(viewModel.unallocated, 700000);
    });

    test('saves an income with its note and adds it to the unallocated amount',
        () async {
      // Arrange
      const draft = TransactionDraft(
        type: TransactionType.income,
        amount: 500000,
        note: 'Gaji',
      );

      // Act
      final error = await viewModel.addTransaction(draft);
      await flushStreams();

      // Assert
      expect(error, isNull);
      final saved = transactionRepository.added.single;
      expect(saved.type, TransactionType.income);
      expect(saved.amount, 500000);
      expect(saved.note, 'Gaji');
      expect(saved.occurredAt.isUtc, isTrue);
      expect(viewModel.unallocated, 1200000);
    });
  });

  group('insufficientBalanceFor: warning before an expense', () {
    test('returns the available balance when the expense is larger', () {
      // Arrange
      const draft = TransactionDraft(
        type: TransactionType.expense,
        amount: 350000,
        fromEnvelopeId: foodEnvelopeId,
      );

      // Act
      final available = viewModel.insufficientBalanceFor(draft);

      // Assert
      expect(available, 300000);
    });

    test('returns null when the expense equals the balance', () {
      // Arrange
      const draft = TransactionDraft(
        type: TransactionType.expense,
        amount: 300000,
        fromEnvelopeId: foodEnvelopeId,
      );

      // Act
      final available = viewModel.insufficientBalanceFor(draft);

      // Assert
      expect(available, isNull);
    });

    test('returns null for a transaction that is not an expense', () {
      // Arrange: transfers are checked by addTransaction instead.
      const draft = TransactionDraft(
        type: TransactionType.transfer,
        amount: 999999,
        fromEnvelopeId: foodEnvelopeId,
        toEnvelopeId: transportEnvelopeId,
      );

      // Act
      final available = viewModel.insufficientBalanceFor(draft);

      // Assert
      expect(available, isNull);
    });
  });
}
