import 'dart:io';

class BackupRestoreRollback {
  static Future<bool> rollbackIfNeeded({
    required bool dbReplaced,
    required String backupPath,
    required String dbPath,
    required Future<void> Function() reloadDatabase,
  }) async {
    if (!dbReplaced) return false;

    final backupDb = File(backupPath);
    if (!await backupDb.exists()) return false;

    final currentDb = File(dbPath);
    if (await currentDb.exists()) {
      await currentDb.delete();
    }
    await backupDb.copy(dbPath);
    await reloadDatabase();
    return true;
  }
}
