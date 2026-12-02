import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/domain/models/user_profile.dart';

/// Indonesian UI labels for domain enums, kept in one place.

/// consumerDebt is not offered yet: its role is still an open question.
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
    };

IconData transactionTypeIcon(TransactionType type) => switch (type) {
      TransactionType.income => Icons.south_west,
      TransactionType.allocation => Icons.call_split,
      TransactionType.expense => Icons.north_east,
      TransactionType.transfer => Icons.swap_horiz,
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
