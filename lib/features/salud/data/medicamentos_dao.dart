import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import 'salud_tables.dart';

part 'medicamentos_dao.g.dart';

@DriftAccessor(tables: [Medicamentos])
class MedicamentosDao extends DatabaseAccessor<AppDatabase>
    with _$MedicamentosDaoMixin {
  MedicamentosDao(super.db);

  Stream<List<Medicamento>> watchAllMedicamentos() => (select(
    medicamentos,
  )..orderBy([(t) => OrderingTerm(expression: t.nombre)])).watch();

  Stream<List<Medicamento>> searchMedicamentos(String query) {
    final sanitized = query.replaceAll('\\', '\\\\').replaceAll('%', '\\%').replaceAll('_', '\\_');
    final pattern = '%$sanitized%';
    return (select(medicamentos)
          ..where(
            (t) => t.nombre.like(pattern) | t.descripcion.like(pattern),
          )
          ..orderBy([(t) => OrderingTerm(expression: t.nombre)]))
        .watch();
  }

  Future<Medicamento?> getMedicamentoById(int id) =>
      (select(medicamentos)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<Medicamento>> getAllMedicamentos() => select(medicamentos).get();

  Future<int> insertMedicamento(MedicamentosCompanion c) =>
      into(medicamentos).insert(c);

  Future<int> updateImagenMedicamento(int id, String? imagenUrl) =>
      (update(medicamentos)..where((t) => t.id.equals(id))).write(
        MedicamentosCompanion(imagenUrl: Value(imagenUrl)),
      );

  Future<int> updateMedicamentoInfo({
    required int id,
    required String nombre,
    String? descripcion,
  }) => (update(medicamentos)..where((t) => t.id.equals(id))).write(
    MedicamentosCompanion(
      nombre: Value(nombre.trim()),
      descripcion: Value(
        descripcion?.trim().isEmpty == true ? null : descripcion?.trim(),
      ),
    ),
  );

  Future<int> deleteMedicamento(int id) =>
      (delete(medicamentos)..where((t) => t.id.equals(id))).go();
}
