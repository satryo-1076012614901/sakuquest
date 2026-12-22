import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/ui/dashboard/widgets/dashboard_page.dart';
import 'package:sakuquest/ui/debts/widgets/debt_list_page.dart';
import 'package:sakuquest/ui/envelopes/widgets/envelope_list_page.dart';
import 'package:sakuquest/ui/risks/widgets/risk_list_page.dart';
import 'package:sakuquest/ui/transactions/widgets/transaction_list_page.dart';

/// Bottom navigation between the main screens.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _pages = <Widget>[
    DashboardPage(),
    EnvelopeListPage(),
    TransactionListPage(),
    RiskListPage(),
    DebtListPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          // A messenger per tab shows snackbars inside the page's own Scaffold,
          // which moves the "add" button up instead of covering it.
          for (final page in _pages) ScaffoldMessenger(child: page),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Beranda'),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            label: 'Pos',
          ),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Transaksi'),
          NavigationDestination(icon: Icon(Icons.health_and_safety_outlined), label: 'Risiko'),
          NavigationDestination(icon: Icon(Icons.credit_card_outlined), label: 'Utang'),
        ],
      ),
    );
  }
}
