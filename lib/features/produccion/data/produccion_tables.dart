import 'package:drift/drift.dart';
import '../../ganado/data/ganado_tables.dart';
import '../../reproduccion/data/reproduccion_tables.dart';

@TableIndex(name: 'lactancias_ganado_id_idx', columns: {#ganadoId})
class Lactancias extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ganadoId =>
      integer().references(Ganado, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get fechaInicio => dateTime()();
  DateTimeColumn get fechaFin => dateTime().nullable()();
  IntColumn get criaId => integer().nullable().references(
    Ganado,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get partoEventoId => integer().nullable().references(
    EventosReproductivos,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get nombreReferencia => text().withDefault(const Constant(''))();
  TextColumn get estado => text().withDefault(const Constant('activa'))();
  TextColumn get notas => text().nullable()();
  DateTimeColumn get fechaCreacion =>
      dateTime().withDefault(currentDateAndTime)();
}

@TableIndex(name: 'produccion_leche_ganado_id', columns: {#ganadoId})
@TableIndex(name: 'produccion_leche_lactancia_id_idx', columns: {#lactanciaId})
class ProduccionLeche extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ganadoId =>
      integer().references(Ganado, #id, onDelete: KeyAction.cascade)();
  IntColumn get lactanciaId => integer().nullable().references(
    Lactancias,
    #id,
    onDelete: KeyAction.setNull,
  )();
  DateTimeColumn get fecha => dateTime()();
  RealColumn get litros => real()();
}
