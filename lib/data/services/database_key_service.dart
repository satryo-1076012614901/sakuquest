import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores the key that encrypts the local database.
abstract interface class DatabaseKeyService {
  /// The stored key (64 hex characters), or null when there is none.
  Future<String?> read();

  /// Creates, stores and returns a new random key.
  Future<String> create();
}

/// Keeps the key in flutter_secure_storage, which is backed by the Android
/// Keystore.
class SecureStorageKeyService implements DatabaseKeyService {
  const SecureStorageKeyService([
    this._storage = const FlutterSecureStorage(
      // The default (true) deletes all entries after a read error. Losing the
      // key means losing the database, so an error must stay an error.
      aOptions: AndroidOptions(resetOnError: false),
    ),
  ]);

  static const _entry = 'database_key';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _entry);

  @override
  Future<String> create() async {
    final key = generateDatabaseKey();
    await _storage.write(key: _entry, value: key);
    return key;
  }
}

/// 32 cryptographically secure random bytes as lowercase hex.
String generateDatabaseKey() {
  final random = Random.secure();
  return [
    for (var i = 0; i < 32; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}
