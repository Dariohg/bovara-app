import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../../core/services/image_service.dart';
import 'medicamentos_dao.dart';

class MedicamentosRepository {
  final MedicamentosDao _dao;
  final ImageService _imageService;

  MedicamentosRepository(this._dao, this._imageService);

  Stream<List<Medicamento>> watchAll() => _dao.watchAllMedicamentos();

  Stream<List<Medicamento>> search(String query) => query.trim().isEmpty
      ? _dao.watchAllMedicamentos()
      : _dao.searchMedicamentos(query.trim());

  Future<Medicamento> insertMedicamento({
    required String nombre,
    String? descripcion,
    String? imagenUrl,
  }) async {
    String? finalImagePath;
    if (imagenUrl != null && imagenUrl.isNotEmpty) {
      finalImagePath = await _imageService.procesarImagen(imagenUrl);
    }

    final id = await _dao.insertMedicamento(
      MedicamentosCompanion(
        nombre: Value(nombre.trim()),
        descripcion: Value(
          descripcion?.trim().isEmpty == true ? null : descripcion?.trim(),
        ),
        imagenUrl: Value(finalImagePath),
      ),
    );

    return (await _dao.getMedicamentoById(id))!;
  }

  Future<void> updateImagen(
    int id,
    String newRawPath,
    String? oldImagePath,
  ) async {
    final finalPath = await _imageService.procesarImagen(newRawPath);
    if (oldImagePath != null && oldImagePath != finalPath) {
      await _imageService.eliminarImagen(oldImagePath);
    }
    await _dao.updateImagenMedicamento(id, finalPath);
  }

  Future<void> updateMedicamentoInfo({
    required int id,
    required String nombre,
    String? descripcion,
  }) async {
    await _dao.updateMedicamentoInfo(
      id: id,
      nombre: nombre,
      descripcion: descripcion,
    );
  }

  Future<void> deleteMedicamento(int id) async {
    final med = await _dao.getMedicamentoById(id);
    await _imageService.eliminarImagen(med?.imagenUrl);
    await _dao.deleteMedicamento(id);
  }
}
