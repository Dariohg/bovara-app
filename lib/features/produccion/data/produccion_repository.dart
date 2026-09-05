import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import 'produccion_dao.dart';

class ProduccionRepository {
  final ProduccionDao _dao;

  ProduccionRepository(this._dao);

  Stream<List<ProduccionLecheData>> getHistorial(int ganadoId) {
    return _dao.getProduccion(ganadoId);
  }

  Stream<Lactancia?> getLactanciaActiva(int ganadoId) {
    return _dao.watchLactanciaActiva(ganadoId);
  }

  Stream<List<ProduccionLecheData>> getHistorialPorLactancia(int lactanciaId) {
    return _dao.getProduccionByLactancia(lactanciaId);
  }

  Stream<List<Lactancia>> getLactancias(int ganadoId) {
    return _dao.watchLactancias(ganadoId);
  }

  Future<List<Lactancia>> getLactanciasOnce(int ganadoId) {
    return _dao.getLactanciasByGanado(ganadoId);
  }

  Future<int> crearLactancia(LactanciasCompanion entry) {
    return _dao.insertLactancia(entry);
  }

  Future<int> iniciarLactanciaManual({
    required int ganadoId,
    required DateTime fechaInicio,
    int? criaId,
    String? nombreReferencia,
    String? notas,
  }) {
    return _dao.iniciarLactanciaManual(
      ganadoId: ganadoId,
      fechaInicio: fechaInicio,
      criaId: criaId,
      nombreReferencia: nombreReferencia,
      notas: notas,
    );
  }

  Future<void> cerrarLactancia({
    required int lactanciaId,
    required DateTime fechaFin,
  }) {
    return _dao.closeLactancia(lactanciaId: lactanciaId, fechaFin: fechaFin);
  }

  Future<void> registrarOrde(int ganadoId, double litros, DateTime fecha) {
    if (litros <= 0) {
      throw ArgumentError('Litros debe ser mayor a 0');
    }
    return _registrarOrdeConLactancia(ganadoId, litros, fecha);
  }

  Future<void> _registrarOrdeConLactancia(
    int ganadoId,
    double litros,
    DateTime fecha,
  ) async {
    final lactanciaId = await _dao.ensureLactanciaParaRegistro(
      ganadoId: ganadoId,
      fechaRegistro: fecha,
    );
    await _dao.insertProduccion(
      ProduccionLecheCompanion(
        ganadoId: Value(ganadoId),
        lactanciaId: Value(lactanciaId),
        litros: Value(litros),
        fecha: Value(fecha),
      ),
    );
  }

  Future<void> eliminarRegistro(int id) => _dao.deleteProduccion(id);

  Future<void> actualizarRegistro({
    required int id,
    required double litros,
    required DateTime fecha,
  }) => _dao.updateProduccion(id: id, fecha: fecha, litros: litros);
}
