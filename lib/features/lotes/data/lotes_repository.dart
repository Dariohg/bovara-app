import '../../../core/database/app_database.dart';
import 'lotes_dao.dart';

class LotesRepository {
  final LotesDao _dao;

  LotesRepository(this._dao);

  // ── Potreros ──────────────────────────────────────────────────────────────

  Stream<List<Potrero>> watchAllPotreros() => _dao.watchAllPotreros();

  Future<List<Potrero>> getAllPotreros() => _dao.getAllPotreros();

  Future<Potrero?> getPotreroById(int id) => _dao.getPotreroById(id);

  Future<int> insertPotrero(PotrerosCompanion entry) =>
      _dao.insertPotrero(entry);

  Future<bool> updatePotrero(PotrerosCompanion entry) =>
      _dao.updatePotrero(entry);

  Future<int> deletePotrero(int id) => _dao.deletePotrero(id);

  // ── Lotes ─────────────────────────────────────────────────────────────────

  Stream<List<Lote>> watchAllLotes() => _dao.watchAllLotes();

  Future<List<Lote>> getAllLotes() => _dao.getAllLotes();

  Future<Lote?> getLoteById(int id) => _dao.getLoteById(id);

  Future<int> insertLote(LotesCompanion entry) => _dao.insertLote(entry);

  Future<bool> updateLote(LotesCompanion entry) => _dao.updateLote(entry);

  Future<int> deleteLote(int id) => _dao.deleteLote(id);

  Stream<List<Lote>> watchLotesByPotrero(int potreroId) =>
      _dao.watchLotesByPotrero(potreroId);

  // ── GanadoLotes (asignaciones) ────────────────────────────────────────────

  Stream<List<GanadoData>> watchAnimalesByLote(int loteId) =>
      _dao.watchAnimalesByLote(loteId);

  Future<List<GanadoData>> getAnimalesByLote(int loteId) =>
      _dao.getAnimalesByLote(loteId);

  Stream<List<Lote>> watchLotesByAnimal(int ganadoId) =>
      _dao.watchLotesByAnimal(ganadoId);

  Future<int> countAnimalesInLote(int loteId) =>
      _dao.countAnimalesInLote(loteId);

  Future<int> assignAnimalToLote(int ganadoId, int loteId) =>
      _dao.assignAnimalToLote(ganadoId, loteId);

  Future<void> assignAnimalsToLote(List<int> ganadoIds, int loteId) =>
      _dao.assignAnimalsToLote(ganadoIds, loteId);

  Future<int> removeAnimalFromLote(int ganadoId, int loteId) =>
      _dao.removeAnimalFromLote(ganadoId, loteId);

  Future<int> removeAllAnimalsFromLote(int loteId) =>
      _dao.removeAllAnimalsFromLote(loteId);

  Future<bool> isAnimalInLote(int ganadoId, int loteId) =>
      _dao.isAnimalInLote(ganadoId, loteId);

  Future<Map<int, int>> countAnimalesPerLote() =>
      _dao.countAnimalesPerLote();
}
