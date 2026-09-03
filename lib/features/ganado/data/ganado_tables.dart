import 'package:drift/drift.dart';

@TableIndex(name: 'ganado_estado', columns: {#estado})
@TableIndex(name: 'ganado_tipo', columns: {#tipo})
@TableIndex(name: 'ganado_numero_arete', columns: {#numeroArete})
class Ganado extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get numeroArete => text().nullable().withLength(min: 0, max: 10)();
  TextColumn get nombre => text().nullable()();
  TextColumn get sexo => text()();
  TextColumn get tipo => text()();
  TextColumn get color => text().nullable()();
  DateTimeColumn get fechaNacimiento => dateTime().nullable()();
  TextColumn get estado => text().withDefault(const Constant('activo'))();
  DateTimeColumn get fechaRegistro => dateTime().withDefault(currentDateAndTime)();
  TextColumn get imagenUrl => text().nullable()();
  TextColumn get notas => text().nullable()();
  IntColumn get madreId => integer().nullable().references(Ganado, #id, onDelete: KeyAction.setNull)();
  IntColumn get padreId => integer().nullable().references(Ganado, #id, onDelete: KeyAction.setNull)();
  TextColumn get padreNombre => text().nullable()();
  BoolColumn get areteBoton => boolean().withDefault(const Constant(false))();
  BoolColumn get areteBandera => boolean().withDefault(const Constant(false))();
  TextColumn get raza => text().nullable()();
}

@TableIndex(name: 'ganado_fotos_ganado_id', columns: {#ganadoId})
class GanadoFotos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ganadoId => integer().references(Ganado, #id, onDelete: KeyAction.cascade)();
  TextColumn get fotoPath => text()();
  DateTimeColumn get fechaCaptura => dateTime().withDefault(currentDateAndTime)();
  TextColumn get nota => text().nullable()();
}

// --- NUEVA TABLA: EVENTOS DE SALIDA (VENTA / MUERTE) ---
@TableIndex(name: 'eventos_salida_ganado_id', columns: {#ganadoId})
class EventosSalida extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ganadoId => integer().references(Ganado, #id, onDelete: KeyAction.cascade)();

  // 'venta' o 'muerte'
  TextColumn get tipoEvento => text()();
  DateTimeColumn get fechaEvento => dateTime()();
  TextColumn get observaciones => text().nullable()();

  // CAMPOS DE VENTA
  TextColumn get tipoVenta => text().nullable()(); // 'kilo' o 'bulto'
  RealColumn get precioTotal => real().nullable()();
  RealColumn get pesoFinal => real().nullable()(); // Kilos
  RealColumn get precioPorKilo => real().nullable()();
  TextColumn get comprador => text().nullable()();

  // CAMPOS DE MUERTE
  TextColumn get causaMuerte => text().nullable()(); // 'enfermedad', 'accidente', 'desconocido'
}

@TableIndex(name: 'pesajes_ganado_id', columns: {#ganadoId})
class Pesajes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ganadoId => integer().references(Ganado, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get fecha => dateTime()();
  RealColumn get peso => real()(); // En Kg
  TextColumn get notas => text().nullable()();
}