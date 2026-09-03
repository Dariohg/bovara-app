import 'package:drift/drift.dart';
import '../../ganado/data/ganado_tables.dart';

@TableIndex(name: 'potreros_nombre_idx', columns: {#nombre})
class Potreros extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  /// 'potrero' | 'corral' | 'establo'
  TextColumn get tipo => text().withDefault(const Constant('potrero'))();
  RealColumn get superficie => real().nullable()(); // hectáreas
  IntColumn get capacidad => integer().nullable()();
  TextColumn get notas => text().nullable()();

  // Croquis position data (JSON-stored for flexibility)
  RealColumn get croquisX => real().nullable()();
  RealColumn get croquisY => real().nullable()();
  RealColumn get croquisW => real().nullable()();
  RealColumn get croquisH => real().nullable()();
  /// Hex color string e.g. 'FF4CAF50'
  TextColumn get croquisColor => text().nullable()();

  DateTimeColumn get fechaCreacion => dateTime().withDefault(currentDateAndTime)();
}

@TableIndex(name: 'lotes_nombre_idx', columns: {#nombre})
class Lotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  IntColumn get potreroId => integer().nullable().references(Potreros, #id, onDelete: KeyAction.setNull)();
  /// 'engorda' | 'cria' | 'ordena' | 'cuarentena' | 'otro'
  TextColumn get proposito => text().withDefault(const Constant('otro'))();
  /// Hex color string
  TextColumn get color => text().withDefault(const Constant('FF4CAF50'))();
  TextColumn get notas => text().nullable()();
  DateTimeColumn get fechaCreacion => dateTime().withDefault(currentDateAndTime)();
}

@TableIndex(name: 'ganado_lotes_ganado_id_idx', columns: {#ganadoId})
@TableIndex(name: 'ganado_lotes_lote_id_idx', columns: {#loteId})
class GanadoLotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ganadoId => integer().references(Ganado, #id, onDelete: KeyAction.cascade)();
  IntColumn get loteId => integer().references(Lotes, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get fechaAsignacion => dateTime().withDefault(currentDateAndTime)();
}
