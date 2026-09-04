import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../ganado/data/ganado_tables.dart';
import 'salud_tables.dart';

part 'salud_dao.g.dart';

class ProductoLoteResumen {
  final String producto;
  final int? medicamentoId;

  const ProductoLoteResumen({
    required this.producto,
    required this.medicamentoId,
  });
}

class LoteAplicacionResumen {
  final String loteKey;
  final String? loteId;
  final DateTime fecha;
  final String tipo;
  final String producto;
  final int? medicamentoId;
  final String? dosis;
  final String? observaciones;
  final DateTime? proximaDosis;
  final int totalAnimales;

  const LoteAplicacionResumen({
    required this.loteKey,
    required this.loteId,
    required this.fecha,
    required this.tipo,
    required this.producto,
    required this.medicamentoId,
    required this.dosis,
    required this.observaciones,
    required this.proximaDosis,
    required this.totalAnimales,
  });
}

@DriftAccessor(tables: [EventosSanitarios, Ganado, Medicamentos])
class SaludDao extends DatabaseAccessor<AppDatabase> with _$SaludDaoMixin {
  SaludDao(super.db);

  // --- LECTURAS ---
  Stream<List<EventosSanitario>> watchAll() =>
      select(eventosSanitarios).watch();

  Future<List<EventosSanitario>> getAll() =>
      select(eventosSanitarios).get();

