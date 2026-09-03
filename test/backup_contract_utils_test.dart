import 'package:flutter_test/flutter_test.dart';
import 'package:bovara_multiplatform/core/services/backup_contract_utils.dart';

void main() {
  group('BackupContractUtils.asInt', () {
    test('parsea int y string numérico', () {
      expect(BackupContractUtils.asInt(15), 15);
      expect(BackupContractUtils.asInt('42'), 42);
    });

    test('retorna null para valores no parseables', () {
      expect(BackupContractUtils.asInt('abc'), isNull);
      expect(BackupContractUtils.asInt(1.2), isNull);
      expect(BackupContractUtils.asInt(null), isNull);
    });
  });

  group('BackupContractUtils.isSQLiteHeader', () {
    test('valida header SQLite correcto', () {
      const header = [
        83,
        81,
        76,
        105,
        116,
        101,
        32,
        102,
        111,
        114,
        109,
        97,
        116,
        32,
        51,
        0,
      ];
      expect(BackupContractUtils.isSQLiteHeader(header), isTrue);
    });

    test('rechaza header incorrecto o incompleto', () {
      expect(BackupContractUtils.isSQLiteHeader(const [1, 2, 3]), isFalse);
      expect(
        BackupContractUtils.isSQLiteHeader(const [
          83,
          81,
          76,
          105,
          116,
          101,
          32,
          102,
          111,
          114,
          109,
          97,
          116,
          32,
          51,
          1,
        ]),
        isFalse,
      );
    });
  });

  group('BackupContractUtils.validateChecksumMetadata', () {
    test('acepta manifest null o sin checksum', () {
      expect(BackupContractUtils.validateChecksumMetadata(null), isNull);
      expect(
        BackupContractUtils.validateChecksumMetadata(<String, dynamic>{}),
        isNull,
      );
    });

    test('acepta checksum con algoritmo sha256 y legacy sin algoritmo', () {
      expect(
        BackupContractUtils.validateChecksumMetadata({
          'checksum': 'abc123',
          'checksumAlgorithm': 'sha256',
        }),
        isNull,
      );
      expect(
        BackupContractUtils.validateChecksumMetadata({'checksum': 'abc123'}),
        isNull,
      );
    });

    test('rechaza checksum/algoritmo inválidos', () {
      expect(
        BackupContractUtils.validateChecksumMetadata({
          'checksum': '',
          'checksumAlgorithm': 'sha256',
        }),
        isNotNull,
      );
      expect(
        BackupContractUtils.validateChecksumMetadata({
          'checksum': 'abc123',
          'checksumAlgorithm': 'md5',
        }),
        isNotNull,
      );
    });
  });

  group('BackupContractUtils.verifySha256', () {
    test('compara checksum sha256 correctamente', () {
      final payload = BackupContractUtils.utf8BytesFromJsonString('{"a":1}');
      expect(
        BackupContractUtils.verifySha256(
          payloadBytes: payload,
          expectedChecksum:
              '015abd7f5cc57a2dd94b7590f04ad8084273905ee33ec5cebeae62276a97f862',
        ),
        isTrue,
      );
      expect(
        BackupContractUtils.verifySha256(
          payloadBytes: payload,
          expectedChecksum: 'invalid',
        ),
        isFalse,
      );
    });
  });
}
