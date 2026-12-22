// Tests for the encrypted database file (US-12): the content is unreadable
// without the key, and data survives closing and reopening the app.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sakuquest/data/database/app_database.dart';
import 'package:sakuquest/data/database/encrypted_database.dart';
import 'package:sakuquest/data/repositories/local_repositories.dart';
import 'package:sakuquest/data/services/database_key_service.dart';
import 'package:sakuquest/domain/models/risk_item.dart';
import 'package:sqlite3/sqlite3.dart';

/// Keeps the key in memory instead of the Android Keystore.
class FakeKeyService implements DatabaseKeyService {
  FakeKeyService([this.key]);

  String? key;

  @override
  Future<String?> read() async => key;

  @override
  Future<String> create() async => key = generateDatabaseKey();
}

List<int> _hexToBytes(String hex) => [
      for (var i = 0; i < hex.length; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16),
    ];

/// HMAC-SHA512 of page 1 as defined by SQLCipher 4 for a raw 32-byte key.
///
/// Page layout: 16 bytes salt, encrypted content, 16 bytes IV, 64 bytes HMAC.
/// The HMAC key is PBKDF2-SHA512(key, salt XOR 0x3a, 2 iterations), 32 bytes.
List<int> _sqlCipher4Hmac(Uint8List page, List<int> key) {
  final hmacSalt = [for (final byte in page.take(16)) byte ^ 0x3a];
  final prf = Hmac(sha512, key);
  final u1 = prf.convert([...hmacSalt, 0, 0, 0, 1]).bytes;
  final u2 = prf.convert(u1).bytes;
  final hmacKey = [for (var i = 0; i < 32; i++) u1[i] ^ u2[i]];
  const pageNumber = [1, 0, 0, 0]; // little endian
  final content = page.sublist(16, page.length - 64);
  return Hmac(sha512, hmacKey).convert([...content, ...pageNumber]).bytes;
}

void main() {
  // Reopening the same file is the point of these tests.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory folder;
  late File file;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('sakuquest_test');
    file = File(p.join(folder.path, 'sakuquest.db'));
  });

  tearDown(() => folder.delete(recursive: true));

  /// Opens the database, saves one risk item and closes it again.
  Future<void> createDatabaseWithRisk(FakeKeyService keyService) async {
    final database = AppDatabase(
      await openEncryptedDatabase(file: file, keyService: keyService),
    );
    await LocalRiskItemRepository(database)
        .add(const RiskItem(name: 'Ganti layar HP', estimatedCost: 1500000));
    await database.close();
  }

  test('data is still there after closing and reopening the database', () async {
    // Arrange
    final keyService = FakeKeyService();
    await createDatabaseWithRisk(keyService);

    // Act
    final database = AppDatabase(
      await openEncryptedDatabase(file: file, keyService: keyService),
    );
    final risks = await LocalRiskItemRepository(database).getAll();
    await database.close();

    // Assert
    expect(risks.single.name, 'Ganti layar HP');
    expect(risks.single.estimatedCost, 1500000);
  });

  test('the file contains neither the SQLite header nor readable data', () async {
    // Arrange / Act
    await createDatabaseWithRisk(FakeKeyService());

    // Assert
    final content = latin1.decode(await file.readAsBytes());
    expect(content, isNot(contains('SQLite format 3')));
    expect(content, isNot(contains('Ganti layar HP')));
    expect(content, isNot(contains('risk_items')));
  });

  test('the file uses the SQLCipher 4 page format', () async {
    // Arrange
    final keyService = FakeKeyService();
    await createDatabaseWithRisk(keyService);

    // Act
    final page = Uint8List.sublistView(await file.readAsBytes(), 0, 4096);
    final hmac = _sqlCipher4Hmac(page, _hexToBytes(keyService.key!));

    // Assert: the page ends with the HMAC that SQLCipher 4 expects there.
    expect(page.sublist(4096 - 64), hmac);
  });

  test('the file cannot be read without a key', () async {
    // Arrange
    await createDatabaseWithRisk(FakeKeyService());

    // Act
    final raw = sqlite3.open(file.path);
    addTearDown(raw.close);

    // Assert
    expect(
      () => raw.select('SELECT * FROM risk_items'),
      throwsA(isA<SqliteException>()),
    );
  });

  test('the file cannot be opened with another key', () async {
    // Arrange
    await createDatabaseWithRisk(FakeKeyService());
    final raw = sqlite3.open(file.path);
    addTearDown(raw.close);

    // Act
    void openWithWrongKey() => encryptionSetup(generateDatabaseKey())(raw);

    // Assert
    expect(openWithWrongKey, throwsA(isA<SqliteException>()));
  });

  test('a lost key is reported and the existing file is kept', () async {
    // Arrange
    await createDatabaseWithRisk(FakeKeyService());
    final before = await file.readAsBytes();
    final emptyKeyService = FakeKeyService();

    // Act
    final open = openEncryptedDatabase(file: file, keyService: emptyKeyService);

    // Assert
    await expectLater(open, throwsA(isA<DatabaseKeyMissingException>()));
    expect(await file.readAsBytes(), before);
    expect(emptyKeyService.key, isNull);
  });

  test('generated keys are 64 hex characters and differ from each other', () {
    // Act
    final first = generateDatabaseKey();
    final second = generateDatabaseKey();

    // Assert
    expect(first, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(first, isNot(second));
  });

  test('a malformed key is rejected before it reaches a SQL statement', () {
    expect(() => encryptionSetup("abc'; --"), throwsArgumentError);
  });
}
