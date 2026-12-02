import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sakuquest/data/repositories/debt_repository.dart';
import 'package:sakuquest/data/repositories/envelope_repository.dart';
import 'package:sakuquest/data/repositories/in_memory_repositories.dart';
import 'package:sakuquest/data/repositories/profile_repository.dart';
import 'package:sakuquest/data/repositories/risk_item_repository.dart';
import 'package:sakuquest/data/repositories/transaction_repository.dart';
import 'package:sakuquest/data/services/photo_picker_service.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/ui/dashboard/view_models/dashboard_view_model.dart';
import 'package:sakuquest/ui/debts/view_models/debt_list_view_model.dart';
import 'package:sakuquest/ui/envelopes/view_models/envelope_list_view_model.dart';
import 'package:sakuquest/ui/profile/view_models/profile_view_model.dart';
import 'package:sakuquest/ui/risks/view_models/risk_list_view_model.dart';
import 'package:sakuquest/ui/transactions/view_models/transaction_list_view_model.dart';

/// All repositories of the app. Swapping the in-memory implementations for
/// Drift implementations later only changes this class.
class AppRepositories {
  const AppRepositories({
    required this.envelopes,
    required this.transactions,
    required this.risks,
    required this.debts,
    required this.profile,
  });

  factory AppRepositories.inMemory() {
    final envelopes = InMemoryEnvelopeRepository()
      ..seed(const [
        Envelope(name: 'Dana Insiden', kind: EnvelopeKind.incidentFund, sortOrder: 0),
        Envelope(name: 'Dana PHK', kind: EnvelopeKind.incomeLossFund, sortOrder: 1),
      ]);
    return AppRepositories(
      envelopes: envelopes,
      transactions: InMemoryTransactionRepository(),
      risks: InMemoryRiskItemRepository(),
      debts: InMemoryDebtRepository(),
      profile: InMemoryProfileRepository(),
    );
  }

  final EnvelopeRepository envelopes;
  final TransactionRepository transactions;
  final RiskItemRepository risks;
  final DebtRepository debts;
  final ProfileRepository profile;
}

/// Dependency injection: repositories with `Provider`, ViewModels with
/// `ChangeNotifierProvider`. Views reach them with `Consumer` / `context.read`.
class AppDependencies extends StatelessWidget {
  const AppDependencies({super.key, required this.repositories, required this.child});

  final AppRepositories repositories;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<EnvelopeRepository>.value(value: repositories.envelopes),
        Provider<TransactionRepository>.value(value: repositories.transactions),
        Provider<RiskItemRepository>.value(value: repositories.risks),
        Provider<DebtRepository>.value(value: repositories.debts),
        Provider<ProfileRepository>.value(value: repositories.profile),
        Provider<PhotoPickerService>(create: (_) => ImagePickerPhotoService()),
        ChangeNotifierProvider<DashboardViewModel>(
          create: (context) => DashboardViewModel(
            envelopeRepository: context.read<EnvelopeRepository>(),
            transactionRepository: context.read<TransactionRepository>(),
            riskItemRepository: context.read<RiskItemRepository>(),
            debtRepository: context.read<DebtRepository>(),
            profileRepository: context.read<ProfileRepository>(),
          ),
        ),
        ChangeNotifierProvider<EnvelopeListViewModel>(
          create: (context) => EnvelopeListViewModel(
            envelopeRepository: context.read<EnvelopeRepository>(),
            transactionRepository: context.read<TransactionRepository>(),
          ),
        ),
        ChangeNotifierProvider<TransactionListViewModel>(
          create: (context) => TransactionListViewModel(
            envelopeRepository: context.read<EnvelopeRepository>(),
            transactionRepository: context.read<TransactionRepository>(),
          ),
        ),
        ChangeNotifierProvider<RiskListViewModel>(
          create: (context) => RiskListViewModel(
            riskItemRepository: context.read<RiskItemRepository>(),
          ),
        ),
        ChangeNotifierProvider<DebtListViewModel>(
          create: (context) => DebtListViewModel(
            debtRepository: context.read<DebtRepository>(),
          ),
        ),
        ChangeNotifierProvider<ProfileViewModel>(
          create: (context) => ProfileViewModel(
            profileRepository: context.read<ProfileRepository>(),
            photoPickerService: context.read<PhotoPickerService>(),
          ),
        ),
      ],
      child: child,
    );
  }
}
