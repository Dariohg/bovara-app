import 'dart:math';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionService {
  static const _storage = FlutterSecureStorage();
  static const _dbKeyName = 'bovara_db_key';

  static const _headerTag = 'BOVARA_ENC_V1\x00'; // 14 bytes

  // ── SQLCipher key (hex, 32 bytes = 256 bits) ──────────────────

  /// Returns true if a database encryption key already exists in secure storage.
  static Future<bool> hasDbKey() async {
    final hex = await _storage.read(key: _dbKeyName);
    return hex != null && hex.length == 64;
  }

  static Future<String> getOrCreateDbKey() async {
    var hex = await _storage.read(key: _dbKeyName);
    if (hex == null || hex.length != 64) {
      hex = _generateHex(32);
      await _storage.write(key: _dbKeyName, value: hex);
    }
    return hex;
  }

  // ── Backup encryption (AES-256-CBC) ───────────────────────────

  /// Encrypts [plain] returning `[header 14B][IV 16B][ciphertext]`.
  static Uint8List encryptBackup(Uint8List plain, String hexKey) {
    final key = Key.fromBase16(hexKey);
    final iv = IV.fromSecureRandom(16);
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    final encrypted = encrypter.encryptBytes(plain, iv: iv);

    final header = _headerTag.codeUnits;
    final out = Uint8List(header.length + 16 + encrypted.bytes.length);
    out.setAll(0, header);
    out.setAll(header.length, iv.bytes);
    out.setAll(header.length + 16, encrypted.bytes);
    return out;
  }

  /// Decrypts bytes produced by [encryptBackup].
  /// Returns `null` when [data] is not an encrypted backup (legacy format).
  static Uint8List? decryptBackup(Uint8List data, String hexKey) {
    if (!isEncryptedBackup(data)) return null;

    const hLen = _headerTag.length;
    final iv = IV(Uint8List.sublistView(data, hLen, hLen + 16));
    final cipher = Uint8List.sublistView(data, hLen + 16);

    final key = Key.fromBase16(hexKey);
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    return Uint8List.fromList(
      encrypter.decryptBytes(Encrypted(cipher), iv: iv),
    );
  }

  /// Returns `true` when [data] starts with the encrypted-backup header.
  static bool isEncryptedBackup(Uint8List data) {
    if (data.length < _headerTag.length + 16) return false;
    return String.fromCharCodes(data.sublist(0, _headerTag.length)) ==
        _headerTag;
  }

  // ── Helpers ───────────────────────────────────────────────────

  static String _generateHex(int byteCount) {
    final rng = Random.secure();
    return List.generate(byteCount, (_) => rng.nextInt(256))
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
  }
}
