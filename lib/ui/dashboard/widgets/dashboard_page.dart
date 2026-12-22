import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sakuquest/domain/models/resilience_level.dart';
import 'package:sakuquest/domain/use_cases/suggest_allocation.dart';
import 'package:sakuquest/ui/core/components/atoms/section_title.dart';
import 'package:sakuquest/ui/core/components/molecules/confirm_dialog.dart';
import 'package:sakuquest/ui/core/components/molecules/empty_state.dart';
import 'package:sakuquest/ui/core/components/molecules/label_value_row.dart';
import 'package:sakuquest/ui/core/components/organisms/envelope_card.dart';
import 'package:sakuquest/ui/core/components/organisms/level_progress_card.dart';
import 'package:sakuquest/ui/core/components/organisms/suggestion_card.dart';
import 'package:sakuquest/ui/core/components/templates/list_page_template.dart';
import 'package:sakuquest/ui/core/formatters/rupiah_formatter.dart';
import 'package:sakuquest/ui/core/labels.dart';
import 'package:sakuquest/ui/dashboard/view_models/dashboard_view_model.dart';
import 'package:sakuquest/ui/profile/widgets/profile_page.dart';

/// View: remaining balance per envelope, level status and suggested allocation
/// (US-07, US-10, US-11).
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListPageTemplate(
      title: 'SakuQuest',
      actions: [
        IconButton(
          icon: const Icon(Icons.person_outline),
          tooltip: 'Profil',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ProfilePage()),
          ),
        ),
      ],
      body: Consumer<DashboardViewModel>(
        builder: (context, vm, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    LabelValueRow(label: 'Belum dialokasikan', amount: vm.unallocated),
                    LabelValueRow(
                      label: 'Sisa utang konsumtif',
                      amount: vm.consumerDebtRemaining,
                    ),
                  ],
                ),
              ),
            ),
            if (vm.suggestion case final suggestion?)
              SuggestionCard(
                title: 'Saran alokasi',
                message: '${suggestion.isRefill ? 'Isi ulang' : 'Isi'} pos '
                    '"${suggestion.envelope.name}" sebesar '
                    '${formatRupiah(suggestion.amount)}.',
                actionLabel: 'Alokasikan',
                onAction: () => _allocate(context, suggestion),
              ),
            const SectionTitle('Level ketahanan'),
            for (final level in vm.levels) _levelCard(level),
            const SectionTitle('Sisa jatah per pos'),
            if (vm.envelopes.isEmpty)
              const EmptyState(message: 'Belum ada pos.')
            else
              for (final item in vm.envelopes)
                EnvelopeCard(
                  name: item.envelope.name,
                  kindLabel: envelopeKindLabel(item.envelope.kind),
                  balance: item.balance,
                ),
            const SizedBox(height: 24),
            Text(
              'Target bersifat edukatif dan mengacu pada patokan OJK, '
              'bukan nasihat keuangan profesional.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _levelCard(LevelProgress level) {
    final target = level.target;
    final isDebtLevel = level.level == ResilienceLevel.consumerDebtFree;
    final hasTarget = !isDebtLevel && target != null;
    return LevelProgressCard(
      title: resilienceLevelLabel(level.level),
      caption: _caption(level.level),
      statusLabel: levelStateLabel(level.state),
      statusIcon: levelStateIcon(level.state),
      isHighlighted:
          level.state == LevelState.active || level.state == LevelState.refilling,
      progress: hasTarget ? (level.saved / target).clamp(0.0, 1.0).toDouble() : null,
      amounts: [
        if (isDebtLevel) ('Sisa pokok', level.remaining),
        if (hasTarget) ...[
          ('Terkumpul', level.saved),
          ('Target', target),
          if (level.state == LevelState.refilling)
            ('Perlu diisi ulang', level.remaining),
        ],
      ],
      message: _message(level),
    );
  }

  String _caption(ResilienceLevel level) => switch (level) {
        ResilienceLevel.incidentFund =>
          'Target = jumlah estimasi biaya daftar risiko',
        ResilienceLevel.consumerDebtFree =>
          'Tercapai saat sisa pokok utang konsumtif Rp0',
        ResilienceLevel.incomeLossFund =>
          'Target = (pengeluaran pokok + cicilan produktif) × jumlah bulan bertahan',
      };

  String? _message(LevelProgress level) {
    if (level.target == null) {
      return level.level == ResilienceLevel.incidentFund
          ? 'Tambahkan daftar risiko untuk menghitung target.'
          : 'Lengkapi profil untuk menghitung target.';
    }
    if (level.state == LevelState.refilling) {
      return level.level == ResilienceLevel.consumerDebtFree
          ? 'Level ini tetap tercapai. Lunasi kembali utang konsumtif Anda.'
          : 'Level ini tetap tercapai. Isi kembali dananya secara bertahap.';
    }
    if (level.state == LevelState.locked) {
      return 'Terbuka setelah level sebelumnya tercapai.';
    }
    return null;
  }

  Future<void> _allocate(
    BuildContext context,
    AllocationSuggestion suggestion,
  ) async {
    final vm = context.read<DashboardViewModel>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Alokasikan dana?',
      message: '${formatRupiah(suggestion.amount)} dipindahkan dari dana yang '
          'belum dialokasikan ke pos "${suggestion.envelope.name}".',
      confirmLabel: 'Alokasikan',
    );
    if (confirmed) await vm.applySuggestion(suggestion);
  }
}
