// Unit tests for the allocation limits, deallocation and debt payments in
// TransactionListViewModel, with the in-memory repositories.

import 'package:flutter_test/flutter_test.dart';
import 'package:sakuquest/app/dependencies.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/ui/envelopes/view_models/envelope_list_view_model.dart';
import 'package:sakuquest/ui/transactions/view_models/transaction_draft.dart';
import 'package:sakuquest/ui/transactions/view_models/transaction_list_view_model.dart';

void main() {
  late AppRepositories repositories;
  late TransactionListViewModel viewModel;
  late EnvelopeListViewModel envelopeViewModel;
  late int foodId;
  late int debtId;

  Future<String?> add(TransactionDraft draft) async {
    final error = await viewModel.addTransaction(draft);
    await pumpEventQueue();
    return error;
  }

  Future<int> remainingPrincipal() async =>
      (await repositories.debts.getAll()).single.remainingPrincipal;

  // Shared "Arrange": "Makan" holds Rp300.000 and Rp700.000 is unallocated.
  setUp(() async {
    repositories = AppRepositories.inMemory();
    foodId = (await repositories.envelopes
            .add(const Envelope(name: 'Makan', kind: EnvelopeKind.general)))
        .id;
    debtId = (await repositories.debts.add(
      const Debt(
        name: 'Paylater',
        category: DebtCategory.consumer,
        remainingPrincipal: 200000,
        monthlyInstallment: 100000,
      ),
    ))
        .id;
    viewModel = TransactionListViewModel(
      envelopeRepository: repositories.envelopes,
      transactionRepository: repositories.transactions,
      debtRepository: repositories.debts,
    );
    envelopeViewModel = EnvelopeListViewModel(
      envelopeRepository: repositories.envelopes,
      transactionRepository: repositories.transactions,
    );
    await pumpEventQueue();
    await add(const TransactionDraft(type: TransactionType.income, amount: 1000000));
    await add(
      TransactionDraft(
        type: TransactionType.allocation,
        amount: 300000,
        toEnvelopeId: foodId,
      ),
    );
  });

  tearDown(() {
    viewModel.dispose();
    envelopeViewModel.dispose();
  });

  group('allocation', () {
    test('is rejected above the unallocated amount', () async {
      // Act
      final error = await add(
        TransactionDraft(
          type: TransactionType.allocation,
          amount: 700001,
          toEnvelopeId: foodId,
        ),
      );

      // Assert
      expect(
        error,
        'Dana yang belum dialokasikan tidak cukup. Tersedia: Rp700.000.',
      );
      expect(viewModel.unallocated, 700000);
    });

    test('of exactly the unallocated amount is accepted', () async {
      // Act
      final error = await add(
        TransactionDraft(
          type: TransactionType.allocation,
          amount: 700000,
          toEnvelopeId: foodId,
        ),
      );

      // Assert
      expect(error, isNull);
      expect(viewModel.unallocated, 0);
    });
  });

  group('deallocation', () {
    TransactionDraft deallocate(int amount) => TransactionDraft(
          type: TransactionType.deallocation,
          amount: amount,
          fromEnvelopeId: foodId,
        );

    test('moves money back to the unallocated amount', () async {
      // Act
      final error = await add(deallocate(300000));

      // Assert
      expect(error, isNull);
      expect(viewModel.balanceOf(foodId), 0);
      expect(viewModel.unallocated, 1000000);
    });

    test('is rejected above the envelope balance', () async {
      // Act
      final error = await add(deallocate(300001));

      // Assert
      expect(error, 'Saldo pos asal tidak cukup. Saldo tersedia: Rp300.000.');
      expect(viewModel.balanceOf(foodId), 300000);
    });
  });

  group('debt payment', () {
    TransactionDraft pay({required int amount, required int? principal}) =>
        TransactionDraft(
          type: TransactionType.expense,
          amount: amount,
          fromEnvelopeId: foodId,
          debtId: debtId,
          principalAmount: principal,
        );

    test('only the principal part lowers the debt', () async {
      // Act: Rp100.000 paid, of which Rp20.000 is interest.
      final error = await add(pay(amount: 100000, principal: 80000));

      // Assert
      expect(error, isNull);
      expect(await remainingPrincipal(), 120000);
      expect(viewModel.balanceOf(foodId), 200000);
    });

    test('deleting the payment restores the principal', () async {
      // Arrange
      await add(pay(amount: 100000, principal: 80000));
      final payment = viewModel.transactions.firstWhere((t) => t.debtId == debtId);

      // Act
      final error = await viewModel.deleteTransaction(payment);

      // Assert
      expect(error, isNull);
      expect(await remainingPrincipal(), 200000);
    });

    test('is rejected when the principal is above the amount', () async {
      // Act
      final error = await add(pay(amount: 50000, principal: 50001));

      // Assert
      expect(error, 'Porsi pokok tidak boleh melebihi nominal.');
      expect(await remainingPrincipal(), 200000);
    });

    test('is rejected when the principal is above the remaining debt', () async {
      // Act
      final error = await add(pay(amount: 250000, principal: 200001));

      // Assert
      expect(error, 'Porsi pokok melebihi sisa pokok utang: Rp200.000.');
      expect(await remainingPrincipal(), 200000);
    });

    test('a debt that is paid off is no longer offered', () async {
      // Act
      await add(pay(amount: 200000, principal: 200000));

      // Assert
      expect(viewModel.payableDebts, isEmpty);
    });
  });

  group('removing an envelope', () {
    test('without transactions deletes it', () async {
      // Arrange
      final unused = await repositories.envelopes
          .add(const Envelope(name: 'Hobi', kind: EnvelopeKind.general));

      // Act
      final error = await envelopeViewModel.deleteEnvelope(unused.id);

      // Assert
      expect(error, isNull);
      final ids = (await repositories.envelopes.getAll()).map((e) => e.id);
      expect(ids, isNot(contains(unused.id)));
    });

    test('with a balance is rejected', () async {
      // Act
      final error = await envelopeViewModel.deleteEnvelope(foodId);

      // Assert
      expect(error, startsWith('Saldo pos harus Rp0'));
    });

    test('with history and a zero balance archives it and keeps the history',
        () async {
      // Arrange
      await add(
        TransactionDraft(
          type: TransactionType.expense,
          amount: 300000,
          fromEnvelopeId: foodId,
        ),
      );

      // Act
      final error = await envelopeViewModel.deleteEnvelope(foodId);
      await pumpEventQueue();

      // Assert: hidden from lists, but history keeps its name and is locked.
      expect(error, isNull);
      expect(viewModel.envelopes.map((e) => e.id), isNot(contains(foodId)));
      expect(viewModel.envelopeName(foodId), 'Makan');
      final expense =
          viewModel.transactions.firstWhere((t) => t.fromEnvelopeId == foodId);
      expect(await viewModel.deleteTransaction(expense), isNotNull);
      expect(viewModel.transactions, contains(expense));
    });
  });
}