  Stream<List<EventosSanitario>> watchHistorialPorAnimal(int ganadoId) {
    return (select(eventosSanitarios)
          ..where((t) => t.ganadoId.equals(ganadoId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.fecha, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Solo eventos de vacunación masiva (esLote = true)
  Stream<List<EventosSanitario>> watchHistorialLotePorAnimal(int ganadoId) {
    return (select(eventosSanitarios)
          ..where((t) => t.ganadoId.equals(ganadoId) & t.esLote.equals(true))
          ..orderBy([
            (t) => OrderingTerm(expression: t.fecha, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  // --- AGREGADO: Función necesaria para el BackupService ---
  Future<List<EventosSanitario>> getHistorialPorAnimal(int ganadoId) {
    return (select(eventosSanitarios)
          ..where((t) => t.ganadoId.equals(ganadoId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.fecha, mode: OrderingMode.desc),
          ]))
        .get();
  }
  // --------------------------------------------------------

  // --- ALERTAS ---
  Future<List<TypedResult>> getProximasDosis(DateTime start, DateTime end) {
    return (select(eventosSanitarios).join([
            innerJoin(ganado, ganado.id.equalsExp(eventosSanitarios.ganadoId)),
          ])
          ..where(eventosSanitarios.proximaDosis.isNotNull())
          ..where(ganado.estado.equals('activo'))
          ..where(eventosSanitarios.proximaDosis.isBetweenValues(start, end))
          ..orderBy([
            OrderingTerm(
              expression: eventosSanitarios.proximaDosis,
            ),
          ]))
        .get();
  }

  // --- SUGERENCIAS ---
  Future<List<String>> buscarProductosLote(String query, String tipo) async {
    final sanitized = query.replaceAll('\\', '\\\\').replaceAll('%', '\\%').replaceAll('_', '\\_');
    final pattern = '%$sanitized%';
    final q = selectOnly(eventosSanitarios, distinct: true)
      ..addColumns([eventosSanitarios.producto])
      ..where(
        eventosSanitarios.tipo.equals(tipo) &
            eventosSanitarios.producto.like(pattern) &
            eventosSanitarios.esLote.equals(true),
      )
      ..limit(5);

    final result = await q.get();
    return result.map((row) => row.read(eventosSanitarios.producto)!).toList();
  }

  Future<List<String>> buscarProductosIndividuales(
    String query,
    String tipo,
  ) async {
    final sanitized = query.replaceAll('\\', '\\\\').replaceAll('%', '\\%').replaceAll('_', '\\_');
    final pattern = '%$sanitized%';
    final q = selectOnly(eventosSanitarios, distinct: true)
      ..addColumns([eventosSanitarios.producto])
      ..where(
        eventosSanitarios.tipo.equals(tipo) &
            eventosSanitarios.producto.like(pattern),
      )
      ..limit(5);

    final result = await q.get();
    return result.map((row) => row.read(eventosSanitarios.producto)!).toList();
  }

  // --- REPORTES ---
  Future<List<ProductoLoteResumen>> getProductosResumenLote(
    String? tipoFilter,
  ) async {
    final variables = <Variable<Object>>[];
    final tipoWhere = tipoFilter == null ? '' : ' AND tipo = ?';
    if (tipoFilter != null) {
      variables.add(Variable.withString(tipoFilter));
    }

    final rows = await customSelect(
      '''
      WITH grouped AS (
        SELECT
          CASE
            WHEN medicamento_id IS NOT NULL THEN 'm|' || medicamento_id
            ELSE 'p|' || lower(trim(producto))
          END AS group_key,
          MAX(id) AS max_id
        FROM eventos_sanitarios
        WHERE es_lote = 1$tipoWhere
        GROUP BY group_key
      )
      SELECT
        CASE
          WHEN es.medicamento_id IS NOT NULL THEN COALESCE(m.nombre, es.producto)
          ELSE es.producto
        END AS producto,
        es.medicamento_id AS medicamento_id
      FROM grouped g
      JOIN eventos_sanitarios es ON es.id = g.max_id
      LEFT JOIN medicamentos m ON m.id = es.medicamento_id
      ORDER BY producto COLLATE NOCASE ASC
      ''',
      variables: variables,
      readsFrom: {eventosSanitarios, medicamentos},
    ).get();

    return rows
        .map(
          (row) => ProductoLoteResumen(
            producto: row.read<String>('producto'),
            medicamentoId: row.readNullable<int>('medicamento_id'),
          ),
        )
        .toList();
  }

  Future<List<LoteAplicacionResumen>> getLotesAplicacionResumen(
    String? tipoFilter,
  ) async {
    final variables = <Variable<Object>>[];
    final tipoWhere = tipoFilter == null ? '' : ' AND es.tipo = ?';
    if (tipoFilter != null) {
      variables.add(Variable.withString(tipoFilter));
    }

    final rows = await customSelect(
      '''
      WITH grouped AS (
        SELECT
          CASE
            WHEN es.lote_id IS NOT NULL AND trim(es.lote_id) != '' THEN 'l|' || es.lote_id
            ELSE
              'legacy|' ||
              es.fecha || '|' ||
              lower(trim(es.tipo)) || '|' ||
              lower(trim(es.producto)) || '|' ||
              ifnull(es.medicamento_id, -1)
          END AS lote_key,
          MAX(es.id) AS max_id,
          COUNT(*) AS total_animales
        FROM eventos_sanitarios es
        WHERE es.es_lote = 1$tipoWhere
        GROUP BY lote_key
      )
      SELECT
        g.lote_key AS lote_key,
        es.lote_id AS lote_id,
        es.fecha AS fecha,
        es.tipo AS tipo,
        CASE
          WHEN es.medicamento_id IS NOT NULL THEN COALESCE(m.nombre, es.producto)
          ELSE es.producto
        END AS producto,
        es.medicamento_id AS medicamento_id,
        es.dosis AS dosis,
        es.observaciones AS observaciones,
        es.proxima_dosis AS proxima_dosis,
        g.total_animales AS total_animales
      FROM grouped g
      JOIN eventos_sanitarios es ON es.id = g.max_id
      LEFT JOIN medicamentos m ON m.id = es.medicamento_id
      ORDER BY es.fecha DESC, producto COLLATE NOCASE ASC
      ''',
      variables: variables,
      readsFrom: {eventosSanitarios, medicamentos},
    ).get();

    return rows
        .map(
          (row) => LoteAplicacionResumen(
            loteKey: row.read<String>('lote_key'),
            loteId: row.readNullable<String>('lote_id'),
            fecha: DateTime.fromMillisecondsSinceEpoch(row.read<int>('fecha') * 1000),
            tipo: row.read<String>('tipo'),
            producto: row.read<String>('producto'),
            medicamentoId: row.readNullable<int>('medicamento_id'),
            dosis: row.readNullable<String>('dosis'),
            observaciones: row.readNullable<String>('observaciones'),
            proximaDosis: row.readNullable<int>('proxima_dosis') == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(
                    row.read<int>('proxima_dosis') * 1000,
                  ),
            totalAnimales: row.read<int>('total_animales'),
          ),
        )
        .toList();
  }

  Future<List<DateTime>> getFechasPorProductoLote({
    required String producto,
    int? medicamentoId,
  }) async {
    if (medicamentoId != null) {
      final query = selectOnly(eventosSanitarios, distinct: true)
        ..addColumns([eventosSanitarios.fecha])
        ..where(
          eventosSanitarios.medicamentoId.equals(medicamentoId) &
              eventosSanitarios.esLote.equals(true),
        )
        ..orderBy([
          OrderingTerm(
            expression: eventosSanitarios.fecha,
            mode: OrderingMode.desc,
          ),
        ]);

      final result = await query.get();
      return result.map((row) => row.read(eventosSanitarios.fecha)!).toList();
    }

    final normalized = producto.trim().toLowerCase();
    final rows = await customSelect(
      '''
      SELECT DISTINCT fecha
      FROM eventos_sanitarios
      WHERE es_lote = 1
        AND lower(trim(producto)) = ?
      ORDER BY fecha DESC
      ''',
      variables: [Variable.withString(normalized)],
      readsFrom: {eventosSanitarios},
    ).get();

    return rows
        .map((row) => row.read<int>('fecha'))
        .map((v) => DateTime.fromMillisecondsSinceEpoch(v * 1000))
        .toList();
  }

  Future<List<GanadoData>> getAnimalesPorAplicacion(
    String producto,
    DateTime fecha, {
    int? medicamentoId,
  }) async {
    final query = select(ganado).join([
      innerJoin(
        eventosSanitarios,
        eventosSanitarios.ganadoId.equalsExp(ganado.id),
      ),
    ]);

    final byMedicamento = medicamentoId != null
        ? eventosSanitarios.medicamentoId.equals(medicamentoId)
        : eventosSanitarios.producto.equals(producto.trim());

    query.where(
      byMedicamento &
          eventosSanitarios.fecha.equals(fecha) &
          eventosSanitarios.esLote.equals(true),
    );

    final result = await query.get();
    return result.map((row) => row.readTable(ganado)).toList();
  }

  Future<List<GanadoData>> getAnimalesPorLote({
    required String? loteId,
    required DateTime legacyFecha,
    required String legacyTipo,
    required String legacyProducto,
    required int? legacyMedicamentoId,
  }) async {
    final query = select(ganado).join([
      innerJoin(
        eventosSanitarios,
        eventosSanitarios.ganadoId.equalsExp(ganado.id),
      ),
    ]);

    Expression<bool> byIdentity;
    final cleanLote = loteId?.trim();
    if (cleanLote != null && cleanLote.isNotEmpty) {
      byIdentity = eventosSanitarios.loteId.equals(cleanLote);
    } else {
      byIdentity =
          (eventosSanitarios.loteId.isNull() |
              eventosSanitarios.loteId.equals('')) &
          eventosSanitarios.fecha.equals(legacyFecha) &
          eventosSanitarios.tipo.equals(legacyTipo) &
          eventosSanitarios.producto.equals(legacyProducto.trim()) &
          (legacyMedicamentoId != null
              ? eventosSanitarios.medicamentoId.equals(legacyMedicamentoId)
              : eventosSanitarios.medicamentoId.isNull());
    }

    query.where(eventosSanitarios.esLote.equals(true) & byIdentity);
    final result = await query.get();
    return result.map((row) => row.readTable(ganado)).toList();
  }

  // --- ESCRITURAS ---

  /// Devuelve el evento más reciente con proximaDosis != null para ese animal+producto.
  /// Usado para limpiar el recordatorio anterior al registrar una nueva aplicación.
  Future<EventosSanitario?> getUltimoEventoConProximaDosis({
    required int ganadoId,
    required String producto,
    int? medicamentoId,
  }) {
    final query = select(eventosSanitarios)
      ..where(
        (t) =>
            t.ganadoId.equals(ganadoId) &
            t.proximaDosis.isNotNull() &
            (medicamentoId != null
                ? t.medicamentoId.equals(medicamentoId)
                : t.producto.equals(producto)),
      )
      ..orderBy([
        (t) => OrderingTerm(expression: t.fecha, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
      ])
      ..limit(1);

    return query.getSingleOrNull();
  }

  /// Pone proximaDosis = null en el evento indicado (limpia el recordatorio).
  Future<void> clearProximaDosis(int eventoId) {
    return (update(eventosSanitarios)..where((t) => t.id.equals(eventoId)))
        .write(const EventosSanitariosCompanion(proximaDosis: Value(null)));
  }

  Future<int> insertEvento(EventosSanitariosCompanion entry) =>
      into(eventosSanitarios).insert(entry);

  Future<List<int>> insertEventoLote(
    List<EventosSanitariosCompanion> entries,
  ) async {
    final ids = <int>[];
    await transaction(() async {
      for (final entry in entries) {
        final id = await into(eventosSanitarios).insert(entry);
        ids.add(id);
      }
    });
    return ids;
  }

  Future<int> actualizarLoteAplicacion({
    required String? loteId,
    required DateTime legacyFecha,
    required String legacyTipo,
    required String legacyProducto,
    required int? legacyMedicamentoId,
    required DateTime nuevaFecha,
    required String nuevoTipo,
    required String nuevoProducto,
    required int? nuevoMedicamentoId,
    String? nuevaDosis,
    String? nuevasObservaciones,
    DateTime? nuevaProximaDosis,
  }) async {
    final vars = <Variable<Object>>[
      Variable.withInt(nuevaFecha.millisecondsSinceEpoch ~/ 1000),
      Variable.withString(nuevoTipo),
      Variable.withString(nuevoProducto.trim()),
    ];
    final setParts = <String>['fecha = ?', 'tipo = ?', 'producto = ?'];

    if (nuevoMedicamentoId != null) {
      setParts.add('medicamento_id = ?');
      vars.add(Variable.withInt(nuevoMedicamentoId));
    } else {
      setParts.add('medicamento_id = NULL');
    }

    if (nuevaDosis != null && nuevaDosis.trim().isNotEmpty) {
      setParts.add('dosis = ?');
      vars.add(Variable.withString(nuevaDosis.trim()));
    } else {
      setParts.add('dosis = NULL');
    }

    if (nuevasObservaciones != null && nuevasObservaciones.trim().isNotEmpty) {
      setParts.add('observaciones = ?');
      vars.add(Variable.withString(nuevasObservaciones.trim()));
    } else {
      setParts.add('observaciones = NULL');
    }

    if (nuevaProximaDosis != null) {
      setParts.add('proxima_dosis = ?');
      vars.add(Variable.withInt(nuevaProximaDosis.millisecondsSinceEpoch ~/ 1000));
    } else {
      setParts.add('proxima_dosis = NULL');
    }

    final whereParts = <String>['es_lote = 1'];
    final cleanLote = loteId?.trim();
    if (cleanLote != null && cleanLote.isNotEmpty) {
      whereParts.add('lote_id = ?');
      vars.add(Variable.withString(cleanLote));
    } else {
      whereParts.add("(lote_id IS NULL OR trim(lote_id) = '')");
      whereParts.add('fecha = ?');
      vars.add(Variable.withInt(legacyFecha.millisecondsSinceEpoch ~/ 1000));
      whereParts.add('tipo = ?');
      vars.add(Variable.withString(legacyTipo));
      whereParts.add('lower(trim(producto)) = ?');
      vars.add(Variable.withString(legacyProducto.trim().toLowerCase()));
      if (legacyMedicamentoId != null) {
        whereParts.add('medicamento_id = ?');
        vars.add(Variable.withInt(legacyMedicamentoId));
      } else {
        whereParts.add('medicamento_id IS NULL');
      }
    }

    return customUpdate(
      'UPDATE eventos_sanitarios SET ${setParts.join(', ')} WHERE ${whereParts.join(' AND ')}',
      variables: vars,
      updates: {eventosSanitarios},
    );
  }

  Future<int> eliminarLoteAplicacion({
    required String? loteId,
    required DateTime legacyFecha,
    required String legacyTipo,
    required String legacyProducto,
    required int? legacyMedicamentoId,
  }) {
    final vars = <Variable<Object>>[];
    final whereParts = <String>['es_lote = 1'];
    final cleanLote = loteId?.trim();
    if (cleanLote != null && cleanLote.isNotEmpty) {
      whereParts.add('lote_id = ?');
      vars.add(Variable.withString(cleanLote));
    } else {
      whereParts.add("(lote_id IS NULL OR trim(lote_id) = '')");
      whereParts.add('fecha = ?');
      vars.add(Variable.withInt(legacyFecha.millisecondsSinceEpoch ~/ 1000));
      whereParts.add('tipo = ?');
      vars.add(Variable.withString(legacyTipo));
      whereParts.add('lower(trim(producto)) = ?');
      vars.add(Variable.withString(legacyProducto.trim().toLowerCase()));
      if (legacyMedicamentoId != null) {
        whereParts.add('medicamento_id = ?');
        vars.add(Variable.withInt(legacyMedicamentoId));
      } else {
        whereParts.add('medicamento_id IS NULL');
      }
    }

    return customUpdate(
      'DELETE FROM eventos_sanitarios WHERE ${whereParts.join(' AND ')}',
      variables: vars,
      updates: {eventosSanitarios},
    );
  }

  Future<int> deleteEvento(int id) =>
      (delete(eventosSanitarios)..where((t) => t.id.equals(id))).go();

  // --- TRAZABILIDAD ---
  Future<List<EventosSanitario>> getEventosSanitariosPorRango(
      DateTime desde, DateTime hasta) {
    return (select(eventosSanitarios)
          ..where((t) => t.fecha.isBetweenValues(desde, hasta))
          ..orderBy([(t) => OrderingTerm.asc(t.fecha)]))
        .get();
  }

  Future<List<EventosSanitario>> getAllEventosSanitarios() =>
      select(eventosSanitarios).get();
}
