import 'package:drift/drift.dart';
import '../../ganado/data/ganado_tables.dart';

class Medicamentos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  TextColumn get descripcion => text().nullable()();
  TextColumn get imagenUrl => text().nullable()();
  DateTimeColumn get fechaRegistro =>
      dateTime().withDefault(currentDateAndTime)();
}

@TableIndex(name: 'eventos_sanitarios_ganado_id', columns: {#ganadoId})
@TableIndex(name: 'eventos_sanitarios_lote_id', columns: {#loteId})
class EventosSanitarios extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ganadoId =>
      integer().references(Ganado, #id, onDelete: KeyAction.cascade)();
  IntColumn get medicamentoId => integer().nullable().references(
    Medicamentos,
    #id,
    onDelete: KeyAction.setNull,
  )();

  DateTimeColumn get fecha => dateTime()();
  TextColumn get tipo => text()(); // 'Vacuna', 'Desparasitación', etc.
  TextColumn get producto => text()(); // Nombre (Suprim, Derriengue, etc.)
  TextColumn get dosis => text().nullable()();
  TextColumn get observaciones => text().nullable()();
  DateTimeColumn get proximaDosis => dateTime().nullable()();
  BoolColumn get esLote => boolean().withDefault(const Constant(false))();
  TextColumn get loteId => text().nullable()();
}
