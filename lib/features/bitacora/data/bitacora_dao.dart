import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import 'bitacora_tables.dart';

part 'bitacora_dao.g.dart';

@DriftAccessor(tables: [Bitacora])
class BitacoraDao extends DatabaseAccessor<AppDatabase>
    with _$BitacoraDaoMixin {
  BitacoraDao(super.db);

  Stream<List<BitacoraData>> watchAllNotas() =>
      (select(bitacora)
        ..orderBy([(t) => OrderingTerm(
            expression: t.fechaCreacion, mode: OrderingMode.desc)]))
          .watch();

  Future<List<BitacoraData>> getAllNotas() =>
      (select(bitacora)
        ..orderBy([(t) => OrderingTerm(
            expression: t.fechaCreacion, mode: OrderingMode.desc)]))
          .get();

  Future<int> insertNota(BitacoraCompanion c) =>
      into(bitacora).insert(c);

  Future<void> updateNota(BitacoraCompanion c) {
    assert(c.id.present, 'id is required for update');
    return (update(bitacora)..where((t) => t.id.equals(c.id.value)))
        .write(c);
  }

  Future<int> deleteNota(int id) =>
      (delete(bitacora)..where((t) => t.id.equals(id))).go();
}
