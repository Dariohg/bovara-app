import 'dart:convert';

import 'package:crypto/crypto.dart';

class BackupContractUtils {
  static const checksumAlgorithmSha256 = 'sha256';

  static int? asInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  static bool isSQLiteHeader(List<int> header) {
    const magic = [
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
    if (header.length < magic.length) return false;
    for (int i = 0; i < magic.length; i++) {
      if (header[i] != magic[i]) return false;
    }
    return true;
  }

  static String? validateChecksumMetadata(Map<String, dynamic>? manifest) {
    if (manifest == null) return null;
    final checksumRaw = manifest['checksum'];
    if (checksumRaw == null) return null;
    if (checksumRaw is! String || checksumRaw.trim().isEmpty) {
      return 'checksum inválido en manifest.';
    }

    final algorithmRaw = manifest['checksumAlgorithm'];
    if (algorithmRaw == null) return null; // Compat con respaldos legacy.
    if (algorithmRaw is! String || algorithmRaw.trim().isEmpty) {
      return 'checksumAlgorithm inválido en manifest.';
    }

    final normalized = algorithmRaw.trim().toLowerCase();
    if (normalized != checksumAlgorithmSha256) {
      return 'checksumAlgorithm no soportado: $algorithmRaw';
    }
    return null;
  }

  static bool verifySha256({
    required List<int> payloadBytes,
    required String expectedChecksum,
  }) {
    final expected = expectedChecksum.trim().toLowerCase();
    final actual = sha256.convert(payloadBytes).toString().toLowerCase();
    return actual == expected;
  }

  static List<int> utf8BytesFromJsonString(String jsonString) {
    return utf8.encode(jsonString);
  }
}
