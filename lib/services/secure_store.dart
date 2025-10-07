import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  static const _kSeedKey = 'seed_phrase';
  static const _kCreatedAt = 'wallet_created_at';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> saveSeed(String mnemonic) async {
    // In a later stage, wrap with OS-level biometrics/PIN gate.
    await _storage.write(key: _kSeedKey, value: mnemonic);
    await _storage.write(key: _kCreatedAt, value: DateTime.now().toIso8601String());
  }

  Future<String?> readSeed() async {
    return _storage.read(key: _kSeedKey);
  }

  Future<bool> hasWallet() async {
    final v = await _storage.read(key: _kSeedKey);
    return v != null && v.isNotEmpty;
  }

  Future<void> wipe() async {
    await _storage.delete(key: _kSeedKey);
    await _storage.delete(key: _kCreatedAt);
  }
}
