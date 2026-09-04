import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import 'produccion_tables.dart';
import '../../reproduccion/data/reproduccion_tables.dart';
import '../../ganado/data/ganado_tables.dart';

part 'produccion_dao.g.dart';

@DriftAccessor(
  tables: [ProduccionLeche, Lactancias, EventosReproductivos, Ganado],
)
class ProduccionDao extends DatabaseAccessor<AppDatabase>
    with _$ProduccionDaoMixin {
  ProduccionDao(super.db);

  Future<int> insertProduccion(ProduccionLecheCompanion entry) =>
      into(produccionLeche).insert(entry);

  Stream<List<ProduccionLecheData>> getProduccion(int ganadoId) =>
      (select(produccionLeche)
            ..where((t) => t.ganadoId.equals(ganadoId))
            ..orderBy([
              (t) => OrderingTerm(expression: t.fecha, mode: OrderingMode.desc),
            ]))
          .watch();

  Future<List<ProduccionLecheData>> getProduccionOnce(int ganadoId) =>
      (select(produccionLeche)
            ..where((t) => t.ganadoId.equals(ganadoId))
            ..orderBy([
              (t) => OrderingTerm(expression: t.fecha, mode: OrderingMode.desc),
            ]))
          .get();

  Stream<List<ProduccionLecheData>> getProduccionByLactancia(int lactanciaId) =>
      (select(produccionLeche)
            ..where((t) => t.lactanciaId.equals(lactanciaId))
            ..orderBy([
              (t) => OrderingTerm(expression: t.fecha, mode: OrderingMode.desc),
            ]))
          .watch();

  Stream<List<Lactancia>> watchLactancias(int ganadoId) =>
      (select(lactancias)
            ..where((t) => t.ganadoId.equals(ganadoId))
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.fechaInicio,
                mode: OrderingMode.desc,
              ),
            ]))
          .watch();

  Stream<Lactancia?> watchLactanciaActiva(int ganadoId) =>
      (select(lactancias)
            ..where(
              (t) => t.ganadoId.equals(ganadoId) & t.estado.equals('activa'),
            )
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.fechaInicio,
                mode: OrderingMode.desc,
              ),
            ])
            ..limit(1))
          .watchSingleOrNull();

  Future<List<Lactancia>> getLactanciasByGanado(int ganadoId) {
    return (select(lactancias)
          ..where((t) => t.ganadoId.equals(ganadoId))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.fechaInicio),
          ]))
        .get();
  }

  Future<int> insertLactancia(LactanciasCompanion entry) =>
      into(lactancias).insert(entry);

  Future<int> iniciarLactanciaManual({
    required int ganadoId,
    required DateTime fechaInicio,
    int? criaId,
    String? nombreReferencia,
    String? notas,
  }) async {
    return transaction(() async {
      final activas =
          await (select(lactancias)..where(
                (t) => t.ganadoId.equals(ganadoId) & t.estado.equals('activa'),
              ))
              .get();
      for (final l in activas) {
        if (!l.fechaInicio.isAfter(fechaInicio)) {
          await (update(lactancias)..where((t) => t.id.equals(l.id))).write(
            LactanciasCompanion(
              estado: const Value('cerrada'),
              fechaFin: Value(
                fechaInicio.subtract(const Duration(milliseconds: 1)),
              ),
            ),
          );
        }
      }
      final cleanNombre = nombreReferencia?.trim() ?? '';
      return into(lactancias).insert(
        LactanciasCompanion(
          ganadoId: Value(ganadoId),
          fechaInicio: Value(fechaInicio),
          criaId: Value(criaId),
          estado: const Value('activa'),
          nombreReferencia: Value(
            cleanNombre.isEmpty ? 'Ciclo de lactancia' : cleanNombre,
          ),
          notas: Value(notas?.trim().isEmpty ?? true ? null : notas!.trim()),
        ),
      );
    });
  }

  Future<void> closeLactancia({
    required int lactanciaId,
    required DateTime fechaFin,
  }) {
    return (update(lactancias)..where((t) => t.id.equals(lactanciaId))).write(
      LactanciasCompanion(
        fechaFin: Value(fechaFin),
        estado: const Value('cerrada'),
      ),
    );
  }

  Future<int> ensureLactanciaParaRegistro({
    required int ganadoId,
    required DateTime fechaRegistro,
  }) async {
    final parto = await _getUltimoPartoAntesOIgual(ganadoId, fechaRegistro);
    if (parto != null) {
      final lactanciaParto = await _getLactanciaPorPartoEventoId(parto.id);
      if (lactanciaParto != null) return lactanciaParto.id;

      await _cerrarLactanciasActivasDesdeFecha(ganadoId, parto.fechaEvento);
      return _crearLactanciaDesdeParto(ganadoId: ganadoId, parto: parto);
    }

    final activa = await _getLactanciaActiva(ganadoId);
    if (activa != null) return activa.id;

    return into(lactancias).insert(
      LactanciasCompanion(
        ganadoId: Value(ganadoId),
        fechaInicio: Value(fechaRegistro),
        estado: const Value('activa'),
        nombreReferencia: const Value('Lactancia manual'),
      ),
    );
  }

  Future<Lactancia?> _getLactanciaActiva(int ganadoId) {
    return (select(lactancias)
          ..where(
            (t) => t.ganadoId.equals(ganadoId) & t.estado.equals('activa'),
          )
          ..orderBy([
            (t) => OrderingTerm(
              expression: t.fechaInicio,
              mode: OrderingMode.desc,
            ),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<Lactancia?> _getLactanciaPorPartoEventoId(int partoEventoId) {
    return (select(lactancias)
          ..where((t) => t.partoEventoId.equals(partoEventoId))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<EventosReproductivo?> _getUltimoPartoAntesOIgual(
    int ganadoId,
    DateTime fecha,
  ) async {
    final rows = await customSelect(
      '''
      SELECT id, ganado_id, tipo_evento, fecha_evento, resultado, fecha_probable_parto, observaciones
      FROM eventos_reproductivos
      WHERE ganado_id = ?
        AND lower(tipo_evento) = 'parto'
        AND fecha_evento <= ?
      ORDER BY fecha_evento DESC, id DESC
      LIMIT 1
      ''',
      variables: [
        Variable.withInt(ganadoId),
        Variable.withInt(fecha.millisecondsSinceEpoch ~/ 1000),
      ],
      readsFrom: {eventosReproductivos},
    ).getSingleOrNull();
    if (rows == null) return null;
    return EventosReproductivo(
      id: rows.read<int>('id'),
      ganadoId: rows.read<int>('ganado_id'),
      tipoEvento: rows.read<String>('tipo_evento'),
      fechaEvento: DateTime.fromMillisecondsSinceEpoch(
        rows.read<int>('fecha_evento') * 1000,
      ),
      resultado: rows.readNullable<String>('resultado'),
      fechaProbableParto: rows.readNullable<int>('fecha_probable_parto') == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              rows.read<int>('fecha_probable_parto') * 1000,
            ),
      observaciones: rows.readNullable<String>('observaciones'),
    );
  }

  Future<EventosReproductivo?> _getProximoPartoDespues(
    int ganadoId,
    DateTime fecha,
  ) async {
    final rows = await customSelect(
      '''
      SELECT id, ganado_id, tipo_evento, fecha_evento, resultado, fecha_probable_parto, observaciones
      FROM eventos_reproductivos
      WHERE ganado_id = ?
        AND lower(tipo_evento) = 'parto'
        AND fecha_evento > ?
      ORDER BY fecha_evento ASC, id ASC
      LIMIT 1
      ''',
      variables: [
        Variable.withInt(ganadoId),
        Variable.withInt(fecha.millisecondsSinceEpoch ~/ 1000),
      ],
      readsFrom: {eventosReproductivos},
    ).getSingleOrNull();
    if (rows == null) return null;
    return EventosReproductivo(
      id: rows.read<int>('id'),
      ganadoId: rows.read<int>('ganado_id'),
      tipoEvento: rows.read<String>('tipo_evento'),
      fechaEvento: DateTime.fromMillisecondsSinceEpoch(
        rows.read<int>('fecha_evento') * 1000,
      ),
      resultado: rows.readNullable<String>('resultado'),
      fechaProbableParto: rows.readNullable<int>('fecha_probable_parto') == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              rows.read<int>('fecha_probable_parto') * 1000,
            ),
      observaciones: rows.readNullable<String>('observaciones'),
    );
  }

  Future<void> _cerrarLactanciasActivasDesdeFecha(
    int ganadoId,
    DateTime fechaInicioNueva,
  ) async {
    final activas =
        await (select(lactancias)..where(
              (t) =>
                  t.ganadoId.equals(ganadoId) &
                  t.estado.equals('activa') &
                  t.fechaInicio.isSmallerThanValue(fechaInicioNueva),
            ))
            .get();
    for (final l in activas) {
      await (update(lactancias)..where((t) => t.id.equals(l.id))).write(
        LactanciasCompanion(
          estado: const Value('cerrada'),
          fechaFin: Value(
            fechaInicioNueva.subtract(const Duration(milliseconds: 1)),
          ),
        ),
      );
    }
  }

  Future<int> _crearLactanciaDesdeParto({
    required int ganadoId,
    required EventosReproductivo parto,
  }) async {
    final cria = await _findCriaMasCercanaAlParto(
      ganadoId: ganadoId,
      fechaParto: parto.fechaEvento,
    );
    final siguienteParto = await _getProximoPartoDespues(
      ganadoId,
      parto.fechaEvento,
    );
    final fin = siguienteParto?.fechaEvento.subtract(
      const Duration(milliseconds: 1),
    );
    final estado = fin == null ? 'activa' : 'cerrada';
    final nombre = (() {
      final n = cria?.nombre?.trim();
      if (n != null && n.isNotEmpty) return n;
      final a = cria?.numeroArete?.trim();
      if (a != null && a.isNotEmpty) return a;
      final f = parto.fechaEvento;
      final m = f.month.toString().padLeft(2, '0');
      final d = f.day.toString().padLeft(2, '0');
      return 'Parto $d/$m/${f.year}';
    })();
    return into(lactancias).insert(
      LactanciasCompanion(
        ganadoId: Value(ganadoId),
        fechaInicio: Value(parto.fechaEvento),
        fechaFin: Value(fin),
        criaId: Value(cria?.id),
        partoEventoId: Value(parto.id),
        estado: Value(estado),
        nombreReferencia: Value(nombre),
      ),
    );
  }

  Future<GanadoData?> _findCriaMasCercanaAlParto({
    required int ganadoId,
    required DateTime fechaParto,
  }) async {
    final crias = await (select(
      ganado,
    )..where((t) => t.madreId.equals(ganadoId))).get();
    if (crias.isEmpty) return null;

    int diffDays(DateTime a, DateTime b) {
      final aa = DateTime(a.year, a.month, a.day);
      final bb = DateTime(b.year, b.month, b.day);
      return aa.difference(bb).inDays.abs();
    }

    final candidates = crias.where((c) => c.fechaNacimiento != null).toList();
    if (candidates.isEmpty) return crias.first;
    candidates.sort((a, b) {
      final ad = diffDays(fechaParto, a.fechaNacimiento!);
      final bd = diffDays(fechaParto, b.fechaNacimiento!);
      return ad.compareTo(bd);
    });
    return candidates.first;
  }

  Future<void> deleteProduccion(int id) {
    return (delete(produccionLeche)..where((t) => t.id.equals(id))).go();
  }

  Future<void> updateProduccion({
    required int id,
    required DateTime fecha,
    required double litros,
  }) {
    return (update(produccionLeche)..where((t) => t.id.equals(id))).write(
      ProduccionLecheCompanion(fecha: Value(fecha), litros: Value(litros)),
    );
  }

  Future<void> updateProduccionLactancia({
    required int id,
    required int lactanciaId,
  }) {
    return (update(produccionLeche)..where((t) => t.id.equals(id))).write(
      ProduccionLecheCompanion(lactanciaId: Value(lactanciaId)),
    );
  }

  // ── Aggregate queries for hato-level dashboard ─────────────────────────────

  /// Get all production records in a date range (across all animals)
  Future<List<ProduccionLecheData>> getAllProduccionInRange(
    DateTime desde,
    DateTime hasta,
  ) {
    return (select(produccionLeche)
          ..where((t) =>
              t.fecha.isBiggerOrEqualValue(desde) &
              t.fecha.isSmallerOrEqualValue(hasta))
          ..orderBy([(t) => OrderingTerm.asc(t.fecha)]))
        .get();
  }

  /// Total litros in a date range
  Future<double> totalLitrosInRange(DateTime desde, DateTime hasta) async {
    final result = await customSelect(
      'SELECT CAST(COALESCE(SUM(litros), 0) AS REAL) AS total '
      'FROM produccion_leche '
      'WHERE fecha >= ? AND fecha <= ?',
      variables: [
        Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
        Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
      ],
      readsFrom: {produccionLeche},
    ).getSingle();
    return result.read<double>('total');
  }

  /// Count distinct animals with production in a date range
  Future<int> countVacasEnOrdena(DateTime desde, DateTime hasta) async {
    final result = await customSelect(
      'SELECT COUNT(DISTINCT ganado_id) AS total '
      'FROM produccion_leche '
      'WHERE fecha >= ? AND fecha <= ?',
      variables: [
        Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
        Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
      ],
      readsFrom: {produccionLeche},
    ).getSingle();
    return result.read<int>('total');
  }

  /// Production grouped by animal in a date range (for ranking)
  Future<List<({int ganadoId, double totalLitros, int registros})>>
      produccionPorAnimal(DateTime desde, DateTime hasta) async {
    final rows = await customSelect(
      'SELECT ganado_id, CAST(COALESCE(SUM(litros), 0) AS REAL) AS total_litros, COUNT(*) AS registros '
      'FROM produccion_leche '
      'WHERE fecha >= ? AND fecha <= ? '
      'GROUP BY ganado_id '
      'ORDER BY total_litros DESC',
      variables: [
        Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
        Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
      ],
      readsFrom: {produccionLeche},
    ).get();
    return rows
        .map((r) => (
              ganadoId: r.read<int>('ganado_id'),
              totalLitros: r.read<double>('total_litros'),
              registros: r.read<int>('registros'),
            ))
        .toList();
  }

  /// Daily production totals in a date range (for chart)
  Future<List<({DateTime fecha, double litros})>> produccionDiaria(
    DateTime desde,
    DateTime hasta,
  ) async {
    final rows = await customSelect(
      'SELECT '
      "  CAST(strftime('%s', date(fecha, 'unixepoch')) AS INTEGER) * 1000 AS dia, "
      '  CAST(COALESCE(SUM(litros), 0) AS REAL) AS total '
      'FROM produccion_leche '
      'WHERE fecha >= ? AND fecha <= ? '
      'GROUP BY dia '
      'ORDER BY dia ASC',
      variables: [
        Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
        Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
      ],
      readsFrom: {produccionLeche},
    ).get();
    return rows
        .map((r) => (
              fecha: DateTime.fromMillisecondsSinceEpoch(r.read<int>('dia')),
              litros: r.read<double>('total'),
            ))
        .toList();
  }

  Future<List<ProduccionLecheData>> getAllProduccion() =>
      select(produccionLeche).get();

  Future<List<Lactancia>> getAllLactancias() => select(lactancias).get();

  /// Monthly production totals (for bar chart)
  Future<List<({String mes, double litros})>> produccionMensual(
    DateTime desde,
    DateTime hasta,
  ) async {
    final rows = await customSelect(
      'SELECT '
      "  strftime('%Y-%m', datetime(fecha, 'unixepoch')) AS mes, "
      '  CAST(COALESCE(SUM(litros), 0) AS REAL) AS total '
      'FROM produccion_leche '
      'WHERE fecha >= ? AND fecha <= ? '
      'GROUP BY mes '
      'ORDER BY mes ASC',
      variables: [
        Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
        Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
      ],
      readsFrom: {produccionLeche},
    ).get();
    return rows
        .map((r) => (
              mes: r.read<String>('mes'),
              litros: r.read<double>('total'),
            ))
        .toList();
  }
}
