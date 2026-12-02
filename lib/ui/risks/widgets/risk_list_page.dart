import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sakuquest/domain/models/risk_item.dart';
import 'package:sakuquest/ui/core/components/atoms/amount_text.dart';
import 'package:sakuquest/ui/core/components/molecules/confirm_dialog.dart';
import 'package:sakuquest/ui/core/components/molecules/empty_state.dart';
import 'package:sakuquest/ui/core/components/molecules/label_value_row.dart';
import 'package:sakuquest/ui/core/components/templates/list_page_template.dart';
import 'package:sakuquest/ui/risks/view_models/risk_list_view_model.dart';
import 'package:sakuquest/ui/risks/widgets/risk_form_dialog.dart';

/// View: risk list whose total is the Level 1 target (US-08).
class RiskListPage extends StatelessWidget {
  const RiskListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListPageTemplate(
      title: 'Daftar Risiko',
      addLabel: 'Tambah risiko',
      onAdd: () => _add(context),
      body: Consumer<RiskListViewModel>(
        builder: (context, vm, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: LabelValueRow(
                  label: 'Target Dana Insiden (Level 1)',
                  amount: vm.level1Target,
                ),
              ),
            ),
            if (vm.items.isEmpty)
              const EmptyState(
                message: 'Belum ada risiko. Contoh: ganti layar HP, servis motor, berobat.',
              )
            else
              for (final item in vm.items)
                Card(
                  child: ListTile(
                    title: Text(item.name),
                    onTap: () => _edit(context, item),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AmountText(item.estimatedCost),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Hapus',
                          onPressed: () => _delete(context, item),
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
    final vm = context.read<RiskListViewModel>();
    final result = await showDialog<RiskFormResult>(
      context: context,
      builder: (_) => const RiskFormDialog(),
    );
    if (result == null) return;
    await vm.addRisk(name: result.name, estimatedCost: result.estimatedCost);
  }

  Future<void> _edit(BuildContext context, RiskItem item) async {
    final vm = context.read<RiskListViewModel>();
    final result = await showDialog<RiskFormResult>(
      context: context,
      builder: (_) => RiskFormDialog(
        initialName: item.name,
        initialCost: item.estimatedCost,
      ),
    );
    if (result == null) return;
    await vm.updateRisk(
      item.copyWith(name: result.name, estimatedCost: result.estimatedCost),
    );
  }

  Future<void> _delete(BuildContext context, RiskItem item) async {
    final vm = context.read<RiskListViewModel>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus risiko?',
      message: 'Risiko "${item.name}" akan dihapus dan target Level 1 dihitung ulang.',
      confirmLabel: 'Hapus',
    );
    if (confirmed) await vm.deleteRisk(item.id);
  }
}
