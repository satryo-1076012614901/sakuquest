import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/ui/core/components/atoms/amount_text.dart';
import 'package:sakuquest/ui/core/components/molecules/confirm_dialog.dart';
import 'package:sakuquest/ui/core/components/molecules/empty_state.dart';
import 'package:sakuquest/ui/core/components/molecules/label_value_row.dart';
import 'package:sakuquest/ui/core/components/templates/list_page_template.dart';
import 'package:sakuquest/ui/core/formatters/date_formatter.dart';
import 'package:sakuquest/ui/core/formatters/rupiah_formatter.dart';
import 'package:sakuquest/ui/core/labels.dart';
import 'package:sakuquest/ui/transactions/view_models/transaction_draft.dart';
import 'package:sakuquest/ui/transactions/view_models/transaction_list_view_model.dart';
import 'package:sakuquest/ui/transactions/widgets/transaction_form_dialog.dart';

/// View: record and delete transactions (US-04, US-05, US-06).
class TransactionListPage extends StatelessWidget {
  const TransactionListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListPageTemplate(
      title: 'Transaksi',
      addLabel: 'Catat',
      onAdd: () => _add(context),
      body: Consumer<TransactionListViewModel>(
        builder: (context, vm, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: LabelValueRow(label: 'Belum dialokasikan', amount: vm.unallocated),
              ),
            ),
            if (vm.transactions.isEmpty)
              const EmptyState(message: 'Belum ada transaksi.')
            else
              for (final transaction in vm.transactions)
                Card(
                  child: ListTile(
                    leading: Icon(transactionTypeIcon(transaction.type)),
                    title: Text(transactionTypeLabel(transaction.type)),
                    subtitle: Text(_describe(vm, transaction)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AmountText(
                          transaction.type == TransactionType.expense
                              ? -transaction.amount
                              : transaction.amount,
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Hapus',
                          onPressed: () => _delete(context, transaction),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  String _describe(TransactionListViewModel vm, Transaction transaction) {
    final parts = <String>[
      if (transaction.fromEnvelopeId != null)
        'Dari ${vm.envelopeName(transaction.fromEnvelopeId)}',
      if (transaction.toEnvelopeId != null)
        'Ke ${vm.envelopeName(transaction.toEnvelopeId)}',
      if (vm.debtName(transaction.debtId) case final name?)
        'Bayar $name (pokok ${formatRupiah(transaction.principalAmount ?? 0)})',
      if (transaction.note != null) transaction.note!,
      formatDateTime(transaction.occurredAt.toLocal()),
    ];
    return parts.join(' · ');
  }

  Future<void> _add(BuildContext context) async {
    final vm = context.read<TransactionListViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final draft = await showDialog<TransactionDraft>(
      context: context,
      builder: (_) => TransactionFormDialog(
        envelopes: vm.envelopes,
        debts: vm.payableDebts,
      ),
    );
    if (draft == null || !context.mounted) return;

    // Decision Q-4: an expense larger than the balance is allowed after a warning.
    final available = vm.insufficientBalanceFor(draft);
    if (available != null) {
      final proceed = await showConfirmDialog(
        context,
        title: 'Saldo pos tidak cukup',
        message: 'Sisa jatah pos ini ${formatRupiah(available)}, sedangkan '
            'pengeluaran ${formatRupiah(draft.amount)}. Saldo pos akan menjadi '
            'negatif. Tetap simpan?',
        confirmLabel: 'Tetap simpan',
      );
      if (!proceed) return;
    }

    final error = await vm.addTransaction(draft);
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _delete(BuildContext context, Transaction transaction) async {
    final vm = context.read<TransactionListViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus transaksi?',
      message: transaction.debtId == null
          ? 'Saldo pos akan dihitung ulang tanpa transaksi ini.'
          : 'Saldo pos dan sisa pokok utang akan dihitung ulang tanpa '
              'transaksi ini.',
      confirmLabel: 'Hapus',
    );
    if (!confirmed) return;
    final error = await vm.deleteTransaction(transaction);
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }
}
