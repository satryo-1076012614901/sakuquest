import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/ui/core/components/molecules/confirm_dialog.dart';
import 'package:sakuquest/ui/core/components/molecules/empty_state.dart';
import 'package:sakuquest/ui/core/components/organisms/envelope_card.dart';
import 'package:sakuquest/ui/core/components/templates/list_page_template.dart';
import 'package:sakuquest/ui/core/labels.dart';
import 'package:sakuquest/ui/envelopes/view_models/envelope_list_view_model.dart';
import 'package:sakuquest/ui/envelopes/widgets/envelope_form_dialog.dart';

/// View: create, edit and delete envelopes (US-03).
class EnvelopeListPage extends StatelessWidget {
  const EnvelopeListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListPageTemplate(
      title: 'Pos Anggaran',
      addLabel: 'Tambah pos',
      onAdd: () => _add(context),
      body: Consumer<EnvelopeListViewModel>(
        builder: (context, vm, _) {
          if (vm.envelopes.isEmpty) {
            return const EmptyState(message: 'Belum ada pos. Tekan "Tambah pos".');
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              for (final item in vm.envelopes)
                EnvelopeCard(
                  name: item.envelope.name,
                  kindLabel: envelopeKindLabel(item.envelope.kind),
                  balance: item.balance,
                  onTap: () => _edit(context, item.envelope),
                  onDelete: () => _delete(context, item.envelope),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    final vm = context.read<EnvelopeListViewModel>();
    final result = await showDialog<EnvelopeFormResult>(
      context: context,
      builder: (_) => const EnvelopeFormDialog(),
    );
    if (result == null) return;
    await vm.addEnvelope(name: result.name, kind: result.kind);
  }

  Future<void> _edit(BuildContext context, Envelope envelope) async {
    final vm = context.read<EnvelopeListViewModel>();
    final result = await showDialog<EnvelopeFormResult>(
      context: context,
      builder: (_) => EnvelopeFormDialog(
        initialName: envelope.name,
        initialKind: envelope.kind,
      ),
    );
    if (result == null) return;
    await vm.updateEnvelope(envelope.copyWith(name: result.name, kind: result.kind));
  }

  Future<void> _delete(BuildContext context, Envelope envelope) async {
    final vm = context.read<EnvelopeListViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus pos?',
      message: 'Pos "${envelope.name}" akan dihapus dari daftar. '
          'Riwayat transaksinya tetap tersimpan.',
      confirmLabel: 'Hapus',
    );
    if (!confirmed) return;
    final error = await vm.deleteEnvelope(envelope.id);
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }
}
