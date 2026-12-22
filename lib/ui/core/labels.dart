import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/resilience_level.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/models/user_profile.dart';

/// Indonesian UI labels for domain enums, kept in one place.

/// consumerDebt is not offered: Level 2 depends on the remaining principal of
/// the debts, not on an envelope balance.
const List<EnvelopeKind> selectableEnvelopeKinds = [
  EnvelopeKind.general,
  EnvelopeKind.incidentFund,
  EnvelopeKind.incomeLossFund,
];

String envelopeKindLabel(EnvelopeKind kind) => switch (kind) {
      EnvelopeKind.general => 'Umum',
      EnvelopeKind.incidentFund => 'Dana Insiden (Level 1)',
      EnvelopeKind.consumerDebt => 'Pelunasan Utang Konsumtif (Level 2)',
      EnvelopeKind.incomeLossFund => 'Dana PHK (Level 3)',
    };

String transactionTypeLabel(TransactionType type) => switch (type) {
      TransactionType.income => 'Pemasukan',
      TransactionType.allocation => 'Alokasi',
      TransactionType.expense => 'Pengeluaran',
      TransactionType.transfer => 'Pemindahan',
      TransactionType.deallocation => 'Kembalikan alokasi',
    };

IconData transactionTypeIcon(TransactionType type) => switch (type) {
      TransactionType.income => Icons.south_west,
      TransactionType.allocation => Icons.call_split,
      TransactionType.expense => Icons.north_east,
      TransactionType.transfer => Icons.swap_horiz,
      TransactionType.deallocation => Icons.undo,
    };

String resilienceLevelLabel(ResilienceLevel level) => switch (level) {
      ResilienceLevel.incidentFund => 'Level 1 · Dana Insiden',
      ResilienceLevel.consumerDebtFree => 'Level 2 · Lunas Utang Konsumtif',
      ResilienceLevel.incomeLossFund => 'Level 3 · Dana Kehilangan Penghasilan',
    };

String levelStateLabel(LevelState state) => switch (state) {
      LevelState.locked => 'Terkunci',
      LevelState.active => 'Aktif',
      LevelState.achieved => 'Tercapai',
      LevelState.refilling => 'Tercapai · isi ulang',
    };

IconData levelStateIcon(LevelState state) => switch (state) {
      LevelState.locked => Icons.lock_outline,
      LevelState.active => Icons.flag_outlined,
      LevelState.achieved => Icons.check_circle_outline,
      LevelState.refilling => Icons.autorenew,
    };

String debtCategoryLabel(DebtCategory category) => switch (category) {
      DebtCategory.consumer => 'Konsumtif',
      DebtCategory.productive => 'Produktif',
    };

String profileConditionLabel(ProfileCondition condition) => switch (condition) {
      ProfileCondition.singleFixedIncome => 'Lajang berpenghasilan tetap',
      ProfileCondition.hasDependents =>
        'Memiliki tanggungan (orang tua atau anak)',
      ProfileCondition.freelancer => 'Pekerja lepas (freelancer)',
      ProfileCondition.student => 'Mahasiswa atau anak kos',
    };

String genderLabel(Gender gender) => switch (gender) {
      Gender.male => 'Laki-laki',
      Gender.female => 'Perempuan',
    };
