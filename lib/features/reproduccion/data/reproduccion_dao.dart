import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import 'reproduccion_tables.dart';

part 'reproduccion_dao.g.dart';

@DriftAccessor(tables: [EventosReproductivos])
class ReproduccionDao extends DatabaseAccessor<AppDatabase>
    with _$ReproduccionDaoMixin {
  ReproduccionDao(super.db);

  Stream<List<EventosReproductivo>> watchAll() =>
      select(eventosReproductivos).watch();

  Future<List<EventosReproductivo>> getAll() =>
      select(eventosReproductivos).get();

  // Insertar evento
  Future<int> insertEvento(EventosReproductivosCompanion entry) =>
      into(eventosReproductivos).insert(entry);

  // Editar evento
  Future<bool> updateEvento(EventosReproductivosCompanion entry) =>
      update(eventosReproductivos).replace(entry);

  // Obtener evento por ID (para cancelar notificaciones antes de eliminar)
  Future<EventosReproductivo?> getEventoById(int id) {
    return (select(
      eventosReproductivos,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  // Eliminar evento
  Future<int> deleteEvento(int id) =>
      (delete(eventosReproductivos)..where((t) => t.id.equals(id))).go();

  // Eliminar varios eventos por ID
  Future<int> deleteEventosByIds(List<int> ids) {
    if (ids.isEmpty) return Future.value(0);
    return (delete(eventosReproductivos)..where((t) => t.id.isIn(ids))).go();
  }

  // Obtener historial por animal (ordenado por fecha más reciente)
  Stream<List<EventosReproductivo>> watchHistorialPorAnimal(int ganadoId) {
    return (select(eventosReproductivos)
          ..where((t) => t.ganadoId.equals(ganadoId))
          ..orderBy([
            (t) => OrderingTerm(
              expression: t.fechaEvento,
              mode: OrderingMode.desc,
            ),
          ]))
        .watch();
  }

  Future<List<EventosReproductivo>> getHistorialPorAnimalOnce(int ganadoId) {
    return (select(eventosReproductivos)
          ..where((t) => t.ganadoId.equals(ganadoId))
          ..orderBy([
            (t) => OrderingTerm(
              expression: t.fechaEvento,
              mode: OrderingMode.desc,
            ),
          ]))
        .get();
  }

  // Obtener eventos con parto estimado en el rango [from, to]
  Future<List<EventosReproductivo>> getProximosPartos(
    DateTime from,
    DateTime to,
  ) {
    return (select(eventosReproductivos)
          ..where((t) => t.fechaProbableParto.isNotNull())
          ..where((t) => t.fechaProbableParto.isBetweenValues(from, to))
          ..orderBy([(t) => OrderingTerm(expression: t.fechaProbableParto)]))
        .get();
  }

  Future<List<EventosReproductivo>> getAllEventosReproductivos() =>
      select(eventosReproductivos).get();
}
