import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/ui/core/components/atoms/amount_text.dart';
import 'package:sakuquest/ui/core/components/molecules/confirm_dialog.dart';
import 'package:sakuquest/ui/core/components/molecules/empty_state.dart';
import 'package:sakuquest/ui/core/components/molecules/label_value_row.dart';
import 'package:sakuquest/ui/core/components/templates/list_page_template.dart';
import 'package:sakuquest/ui/core/formatters/rupiah_formatter.dart';
import 'package:sakuquest/ui/core/labels.dart';
import 'package:sakuquest/ui/debts/view_models/debt_list_view_model.dart';
import 'package:sakuquest/ui/debts/widgets/debt_form_dialog.dart';

/// View: debts labelled consumer or productive (US-09).
class DebtListPage extends StatelessWidget {
  const DebtListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListPageTemplate(
      title: 'Daftar Utang',
      addLabel: 'Tambah utang',
      onAdd: () => _add(context),
      body: Consumer<DebtListViewModel>(
        builder: (context, vm, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    LabelValueRow(
                      label: 'Sisa pokok utang konsumtif (Level 2)',
                      amount: vm.consumerDebtRemaining,
                    ),
                    LabelValueRow(
                      label: 'Cicilan produktif per bulan',
                      amount: vm.productiveMonthlyInstallments,
                    ),
                  ],
                ),
              ),
            ),
            if (vm.items.isEmpty)
              const EmptyState(message: 'Belum ada utang.')
            else
              for (final debt in vm.items)
                Card(
                  child: ListTile(
                    title: Text(debt.name),
                    subtitle: Text(
                      '${debtCategoryLabel(debt.category)} · cicilan '
                      '${formatRupiah(debt.monthlyInstallment)}/bulan',
                    ),
                    onTap: () => _edit(context, debt),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AmountText(debt.remainingPrincipal),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Hapus',
                          onPressed: () => _delete(context, debt),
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

  Future<void> _add(BuildContext context) async {
    final vm = context.read<DebtListViewModel>();
    final result = await showDialog<DebtFormResult>(
      context: context,
      builder: (_) => const DebtFormDialog(),
    );
    if (result == null) return;
    await vm.addDebt(
      name: result.name,
      category: result.category,
      remainingPrincipal: result.remainingPrincipal,
      monthlyInstallment: result.monthlyInstallment,
    );
  }

  Future<void> _edit(BuildContext context, Debt debt) async {
    final vm = context.read<DebtListViewModel>();
    final result = await showDialog<DebtFormResult>(
      context: context,
      builder: (_) => DebtFormDialog(initial: debt),
    );
    if (result == null) return;
    await vm.updateDebt(
      debt.copyWith(
        name: result.name,
        category: result.category,
        remainingPrincipal: result.remainingPrincipal,
        monthlyInstallment: result.monthlyInstallment,
      ),
    );
  }

  Future<void> _delete(BuildContext context, Debt debt) async {
    final vm = context.read<DebtListViewModel>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus utang?',
      message: 'Utang "${debt.name}" akan dihapus.',
      confirmLabel: 'Hapus',
    );
    if (confirmed) await vm.deleteDebt(debt.id);
  }
}
