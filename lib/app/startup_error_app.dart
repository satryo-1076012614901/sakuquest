import 'package:material_ui/material_ui.dart';

/// Shown when the encrypted database cannot be opened. Nothing is deleted
/// automatically, because that would destroy the user's records.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'SakuQuest',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'Data SakuQuest di perangkat ini tidak dapat dibuka. '
                'Tutup aplikasi lalu coba lagi. Data Anda tidak dihapus.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
