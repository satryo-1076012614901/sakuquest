// Automated UI test of the main flow on a real Android device or emulator:
// onboarding -> risk -> income -> allocation -> expense -> suggested allocation
// -> level reached, then a restart that must still show the same data (US-12).
//
// Run with: flutter test integration_test -d <device id>
// Use an emulator: Flutter reinstalls the app, which can erase its data.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sakuquest/app/app.dart';
import 'package:sakuquest/app/dependencies.dart';
import 'package:sakuquest/data/database/app_database.dart';
import 'package:sakuquest/data/database/encrypted_database.dart';
import 'package:sakuquest/data/services/database_key_service.dart';

/// Own key per test run, so the key of the real app is never replaced.
class TestKeyService implements DatabaseKeyService {
  String? _key;

  @override
  Future<String?> read() async => _key;

  @override
  Future<String> create() async => _key = generateDatabaseKey();
}

Future<AppDatabase> startApp(
  WidgetTester tester,
  File file,
  DatabaseKeyService keyService,
) async {
  final database = AppDatabase(
    await openEncryptedDatabase(file: file, keyService: keyService),
  );
  await tester.pumpWidget(
    AppDependencies(
      // A new key forces new ViewModels, like a real restart.
      key: UniqueKey(),
      repositories: AppRepositories.local(database),
      child: const SakuQuestApp(),
    ),
  );
  await tester.pumpAndSettle();
  return database;
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Taps an item of the bottom navigation bar.
Future<void> openTab(WidgetTester tester, String label) => tapAndSettle(
      tester,
      find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
    );

/// Records a transaction with the form on the "Transaksi" tab.
Future<void> record(
  WidgetTester tester, {
  required String type,
  required String amount,
  Key? envelopeField,
  String? envelope,
}) async {
  await tapAndSettle(tester, find.text('Catat'));
  if (type != 'Pengeluaran') {
    await tapAndSettle(
      tester,
      find.descendant(of: find.byType(AlertDialog), matching: find.text('Pengeluaran')),
    );
    await tapAndSettle(tester, find.text(type).last);
  }
  await tester.enterText(field('Nominal'), amount);
  if (envelope != null) {
    await tapAndSettle(tester, find.byKey(envelopeField!));
    await tapAndSettle(tester, find.text(envelope).last);
  }
  await tapAndSettle(tester, find.text('Simpan'));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('records the main flow and keeps the data after a restart',
      (tester) async {
    // Arrange: an empty encrypted database in its own file.
    final folder = await (await getTemporaryDirectory()).createTemp('flow_test');
    addTearDown(() => folder.delete(recursive: true));
    final file = File(p.join(folder.path, 'test.db'));
    final keyService = TestKeyService();
    var database = await startApp(tester, file, keyService);

    // Act: onboarding.
    expect(find.text('Lengkapi Profil'), findsOneWidget);
    await tester.enterText(field('Nama'), 'Raka');
    await tapAndSettle(tester, field('Tanggal lahir'));
    await tapAndSettle(tester, find.text('OKE'));
    await tapAndSettle(tester, find.text('Lajang berpenghasilan tetap'));
    await tester.scrollUntilVisible(
      find.text('Simpan dan mulai'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(field('Estimasi pengeluaran pokok per bulan'), '3000000');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('Simpan dan mulai'));
    expect(find.text('Beranda'), findsOneWidget);

    // Act: one risk, then income -> allocation -> expense.
    await openTab(tester, 'Risiko');
    await tapAndSettle(tester, find.text('Tambah risiko'));
    await tester.enterText(field('Nama risiko'), 'Ganti layar HP');
    await tester.enterText(field('Estimasi biaya'), '1500000');
    await tapAndSettle(tester, find.text('Simpan'));

    await openTab(tester, 'Transaksi');
    await record(tester, type: 'Pemasukan', amount: '2000000');
    await record(
      tester,
      type: 'Alokasi',
      amount: '1000000',
      envelopeField: const ValueKey('to'),
      envelope: 'Dana Insiden',
    );
    await record(
      tester,
      type: 'Pengeluaran',
      amount: '250000',
      envelopeField: const ValueKey('from'),
      envelope: 'Dana Insiden',
    );

    // Assert: the dashboard shows the derived balances and target.
    void expectDashboard() {
      expect(find.text('Rp1.000.000'), findsOneWidget); // unallocated
      expect(find.text('Rp750.000'), findsWidgets); // incident fund balance
      expect(find.text('Rp1.500.000'), findsOneWidget); // level 1 target
    }

    await openTab(tester, 'Beranda');
    expectDashboard();
    expect(find.text('Aktif'), findsOneWidget);

    // Act: accept the suggestion, which fills the incident fund.
    await tapAndSettle(tester, find.text('Alokasikan'));
    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Alokasikan'),
      ),
    );

    // Assert: Level 1 is reached, and Level 2 with it because there is no debt.
    void expectLevels() {
      expect(find.text('Rp250.000'), findsWidgets); // left to allocate
      expect(find.text('Tercapai', skipOffstage: false), findsNWidgets(2));
    }

    expectLevels();

    // Act: restart with the same file and key.
    await tester.pumpWidget(const SizedBox());
    await database.close();
    database = await startApp(tester, file, keyService);

    // Assert: no onboarding, same numbers.
    expect(find.text('Lengkapi Profil'), findsNothing);
    expectLevels();

    await tester.pumpWidget(const SizedBox());
    await database.close();
  });

  testWidgets('the database key can be stored in the Android Keystore',
      (tester) async {
    // Arrange
    const service = SecureStorageKeyService();

    // Act: never replaces the key of an installed app.
    final key = await service.read() ?? await service.create();

    // Assert
    expect(await service.read(), key);
    expect(key, hasLength(64));
  });
}
