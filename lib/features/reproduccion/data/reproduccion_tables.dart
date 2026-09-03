import 'package:drift/drift.dart';
import '../../ganado/data/ganado_tables.dart'; // Para referenciar la tabla Ganado

@TableIndex(name: 'eventos_reproductivos_ganado_id', columns: {#ganadoId})
class EventosReproductivos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ganadoId => integer().references(Ganado, #id, onDelete: KeyAction.cascade)();

  // Tipos: 'celo', 'monta', 'inseminacion', 'palpacion', 'parto', 'aborto'
  TextColumn get tipoEvento => text()();

  DateTimeColumn get fechaEvento => dateTime()();

  // Resultado: 'preñada', 'vacia', 'pendiente' (para monta reciente)
  TextColumn get resultado => text().nullable()();

  // Se calcula autm. (fecha + 283 días) si es monta/inseminacion
  DateTimeColumn get fechaProbableParto => dateTime().nullable()();

  TextColumn get observaciones => text().nullable()();
}