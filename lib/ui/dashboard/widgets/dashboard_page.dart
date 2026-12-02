import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sakuquest/ui/core/components/atoms/section_title.dart';
import 'package:sakuquest/ui/core/components/molecules/empty_state.dart';
import 'package:sakuquest/ui/core/components/molecules/label_value_row.dart';
import 'package:sakuquest/ui/core/components/organisms/envelope_card.dart';
import 'package:sakuquest/ui/core/components/organisms/level_target_card.dart';
import 'package:sakuquest/ui/core/components/templates/list_page_template.dart';
import 'package:sakuquest/ui/core/labels.dart';
import 'package:sakuquest/ui/dashboard/view_models/dashboard_view_model.dart';
import 'package:sakuquest/ui/profile/widgets/profile_page.dart';

/// View: remaining balance per envelope and progress toward level targets (US-07).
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
            const SectionTitle('Target ketahanan'),
            LevelTargetCard(
              title: 'Level 1 · Dana Insiden',
              caption: 'Target = jumlah estimasi biaya daftar risiko',
              saved: vm.incidentFundBalance,
              target: vm.level1Target,
              missingTargetMessage: 'Tambahkan daftar risiko untuk menghitung target.',
            ),
            LevelTargetCard(
              title: 'Level 3 · Dana Kehilangan Penghasilan',
              caption: 'Target = (pengeluaran pokok + cicilan produktif) × jumlah bulan bertahan',
              saved: vm.incomeLossFundBalance,
              target: vm.level3Target,
              missingTargetMessage: 'Lengkapi profil untuk menghitung target.',
            ),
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
}
