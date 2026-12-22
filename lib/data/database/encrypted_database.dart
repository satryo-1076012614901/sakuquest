import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sakuquest/data/services/database_key_service.dart';
import 'package:sqlite3/sqlite3.dart';

/// The database file exists, but its key is gone from the Android Keystore.
/// The data cannot be decrypted any more; the file is left untouched.
class DatabaseKeyMissingException implements Exception {
  const DatabaseKeyMissingException();
}

/// Opens [file] encrypted in the SQLCipher 4 format, on a background isolate.
/// A new key is only created together with a new database.
Future<QueryExecutor> openEncryptedDatabase({
  required File file,
  required DatabaseKeyService keyService,
}) async {
  var key = await keyService.read();
  if (key == null) {
    if (await file.exists()) throw const DatabaseKeyMissingException();
    key = await keyService.create();
  }
  return NativeDatabase.createInBackground(file, setup: encryptionSetup(key));
}

/// Runs on every new connection, before Drift uses it. The returned closure is
/// sent to another isolate, so it must only capture [hexKey].
DatabaseSetup encryptionSetup(String hexKey) {
  // The key is part of a SQL statement, so only accept 32 bytes in hex.
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(hexKey)) {
    throw ArgumentError('The database key must be 64 hex characters.');
  }
  return (database) => _applyKey(database, hexKey);
}

void _applyKey(Database database, String hexKey) {
  // Plain SQLite ignores unknown pragmas, which would leave the data
  // unencrypted without any error. Refuse to continue in that case.
  if (database.select('PRAGMA cipher').isEmpty) {
    throw StateError('SQLite was built without encryption support.');
  }
  database
    ..execute("PRAGMA cipher = 'sqlcipher'")
    ..execute('PRAGMA legacy = 4')
    ..execute("PRAGMA key = \"x'$hexKey'\"")
    // Fails right here when the key is wrong.
    ..select('SELECT count(*) FROM sqlite_master');
}
