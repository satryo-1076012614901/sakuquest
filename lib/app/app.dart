import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/ui/onboarding/widgets/onboarding_gate.dart';

class SakuQuestApp extends StatelessWidget {
  const SakuQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SakuQuest',
      debugShowCheckedModeBanner: false,
      // Indonesian texts for built-in widgets such as the date picker.
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
      ),
      home: const OnboardingGate(),
    );
  }
}
