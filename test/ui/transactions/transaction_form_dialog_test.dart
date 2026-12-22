// Widget tests for TransactionFormDialog, the form used to record a
// transaction.
//
// What is tested:
// - Validation messages appear after tapping "Simpan" on an empty form.
// - The envelope fields change with the selected transaction type
//   (income needs no envelope, transfer needs a source and a target).
// - A valid form closes the dialog and returns a TransactionDraft.
//
// The dialog only receives a list of envelopes and returns a draft, so it is
// pumped inside a plain MaterialApp without repositories or ViewModels.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/ui/transactions/view_models/transaction_draft.dart';
import 'package:sakuquest/ui/transactions/widgets/transaction_form_dialog.dart';

const envelopes = [
  Envelope(id: 1, name: 'Makan', kind: EnvelopeKind.general),
  Envelope(id: 2, name: 'Transport', kind: EnvelopeKind.general),
];

/// Opens the dialog from a button and keeps the value it returns.
class DialogHost {
  DialogHost({this.debts = const []});

  final List<Debt> debts;
  TransactionDraft? result;
  bool closed = false;

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showDialog<TransactionDraft>(
                  context: context,
                  builder: (_) => TransactionFormDialog(envelopes: envelopes, debts: debts),
                );
                closed = true;
              },
              child: const Text('Buka form'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka form'));
    await tester.pumpAndSettle();
  }
}

/// Opens a dropdown that currently shows [current] and picks [option].
Future<void> selectFromDropdown(
  WidgetTester tester,
  Finder current,
  String option,
) async {
  await tester.tap(current);
  await tester.pumpAndSettle();
  // The open menu draws its own copy of every item; the last one is tappable.
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

void main() {
  group('TransactionFormDialog', () {
    testWidgets('shows validation messages when an empty form is submitted',
        (tester) async {
      // Arrange: the default type is "Pengeluaran", which needs an amount
      // and a source envelope.
      final host = DialogHost();
      await host.open(tester);
      expect(find.text('Wajib diisi'), findsNothing);

      // Act
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Wajib diisi'), findsOneWidget);
      expect(find.text('Wajib dipilih'), findsOneWidget);
      expect(find.text('Catat transaksi'), findsOneWidget);
      expect(host.closed, isFalse);
    });

    testWidgets('hides the envelope fields when the type is income',
        (tester) async {
      // Arrange
      final host = DialogHost();
      await host.open(tester);
      expect(find.text('Dari pos'), findsOneWidget);

      // Act
      await selectFromDropdown(tester, find.text('Pengeluaran'), 'Pemasukan');

      // Assert
      expect(find.text('Dari pos'), findsNothing);
      expect(find.text('Ke pos'), findsNothing);
    });

    testWidgets('shows both envelope fields when the type is transfer',
        (tester) async {
      // Arrange
      final host = DialogHost();
      await host.open(tester);
      expect(find.text('Ke pos'), findsNothing);

      // Act
      await selectFromDropdown(tester, find.text('Pengeluaran'), 'Pemindahan');

      // Assert
      expect(find.text('Dari pos'), findsOneWidget);
      expect(find.text('Ke pos'), findsOneWidget);
    });

    testWidgets('fills in the principal of a debt payment and lets it be lowered',
        (tester) async {
      // Arrange
      final host = DialogHost(
        debts: const [
          Debt(
            id: 7,
            name: 'Paylater',
            category: DebtCategory.consumer,
            remainingPrincipal: 500000,
            monthlyInstallment: 100000,
          ),
        ],
      );
      await host.open(tester);
      await tester.enterText(find.widgetWithText(TextFormField, 'Nominal'), '100000');
      await selectFromDropdown(tester, find.byKey(const ValueKey('from')), 'Makan');
      await selectFromDropdown(tester, find.byKey(const ValueKey('debt')), 'Paylater');
      final principal = find.widgetWithText(TextFormField, 'Porsi pokok');
      expect(
        find.descendant(of: principal, matching: find.text('100000')),
        findsOneWidget,
      );

      // Act
      await tester.enterText(principal, '80000');
      await tester.ensureVisible(find.text('Simpan'));
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      // Assert
      final draft = host.result!;
      expect(draft.debtId, 7);
      expect(draft.amount, 100000);
      expect(draft.principalAmount, 80000);
    });

    testWidgets('returns a draft with the entered values when the form is valid',
        (tester) async {
      // Arrange
      final host = DialogHost();
      await host.open(tester);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nominal'),
        '25000',
      );
      await selectFromDropdown(tester, find.byKey(const ValueKey('from')), 'Makan');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Catatan (opsional)'),
        '  Makan siang  ',
      );

      // Act
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      // Assert: the dialog is closed and the draft matches the input.
      expect(find.text('Catat transaksi'), findsNothing);
      final draft = host.result!;
      expect(draft.type, TransactionType.expense);
      expect(draft.amount, 25000);
      expect(draft.fromEnvelopeId, 1);
      expect(draft.toEnvelopeId, isNull);
      expect(draft.note, 'Makan siang');
    });
  });
}
