import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../ganado/data/ganado_tables.dart';
import 'lotes_tables.dart';

part 'lotes_dao.g.dart';

@DriftAccessor(tables: [Potreros, Lotes, GanadoLotes, Ganado])
class LotesDao extends DatabaseAccessor<AppDatabase> with _$LotesDaoMixin {
  LotesDao(super.db);

  // ── Potreros CRUD ─────────────────────────────────────────────────────────

  Stream<List<Potrero>> watchAllPotreros() =>
      (select(potreros)..orderBy([(t) => OrderingTerm.asc(t.nombre)])).watch();

  Future<List<Potrero>> getAllPotreros() =>
      (select(potreros)..orderBy([(t) => OrderingTerm.asc(t.nombre)])).get();

  Future<Potrero?> getPotreroById(int id) =>
      (select(potreros)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertPotrero(PotrerosCompanion entry) =>
      into(potreros).insert(entry);

  Future<bool> updatePotrero(PotrerosCompanion entry) =>
      update(potreros).replace(entry);

  Future<int> deletePotrero(int id) =>
      (delete(potreros)..where((t) => t.id.equals(id))).go();

  // ── Lotes CRUD ────────────────────────────────────────────────────────────

  Stream<List<Lote>> watchAllLotes() =>
      (select(lotes)..orderBy([(t) => OrderingTerm.asc(t.nombre)])).watch();

  Future<List<Lote>> getAllLotes() =>
      (select(lotes)..orderBy([(t) => OrderingTerm.asc(t.nombre)])).get();

  Future<Lote?> getLoteById(int id) =>
      (select(lotes)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertLote(LotesCompanion entry) =>
      into(lotes).insert(entry);

  Future<bool> updateLote(LotesCompanion entry) =>
      update(lotes).replace(entry);

  Future<int> deleteLote(int id) =>
      (delete(lotes)..where((t) => t.id.equals(id))).go();

  Stream<List<Lote>> watchLotesByPotrero(int potreroId) =>
      (select(lotes)..where((t) => t.potreroId.equals(potreroId))).watch();

  // ── GanadoLotes (asignaciones) ────────────────────────────────────────────

  /// Watch all animals assigned to a specific lote
  Stream<List<GanadoData>> watchAnimalesByLote(int loteId) {
    final query = select(ganado).join([
      innerJoin(ganadoLotes, ganadoLotes.ganadoId.equalsExp(ganado.id)),
    ])..where(ganadoLotes.loteId.equals(loteId));
    return query.map((row) => row.readTable(ganado)).watch();
  }

  /// Get all animals assigned to a specific lote
  Future<List<GanadoData>> getAnimalesByLote(int loteId) {
    final query = select(ganado).join([
      innerJoin(ganadoLotes, ganadoLotes.ganadoId.equalsExp(ganado.id)),
    ])..where(ganadoLotes.loteId.equals(loteId));
    return query.map((row) => row.readTable(ganado)).get();
  }

  /// Watch all lotes for a specific animal
  Stream<List<Lote>> watchLotesByAnimal(int ganadoId) {
    final query = select(lotes).join([
      innerJoin(ganadoLotes, ganadoLotes.loteId.equalsExp(lotes.id)),
    ])..where(ganadoLotes.ganadoId.equals(ganadoId));
    return query.map((row) => row.readTable(lotes)).watch();
  }

  /// Count animals in a lote
  Future<int> countAnimalesInLote(int loteId) async {
    final count = ganadoLotes.id.count();
    final query = selectOnly(ganadoLotes)
      ..addColumns([count])
      ..where(ganadoLotes.loteId.equals(loteId));
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }

  /// Assign a single animal to a lote
  Future<int> assignAnimalToLote(int ganadoId, int loteId) =>
      into(ganadoLotes).insert(GanadoLotesCompanion.insert(
        ganadoId: ganadoId,
        loteId: loteId,
      ));

  /// Assign multiple animals to a lote
  Future<void> assignAnimalsToLote(List<int> ganadoIds, int loteId) async {
    await batch((b) {
      for (final gId in ganadoIds) {
        b.insert(ganadoLotes, GanadoLotesCompanion.insert(
          ganadoId: gId,
          loteId: loteId,
        ));
      }
    });
  }

  /// Remove an animal from a lote
  Future<int> removeAnimalFromLote(int ganadoId, int loteId) =>
      (delete(ganadoLotes)
        ..where((t) => t.ganadoId.equals(ganadoId) & t.loteId.equals(loteId)))
      .go();

  /// Remove all animals from a lote
  Future<int> removeAllAnimalsFromLote(int loteId) =>
      (delete(ganadoLotes)..where((t) => t.loteId.equals(loteId))).go();

  /// Check if animal is already in lote
  Future<bool> isAnimalInLote(int ganadoId, int loteId) async {
    final result = await (select(ganadoLotes)
      ..where((t) => t.ganadoId.equals(ganadoId) & t.loteId.equals(loteId)))
      .getSingleOrNull();
    return result != null;
  }

  /// Get count per lote (for list display)
  Future<Map<int, int>> countAnimalesPerLote() async {
    final count = ganadoLotes.ganadoId.count();
    final query = selectOnly(ganadoLotes)
      ..addColumns([ganadoLotes.loteId, count])
      ..groupBy([ganadoLotes.loteId]);
    final rows = await query.get();
    return {
      for (final row in rows)
        row.read(ganadoLotes.loteId)!: row.read(count) ?? 0,
    };
  }
}
