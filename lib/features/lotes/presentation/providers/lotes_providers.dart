import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/lotes_repository.dart';

// ── Repository provider ─────────────────────────────────────────────────────
final lotesRepositoryProvider = Provider<LotesRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return LotesRepository(db.lotesDao);
});

// ── Watch all lotes ──────────────────────────────────────────────────────────
final allLotesProvider = StreamProvider.autoDispose<List<Lote>>((ref) {
  final repository = ref.watch(lotesRepositoryProvider);
  return repository.watchAllLotes();
});

// ── Watch all potreros ───────────────────────────────────────────────────────
final allPotrerosProvider = StreamProvider.autoDispose<List<Potrero>>((ref) {
  final repository = ref.watch(lotesRepositoryProvider);
  return repository.watchAllPotreros();
});

// ── Watch animals in a specific lote ─────────────────────────────────────────
final animalesByLoteProvider = StreamProvider.autoDispose.family<List<GanadoData>, int>((ref, loteId) {
  final repository = ref.watch(lotesRepositoryProvider);
  return repository.watchAnimalesByLote(loteId);
});

// ── Watch lotes for a specific animal ────────────────────────────────────────
final lotesByAnimalProvider = StreamProvider.autoDispose.family<List<Lote>, int>((ref, ganadoId) {
  final repository = ref.watch(lotesRepositoryProvider);
  return repository.watchLotesByAnimal(ganadoId);
});

// ── Animal count per lote (for list display) ─────────────────────────────────
final loteCountsProvider = FutureProvider.autoDispose<Map<int, int>>((ref) {
  final repository = ref.watch(lotesRepositoryProvider);
  return repository.countAnimalesPerLote();
});

// ── Watch lotes in a potrero ─────────────────────────────────────────────────
final lotesByPotreroProvider = StreamProvider.autoDispose.family<List<Lote>, int>((ref, potreroId) {
  final repository = ref.watch(lotesRepositoryProvider);
  return repository.watchLotesByPotrero(potreroId);
});
