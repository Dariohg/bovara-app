import 'package:drift/drift.dart';
import '../../ganado/data/ganado_tables.dart';

@TableIndex(name: 'movimientos_financieros_fecha_idx', columns: {#fecha})
@TableIndex(
  name: 'movimientos_financieros_ganado_id_idx',
  columns: {#ganadoId},
)
class MovimientosFinancieros extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 'ingreso' | 'gasto'
  TextColumn get tipo => text()();

  RealColumn get monto => real()();
  DateTimeColumn get fecha => dateTime()();

  /// Categoria libre: alimentacion, medicamento, mano_obra, leche,
  /// apoyo_gobierno, mantenimiento, combustible, otro, etc.
  TextColumn get categoria => text()();

  IntColumn get ganadoId => integer()
      .nullable()
      .references(Ganado, #id, onDelete: KeyAction.setNull)();

  TextColumn get descripcion => text()();
  TextColumn get proveedorComprador => text().nullable()();
  TextColumn get notas => text().nullable()();

  /// Fecha real de creacion del registro (audit trail).
  DateTimeColumn get fechaRegistro =>
      dateTime().withDefault(currentDateAndTime)();
}
