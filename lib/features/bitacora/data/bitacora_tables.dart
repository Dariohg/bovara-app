import 'package:drift/drift.dart';

class Bitacora extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get titulo => text().withLength(min: 1, max: 100)();
  TextColumn get contenido => text()(); // Aquí guardaremos el texto con los "tags"
  DateTimeColumn get fechaCreacion => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get ultimaEdicion => dateTime().withDefault(currentDateAndTime)();
}