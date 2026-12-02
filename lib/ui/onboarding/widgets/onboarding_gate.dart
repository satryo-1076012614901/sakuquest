import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sakuquest/ui/home/widgets/home_shell.dart';
import 'package:sakuquest/ui/profile/view_models/profile_view_model.dart';
import 'package:sakuquest/ui/profile/widgets/profile_page.dart';

/// Chooses the first screen from the profile state (US-01, US-02):
/// loading -> progress indicator, no profile -> onboarding form,
/// profile saved -> home. It rebuilds automatically when the profile is saved.
class OnboardingGate extends StatelessWidget {
  const OnboardingGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileViewModel>(
      builder: (context, vm, _) {
        if (!vm.isLoaded) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (vm.profile == null) return const ProfilePage(isOnboarding: true);
        return const HomeShell();
      },
    );
  }
}
