import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/auto_bitacora_logger.dart';
import '../../data/bitacora_repository.dart';

final bitacoraRepoProvider = Provider((ref) {
  final db = ref.watch(appDatabaseProvider);
  return BitacoraRepository(db.bitacoraDao);
});

final autoBitacoraLoggerProvider = Provider<AutoBitacoraLogger>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return AutoBitacoraLogger(db);
});

final notasStreamProvider = StreamProvider.autoDispose(
  (ref) => ref.watch(bitacoraRepoProvider).watchAllNotas(),
);

final notasConOrigenStreamProvider = StreamProvider.autoDispose(
  (ref) => ref.watch(bitacoraRepoProvider).watchAllNotasConOrigen(),
);
