import 'package:flutter_test/flutter_test.dart';
import 'package:sakuquest/app/app.dart';
import 'package:sakuquest/app/dependencies.dart';
import 'package:sakuquest/domain/models/user_profile.dart';

void main() {
  testWidgets('without a profile the app opens the onboarding form', (tester) async {
    // Arrange
    final repositories = AppRepositories.inMemory();

    // Act
    await tester.pumpWidget(
      AppDependencies(repositories: repositories, child: const SakuQuestApp()),
    );
    await tester.pump();

    // Assert
    expect(find.text('Lengkapi Profil'), findsOneWidget);
    expect(find.text('Beranda'), findsNothing);
  });

  testWidgets('with a saved profile the app opens the dashboard', (tester) async {
    // Arrange
    final repositories = AppRepositories.inMemory();
    await repositories.profile.save(
      UserProfile(
        name: 'Raka',
        birthDate: DateTime(2000, 1, 15),
        conditions: {ProfileCondition.singleFixedIncome},
        essentialMonthlyExpense: 3000000,
        coverageMonths: 3,
      ),
    );

    // Act
    await tester.pumpWidget(
      AppDependencies(repositories: repositories, child: const SakuQuestApp()),
    );
    await tester.pump();

    // Assert
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Lengkapi Profil'), findsNothing);
  });
}
