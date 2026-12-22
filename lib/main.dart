import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sakuquest/app/app.dart';
import 'package:sakuquest/app/dependencies.dart';
import 'package:sakuquest/app/startup_error_app.dart';
import 'package:sakuquest/data/database/app_database.dart';
import 'package:sakuquest/data/database/encrypted_database.dart';
import 'package:sakuquest/data/services/database_key_service.dart';

Future<void> main() async {
  // Needed because plugins are used before runApp.
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final database = await _openDatabase();
    runApp(
      AppDependencies(
        repositories: AppRepositories.local(database),
        child: const SakuQuestApp(),
      ),
    );
  } catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stackTrace),
    );
    runApp(const StartupErrorApp());
  }
}

Future<AppDatabase> _openDatabase() async {
  final folder = await getApplicationDocumentsDirectory();
  final database = AppDatabase(
    await openEncryptedDatabase(
      file: File(p.join(folder.path, 'sakuquest.db')),
      keyService: const SecureStorageKeyService(),
    ),
  );
  // Drift opens lazily; this query makes a wrong key fail here, where it can
  // be shown, instead of inside a repository stream.
  await database.customSelect('SELECT 1').get();
  return database;
}
