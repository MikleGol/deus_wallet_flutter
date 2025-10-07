import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinService {
  static final PinService _i = PinService._();
  factory PinService() => _i;
  PinService._();

  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
  );

  static const _kSalt = 'pin_salt';
  static const _kHash = 'pin_hash';
  static const _kIter = 'pin_iter';
  static const int _iterations = 120000; // PBKDF2 iterations (без подчёркивания)

  Future<bool> hasPin() async {
    final h = await _storage.read(key: _kHash);
    return h != null && h.isNotEmpty;
  }

  Future<void> setPin(String pin) async {
    final salt = _randomBytes(16);
    final hash = _pbkdf2HmacSha256(pin, salt, _iterations, 32);
    await _storage.write(key: _kSalt, value: base64Encode(salt));
    await _storage.write(key: _kHash, value: base64Encode(hash));
    await _storage.write(key: _kIter, value: _iterations.toString());
  }

  Future<bool> verifyPin(String pin) async {
    final saltB64 = await _storage.read(key: _kSalt);
    final hashB64 = await _storage.read(key: _kHash);
    final iterStr = await _storage.read(key: _kIter);
    if (saltB64 == null || hashB64 == null || iterStr == null) return false;
    final iters = int.tryParse(iterStr) ?? _iterations;
    final calc = _pbkdf2HmacSha256(pin, base64Decode(saltB64), iters, 32);
    return _constEq(calc, base64Decode(hashB64));
  }

  // === helpers ===
  Uint8List _pbkdf2HmacSha256(String password, Uint8List salt, int iterations, int dkLen) {
    // Реализация PBKDF2 (RFC 8018) с HMAC-SHA256.
    // Производим блоки T_i = U_1 ^ U_2 ^ ... ^ U_c, где U_1 = PRF(P, S || INT(i)), U_j = PRF(P, U_{j-1})
    final hmac = (List<int> data) => Hmac(sha256, utf8.encode(password)).convert(data).bytes;
    final int hLen = 32; // SHA-256
    final int l = (dkLen / hLen).ceil();
    final int r = dkLen - (l - 1) * hLen;
    final out = BytesBuilder();

    for (int i = 1; i <= l; i++) {
      final blockIndex = Uint8List(4)
        ..[0] = (i >> 24) & 0xff
        ..[1] = (i >> 16) & 0xff
        ..[2] = (i >> 8) & 0xff
        ..[3] = (i) & 0xff;

      // U1
      var u = hmac(Uint8List.fromList([...salt, ...blockIndex]));
      var t = Uint8List.fromList(u);

      // U2..Uc
      for (int j = 1; j < iterations; j++) {
        u = hmac(u);
        for (int k = 0; k < t.length; k++) {
          t[k] ^= u[k];
        }
      }
      if (i == l) {
        out.add(t.sublist(0, r));
      } else {
        out.add(t);
      }
    }
    return out.toBytes();
  }

  Uint8List _randomBytes(int len) {
    final r = Random.secure();
    return Uint8List.fromList(List<int>.generate(len, (_) => r.nextInt(256)));
  }

  bool _constEq(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var res = 0;
    for (var i = 0; i < a.length; i++) {
      res |= (a[i] ^ b[i]);
    }
    return res == 0;
  }
}
