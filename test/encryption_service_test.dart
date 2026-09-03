import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:bovara_multiplatform/core/services/encryption_service.dart';

void main() {
  group('EncryptionService', () {
    const testHexKey =
        'a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90';

    test('encrypts and decrypts round-trip correctly', () {
      final original = Uint8List.fromList(
        'Hello Bovara backup data! 🐄'.codeUnits,
      );

      final encrypted = EncryptionService.encryptBackup(original, testHexKey);

      // Must not be identical to original
      expect(encrypted.length > original.length, isTrue);
      expect(encrypted, isNot(equals(original)));

      // Must start with header
      expect(EncryptionService.isEncryptedBackup(encrypted), isTrue);

      // Round-trip
      final decrypted = EncryptionService.decryptBackup(encrypted, testHexKey);
      expect(decrypted, isNotNull);
      expect(decrypted, equals(original));
    });

    test('decryptBackup returns null for non-encrypted data', () {
      final plainZip = Uint8List.fromList('PK\x03\x04 fake zip'.codeUnits);
      final result = EncryptionService.decryptBackup(plainZip, testHexKey);
      expect(result, isNull);
    });

    test('isEncryptedBackup rejects short data', () {
      expect(EncryptionService.isEncryptedBackup(Uint8List(5)), isFalse);
    });

    test('isEncryptedBackup detects header', () {
      final data = Uint8List.fromList(
        'BOVARA_ENC_V1\x00${'0' * 16}ciphertext'.codeUnits,
      );
      expect(EncryptionService.isEncryptedBackup(data), isTrue);
    });

    test('different IVs produce different ciphertexts', () {
      final data = Uint8List.fromList(List.generate(64, (i) => i));
      final enc1 = EncryptionService.encryptBackup(data, testHexKey);
      final enc2 = EncryptionService.encryptBackup(data, testHexKey);

      // IV is random, so encrypted output should differ
      expect(enc1, isNot(equals(enc2)));

      // But both decrypt to the same value
      final dec1 = EncryptionService.decryptBackup(enc1, testHexKey);
      final dec2 = EncryptionService.decryptBackup(enc2, testHexKey);
      expect(dec1, equals(data));
      expect(dec2, equals(data));
    });

    test('encrypts small data (1 byte) without error', () {
      final small = Uint8List.fromList([42]);
      final encrypted = EncryptionService.encryptBackup(small, testHexKey);
      final decrypted = EncryptionService.decryptBackup(encrypted, testHexKey);
      expect(decrypted, equals(small));
    });

    test('encrypts large data (1MB)', () {
      final large = Uint8List.fromList(List.generate(1024 * 1024, (i) => i % 256));
      final encrypted = EncryptionService.encryptBackup(large, testHexKey);
      final decrypted = EncryptionService.decryptBackup(encrypted, testHexKey);
      expect(decrypted, equals(large));
    });
  });
}
