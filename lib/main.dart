import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/app/app.dart';
import 'package:sakuquest/app/dependencies.dart';

void main() {
  runApp(
    AppDependencies(
      repositories: AppRepositories.inMemory(),
      child: const SakuQuestApp(),
    ),
  );
}
