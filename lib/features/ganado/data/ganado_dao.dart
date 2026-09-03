import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import 'ganado_tables.dart';

part 'ganado_dao.g.dart';

@DriftAccessor(tables: [Ganado, GanadoFotos, EventosSalida, Pesajes])
class GanadoDao extends DatabaseAccessor<AppDatabase> with _$GanadoDaoMixin {
  GanadoDao(super.db);

  // ... (Métodos existentes: watchAllGanado, insertGanado, etc. SIN CAMBIOS) ...
  Stream<List<GanadoData>> watchAllGanado() {
    return (select(ganado)..orderBy([
          (t) => OrderingTerm(
            expression: t.fechaRegistro,
            mode: OrderingMode.desc,
          ),
        ]))
        .watch();
  }

  Stream<GanadoData?> getGanadoById(int id) => watchGanadoById(id);

  Stream<GanadoData?> watchGanadoById(int id) {
    return (select(ganado)..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  Future<GanadoData?> getGanadoByArete(String arete) {
    return (select(
      ganado,
    )..where((t) => t.numeroArete.equals(arete))).getSingleOrNull();
  }

  Stream<List<GanadoData>> watchCriasByMadreId(int madreId) {
    return (select(ganado)..where((t) => t.madreId.equals(madreId))).watch();
  }

  Stream<List<GanadoData>> searchGanado(String query) {
    final sanitized = query.replaceAll('\\', '\\\\').replaceAll('%', '\\%').replaceAll('_', '\\_');
    final pattern = '%$sanitized%';
    return (select(ganado)..where(
          (t) => t.nombre.like(pattern) | t.numeroArete.like(pattern),
        ))
        .watch();
  }

  Future<List<GanadoData>> getAllGanado() => select(ganado).get();

  Future<List<GanadoFoto>> getAllFotos() => select(ganadoFotos).get();

  Future<void> updateFotoPath(int id, String newPath) {
    return (update(ganadoFotos)..where((t) => t.id.equals(id))).write(
      GanadoFotosCompanion(fotoPath: Value(newPath)),
    );
  }

  Future<void> updateGanadoImagePath(int id, String? newPath) {
    return (update(ganado)..where((t) => t.id.equals(id))).write(
      GanadoCompanion(imagenUrl: Value(newPath)),
    );
  }

  Stream<List<GanadoFoto>> watchFotosPorAnimal(int ganadoId) {
    return (select(ganadoFotos)
          ..where((t) => t.ganadoId.equals(ganadoId))
          ..orderBy([
            (t) => OrderingTerm(
              expression: t.fechaCaptura,
              mode: OrderingMode.desc,
            ),
          ]))
        .watch();
  }

  Stream<EventosSalidaData?> watchEventoSalidaByGanadoId(int ganadoId) {
    return (select(
      eventosSalida,
    )..where((t) => t.ganadoId.equals(ganadoId))).watchSingleOrNull();
  }

  Future<int> insertGanado(GanadoCompanion entry) => into(ganado).insert(entry);

  Future<void> updateGanado(GanadoCompanion entry) {
    assert(entry.id.present, 'id is required for update');
    return (update(ganado)..where((t) => t.id.equals(entry.id.value)))
        .write(entry);
  }

  Future<void> updateNotasGanado(int id, String notas) {
    return (update(ganado)..where((t) => t.id.equals(id))).write(
      GanadoCompanion(notas: Value(notas)),
    );
  }

  Future<void> updateEstadoGanado(int id, String nuevoEstado) {
    return (update(ganado)..where((t) => t.id.equals(id))).write(
      GanadoCompanion(estado: Value(nuevoEstado)),
    );
  }

  Future<void> updateTipo(int id, String tipo) {
    return (update(
      ganado,
    )..where((t) => t.id.equals(id))).write(GanadoCompanion(tipo: Value(tipo)));
  }

  Future<int> deleteGanado(int id) =>
      (delete(ganado)..where((t) => t.id.equals(id))).go();

  Future<int> insertFoto(GanadoFotosCompanion entry) =>
      into(ganadoFotos).insert(entry);

  Future<int> insertEventoSalida(EventosSalidaCompanion entry) =>
      into(eventosSalida).insert(entry);

  Stream<List<Pesaje>> watchAllPesajes() => select(pesajes).watch();

  Future<List<Pesaje>> getAllPesajes() => select(pesajes).get();

  Stream<List<Pesaje>> watchPesajesPorAnimal(int ganadoId) {
    return (select(pesajes)
          ..where((t) => t.ganadoId.equals(ganadoId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.fecha, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Future<int> insertPesaje(PesajesCompanion entry) =>
      into(pesajes).insert(entry);

  Future<int> deletePesaje(int id) =>
      (delete(pesajes)..where((t) => t.id.equals(id))).go();

  Future<void> updatePadresOnly(int id, int? madreId, int? padreId) {
    return (update(ganado)..where((t) => t.id.equals(id))).write(
      GanadoCompanion(madreId: Value(madreId), padreId: Value(padreId)),
    );
  }

  // En GanadoDao
  Future<GanadoFoto?> getFotoById(int id) =>
      (select(ganadoFotos)..where((t) => t.id.equals(id))).getSingleOrNull();
  Future<int> deleteFoto(int id) =>
      (delete(ganadoFotos)..where((t) => t.id.equals(id))).go();
  Future<void> desvincularPadres(int id) async {
    await (update(ganado)..where((t) => t.madreId.equals(id))).write(
      const GanadoCompanion(madreId: Value(null)),
    );
    await (update(ganado)..where((t) => t.padreId.equals(id))).write(
      const GanadoCompanion(padreId: Value(null)),
    );
  }

  Stream<List<GanadoData>> watchVacasActivas() {
    return (select(ganado)
          ..where(
            (t) =>
                (t.tipo.equals('vaca') | t.tipo.equals('becerra')) &
                t.estado.equals('activo'),
          )
          ..orderBy([(t) => OrderingTerm(expression: t.nombre)]))
        .watch();
  }

  Stream<List<GanadoData>> watchTorosActivos() {
    return (select(ganado)
          ..where((t) => t.tipo.equals('toro') & t.estado.equals('activo'))
          ..orderBy([(t) => OrderingTerm(expression: t.nombre)]))
        .watch();
  }

  Future<GanadoData?> getGanadoByIdOnce(int id) =>
      (select(ganado)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<GanadoData>> getCriasByMadreId(int madreId) =>
      (select(ganado)..where((t) => t.madreId.equals(madreId))).get();

  Future<List<Pesaje>> getPesajesPorAnimal(int ganadoId) {
    return (select(pesajes)
          ..where((t) => t.ganadoId.equals(ganadoId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.fecha, mode: OrderingMode.desc),
          ]))
        .get();
  }

  Future<List<EventosSalidaData>> getAllEventosSalida() =>
      select(eventosSalida).get();

  // --- TRAZABILIDAD ---
  Future<List<EventosSalidaData>> getEventosSalidaPorRango(
      DateTime desde, DateTime hasta) {
    return (select(eventosSalida)
          ..where((t) => t.fechaEvento.isBetweenValues(desde, hasta))
          ..orderBy([(t) => OrderingTerm.asc(t.fechaEvento)]))
        .get();
  }
}
