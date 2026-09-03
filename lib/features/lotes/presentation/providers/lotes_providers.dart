import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';

// ── Watch all lotes ──────────────────────────────────────────────────────────
final allLotesProvider = StreamProvider.autoDispose<List<Lote>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.lotesDao.watchAllLotes();
});

// ── Watch all potreros ───────────────────────────────────────────────────────
final allPotrerosProvider = StreamProvider.autoDispose<List<Potrero>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.lotesDao.watchAllPotreros();
});

// ── Watch animals in a specific lote ─────────────────────────────────────────
final animalesByLoteProvider = StreamProvider.autoDispose.family<List<GanadoData>, int>((ref, loteId) {
  final db = ref.watch(appDatabaseProvider);
  return db.lotesDao.watchAnimalesByLote(loteId);
});

// ── Watch lotes for a specific animal ────────────────────────────────────────
final lotesByAnimalProvider = StreamProvider.autoDispose.family<List<Lote>, int>((ref, ganadoId) {
  final db = ref.watch(appDatabaseProvider);
  return db.lotesDao.watchLotesByAnimal(ganadoId);
});

// ── Animal count per lote (for list display) ─────────────────────────────────
final loteCountsProvider = FutureProvider.autoDispose<Map<int, int>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.lotesDao.countAnimalesPerLote();
});

// ── Watch lotes in a potrero ─────────────────────────────────────────────────
final lotesByPotreroProvider = StreamProvider.autoDispose.family<List<Lote>, int>((ref, potreroId) {
  final db = ref.watch(appDatabaseProvider);
  return db.lotesDao.watchLotesByPotrero(potreroId);
});
