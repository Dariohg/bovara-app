import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../ganado/data/ganado_tables.dart';
import 'finanzas_tables.dart';

part 'finanzas_dao.g.dart';

@DriftAccessor(tables: [MovimientosFinancieros, EventosSalida, Ganado])
class FinanzasDao extends DatabaseAccessor<AppDatabase>
    with _$FinanzasDaoMixin {
  FinanzasDao(super.db);

  // ── CRUD MovimientosFinancieros ──────────────────────────────────────────

  Stream<List<MovimientosFinanciero>> watchAll() =>
      (select(movimientosFinancieros)
            ..orderBy([
              (t) =>
                  OrderingTerm(expression: t.fecha, mode: OrderingMode.desc),
            ]))
          .watch();

  Stream<List<MovimientosFinanciero>> watchPorRango(
    DateTime desde,
    DateTime hasta,
  ) =>
      (select(movimientosFinancieros)
            ..where(
              (t) =>
                  t.fecha.isBiggerOrEqualValue(desde) &
                  t.fecha.isSmallerOrEqualValue(hasta),
            )
            ..orderBy([
              (t) =>
                  OrderingTerm(expression: t.fecha, mode: OrderingMode.desc),
            ]))
          .watch();

  Future<List<MovimientosFinanciero>> getPorRango(
    DateTime desde,
    DateTime hasta,
  ) =>
      (select(movimientosFinancieros)
            ..where(
              (t) =>
                  t.fecha.isBiggerOrEqualValue(desde) &
                  t.fecha.isSmallerOrEqualValue(hasta),
            )
            ..orderBy([
              (t) =>
                  OrderingTerm(expression: t.fecha, mode: OrderingMode.desc),
            ]))
          .get();

  Future<MovimientosFinanciero?> getById(int id) =>
      (select(movimientosFinancieros)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<int> insertMovimiento(MovimientosFinancierosCompanion entry) =>
      into(movimientosFinancieros).insert(entry);

  Future<void> updateMovimiento(MovimientosFinancierosCompanion entry) {
    assert(entry.id.present, 'id is required for update');
    return (update(movimientosFinancieros)
          ..where((t) => t.id.equals(entry.id.value)))
        .write(entry);
  }

  Future<int> deleteMovimiento(int id) =>
      (delete(movimientosFinancieros)..where((t) => t.id.equals(id))).go();

  // ── Queries de EventosSalida (solo lectura — ventas de ganado) ──────────

  Stream<List<EventosSalidaData>> watchVentasPorRango(
    DateTime desde,
    DateTime hasta,
  ) =>
      (select(eventosSalida)
            ..where(
              (t) =>
                  t.tipoEvento.equals('venta') &
                  t.fechaEvento.isBiggerOrEqualValue(desde) &
                  t.fechaEvento.isSmallerOrEqualValue(hasta),
            )
            ..orderBy([
              (t) => OrderingTerm(
                    expression: t.fechaEvento,
                    mode: OrderingMode.desc,
                  ),
            ]))
          .watch();

  Future<List<EventosSalidaData>> getVentasPorRango(
    DateTime desde,
    DateTime hasta,
  ) =>
      (select(eventosSalida)
            ..where(
              (t) =>
                  t.tipoEvento.equals('venta') &
                  t.fechaEvento.isBiggerOrEqualValue(desde) &
                  t.fechaEvento.isSmallerOrEqualValue(hasta),
            )
            ..orderBy([
              (t) => OrderingTerm(
                    expression: t.fechaEvento,
                    mode: OrderingMode.desc,
                  ),
            ]))
          .get();

  Stream<List<EventosSalidaData>> watchTodasLasVentas() =>
      (select(eventosSalida)
            ..where((t) => t.tipoEvento.equals('venta'))
            ..orderBy([
              (t) => OrderingTerm(
                    expression: t.fechaEvento,
                    mode: OrderingMode.desc,
                  ),
            ]))
          .watch();

  // ── Queries agregados para dashboard ────────────────────────────────────

  Future<double> sumVentasPorRango(DateTime desde, DateTime hasta) async {
    final result = await customSelect(
      'SELECT CAST(COALESCE(SUM(precio_total), 0) AS REAL) AS total '
      'FROM eventos_salida '
      'WHERE tipo_evento = \'venta\' '
      'AND fecha_evento >= ? AND fecha_evento <= ?',
      variables: [
        Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
        Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
      ],
      readsFrom: {eventosSalida},
    ).getSingle();
    return result.read<double>('total');
  }

  Future<double> sumMovimientosPorTipoYRango(
    String tipo,
    DateTime desde,
    DateTime hasta,
  ) async {
    final result = await customSelect(
      'SELECT CAST(COALESCE(SUM(monto), 0) AS REAL) AS total '
      'FROM movimientos_financieros '
      'WHERE tipo = ? '
      'AND fecha >= ? AND fecha <= ?',
      variables: [
        Variable.withString(tipo),
        Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
        Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
      ],
      readsFrom: {movimientosFinancieros},
    ).getSingle();
    return result.read<double>('total');
  }

  /// Costo directo asociado a un animal especifico.
  Future<double> costoDirectoPorAnimal(int ganadoId) async {
    final result = await customSelect(
      'SELECT CAST(COALESCE(SUM(monto), 0) AS REAL) AS total '
      'FROM movimientos_financieros '
      'WHERE ganado_id = ? AND tipo = \'gasto\'',
      variables: [Variable.withInt(ganadoId)],
      readsFrom: {movimientosFinancieros},
    ).getSingle();
    return result.read<double>('total');
  }

  /// Gastos agrupados por categoria en un rango.
  Future<Map<String, double>> gastosPorCategoria(
    DateTime desde,
    DateTime hasta,
  ) async {
    final rows = await customSelect(
      'SELECT categoria, CAST(COALESCE(SUM(monto), 0) AS REAL) AS total '
      'FROM movimientos_financieros '
      'WHERE tipo = \'gasto\' '
      'AND fecha >= ? AND fecha <= ? '
      'GROUP BY categoria '
      'ORDER BY total DESC',
      variables: [
        Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
        Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
      ],
      readsFrom: {movimientosFinancieros},
    ).get();
    return {
      for (final r in rows)
        r.read<String>('categoria'): r.read<double>('total'),
    };
  }

  /// Ingresos por ventas agrupados por mes (para grafica de barras).
  Future<Map<String, double>> ventasPorMes(
    DateTime desde,
    DateTime hasta,
  ) async {
    final rows = await customSelect(
      'SELECT '
      "  strftime('%Y-%m', datetime(fecha_evento, 'unixepoch')) AS mes, "
      '  CAST(COALESCE(SUM(precio_total), 0) AS REAL) AS total '
      'FROM eventos_salida '
      'WHERE tipo_evento = \'venta\' '
      'AND fecha_evento >= ? AND fecha_evento <= ? '
      'GROUP BY mes '
      'ORDER BY mes ASC',
      variables: [
        Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
        Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
      ],
      readsFrom: {eventosSalida},
    ).get();
    return {
      for (final r in rows) r.read<String>('mes'): r.read<double>('total'),
    };
  }

  /// Ingresos + gastos de movimientos_financieros agrupados por mes.
  Future<Map<String, Map<String, double>>> movimientosPorMes(
    DateTime desde,
    DateTime hasta,
  ) async {
    final rows = await customSelect(
      'SELECT '
      "  strftime('%Y-%m', datetime(fecha, 'unixepoch')) AS mes, "
      '  tipo, '
      '  CAST(COALESCE(SUM(monto), 0) AS REAL) AS total '
      'FROM movimientos_financieros '
      'WHERE fecha >= ? AND fecha <= ? '
      'GROUP BY mes, tipo '
      'ORDER BY mes ASC',
      variables: [
        Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
        Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
      ],
      readsFrom: {movimientosFinancieros},
    ).get();

    final result = <String, Map<String, double>>{};
    for (final r in rows) {
      final mes = r.read<String>('mes');
      final tipo = r.read<String>('tipo');
      final total = r.read<double>('total');
      result.putIfAbsent(mes, () => {'ingreso': 0, 'gasto': 0});
      result[mes]![tipo] = total;
    }
    return result;
  }
}
