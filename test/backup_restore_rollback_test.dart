import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:bovara_multiplatform/core/services/backup_restore_rollback.dart';

void main() {
  test('no hace rollback si dbReplaced es false', () async {
    final dir = await Directory.systemTemp.createTemp('bovara_rb_');
    addTearDown(() => dir.delete(recursive: true));

    final dbPath = p.join(dir.path, 'bovara_db.sqlite');
    final backupPath = p.join(dir.path, 'bovara_db.pre_restore_backup');
    await File(dbPath).writeAsString('current');
    await File(backupPath).writeAsString('backup');

    var reloadCalls = 0;
    final restored = await BackupRestoreRollback.rollbackIfNeeded(
      dbReplaced: false,
      backupPath: backupPath,
      dbPath: dbPath,
      reloadDatabase: () async => reloadCalls++,
    );

    expect(restored, isFalse);
    expect(await File(dbPath).readAsString(), 'current');
    expect(reloadCalls, 0);
  });

  test('no hace rollback si no existe backup', () async {
    final dir = await Directory.systemTemp.createTemp('bovara_rb_');
    addTearDown(() => dir.delete(recursive: true));

    final dbPath = p.join(dir.path, 'bovara_db.sqlite');
    final backupPath = p.join(dir.path, 'bovara_db.pre_restore_backup');
    await File(dbPath).writeAsString('current');

    var reloadCalls = 0;
    final restored = await BackupRestoreRollback.rollbackIfNeeded(
      dbReplaced: true,
      backupPath: backupPath,
      dbPath: dbPath,
      reloadDatabase: () async => reloadCalls++,
    );

    expect(restored, isFalse);
    expect(await File(dbPath).readAsString(), 'current');
    expect(reloadCalls, 0);
  });

  test('restaura DB desde backup y recarga cuando aplica rollback', () async {
    final dir = await Directory.systemTemp.createTemp('bovara_rb_');
    addTearDown(() => dir.delete(recursive: true));

    final dbPath = p.join(dir.path, 'bovara_db.sqlite');
    final backupPath = p.join(dir.path, 'bovara_db.pre_restore_backup');
    await File(dbPath).writeAsString('corrupt-current');
    await File(backupPath).writeAsString('healthy-backup');

    var reloadCalls = 0;
    final restored = await BackupRestoreRollback.rollbackIfNeeded(
      dbReplaced: true,
      backupPath: backupPath,
      dbPath: dbPath,
      reloadDatabase: () async => reloadCalls++,
    );

    expect(restored, isTrue);
    expect(await File(dbPath).readAsString(), 'healthy-backup');
    expect(reloadCalls, 1);
  });
}
