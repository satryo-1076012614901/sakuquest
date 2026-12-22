import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sakuquest/data/database/app_database.dart';
import 'package:sakuquest/data/default_envelopes.dart';
import 'package:sakuquest/data/repositories/debt_repository.dart';
import 'package:sakuquest/data/repositories/envelope_repository.dart';
import 'package:sakuquest/data/repositories/in_memory_repositories.dart';
import 'package:sakuquest/data/repositories/level_status_repository.dart';
import 'package:sakuquest/data/repositories/local_repositories.dart';
import 'package:sakuquest/data/repositories/profile_repository.dart';
import 'package:sakuquest/data/repositories/risk_item_repository.dart';
import 'package:sakuquest/data/repositories/transaction_repository.dart';
import 'package:sakuquest/data/services/photo_picker_service.dart';
import 'package:sakuquest/ui/dashboard/view_models/dashboard_view_model.dart';
import 'package:sakuquest/ui/debts/view_models/debt_list_view_model.dart';
import 'package:sakuquest/ui/envelopes/view_models/envelope_list_view_model.dart';
import 'package:sakuquest/ui/profile/view_models/profile_view_model.dart';
import 'package:sakuquest/ui/risks/view_models/risk_list_view_model.dart';
import 'package:sakuquest/ui/transactions/view_models/transaction_list_view_model.dart';

/// All repositories of the app. The app uses [AppRepositories.local]; widget
/// tests use [AppRepositories.inMemory].
class AppRepositories {
  const AppRepositories({
    required this.envelopes,
    required this.transactions,
    required this.risks,
    required this.debts,
    required this.profile,
    required this.levelStatuses,
  });

  /// Backed by the encrypted Drift database.
  AppRepositories.local(AppDatabase database)
      : envelopes = LocalEnvelopeRepository(database),
        transactions = LocalTransactionRepository(database),
        risks = LocalRiskItemRepository(database),
        debts = LocalDebtRepository(database),
        profile = LocalProfileRepository(database),
        levelStatuses = LocalLevelStatusRepository(database);

  /// Data is lost when the app is closed.
  factory AppRepositories.inMemory() {
    final envelopes = InMemoryEnvelopeRepository()
      ..seed(defaultEnvelopes);
    final debts = InMemoryDebtRepository();
    return AppRepositories(
      envelopes: envelopes,
      transactions: InMemoryTransactionRepository(debts: debts),
      risks: InMemoryRiskItemRepository(),
      debts: debts,
      profile: InMemoryProfileRepository(),
      levelStatuses: InMemoryLevelStatusRepository(),
    );
  }

  final EnvelopeRepository envelopes;
  final TransactionRepository transactions;
  final RiskItemRepository risks;
  final DebtRepository debts;
  final ProfileRepository profile;
  final LevelStatusRepository levelStatuses;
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
        Provider<LevelStatusRepository>.value(value: repositories.levelStatuses),
        Provider<PhotoPickerService>(create: (_) => ImagePickerPhotoService()),
        ChangeNotifierProvider<DashboardViewModel>(
          create: (context) => DashboardViewModel(
            envelopeRepository: context.read<EnvelopeRepository>(),
            transactionRepository: context.read<TransactionRepository>(),
            riskItemRepository: context.read<RiskItemRepository>(),
            debtRepository: context.read<DebtRepository>(),
            profileRepository: context.read<ProfileRepository>(),
            levelStatusRepository: context.read<LevelStatusRepository>(),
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
            debtRepository: context.read<DebtRepository>(),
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
