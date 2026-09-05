import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../../core/services/image_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/app_logger.dart';
import '../../bitacora/data/auto_bitacora_logger.dart';
import '../domain/ganado_domain_constants.dart';
import 'ganado_dao.dart';

class GanadoRepository {
  final GanadoDao _dao;
  final ImageService _imageService;
  final AutoBitacoraLogger? _autoBitacoraLogger;

  GanadoRepository(
    this._dao,
    this._imageService, {
    AutoBitacoraLogger? autoBitacoraLogger,
  }) : _autoBitacoraLogger = autoBitacoraLogger;

  static const _listEq = ListEquality<GanadoData>();

  Stream<List<GanadoData>> getAllGanado() =>
      _dao.watchAllGanado().distinct(_listEq.equals);
  Stream<GanadoData?> getGanadoById(int id) => _dao.getGanadoById(id);
  Stream<List<GanadoData>> searchGanado(String query) =>
      _dao.searchGanado(query);
  Stream<List<GanadoData>> getVacasActivas() => _dao.watchVacasActivas();
  Stream<List<GanadoData>> getTorosActivos() => _dao.watchTorosActivos();
  Future<GanadoData?> getGanadoByArete(String arete) =>
      _dao.getGanadoByArete(arete);

  Stream<EventosSalidaData?> getEventoSalida(int ganadoId) =>
      _dao.watchEventoSalidaByGanadoId(ganadoId);

  Future<int> insertGanado(GanadoCompanion entry) => _dao.insertGanado(entry);
  Future<void> updateGanado(GanadoCompanion entry) => _dao.updateGanado(entry);

  Future<void> saveGanado({
    int? id,
    String? numeroArete,
    String? nombre,
    required String sexo,
    required String tipo,
    String? estado,
    int? madreId,
    int? padreId,
    String? padreNombre,
    String? color,
    String? raza,
    DateTime? fechaNacimiento,
    String? imagenUrl,
    String? notas,
    bool areteBoton = false,
    bool areteBandera = false,
  }) async {
    // --- PASO 1: PROCESAR IMAGEN ---
    String? finalImagePath = imagenUrl;
    if (imagenUrl != null && imagenUrl.isNotEmpty) {
      finalImagePath =
          await _imageService.procesarImagen(imagenUrl) ?? imagenUrl;
    }

    // --- PASO 2: ELIMINAR FOTO ANTIGUA (si se cambió) ---
    if (id != null && id > 0) {
      final oldData = await _dao.getGanadoById(id).first;
      if (oldData != null) {
        final oldImg = oldData.imagenUrl;
        if (oldImg != null && oldImg.isNotEmpty && oldImg != finalImagePath) {
          await _imageService.eliminarImagen(oldImg);
        }
      }
    }

    // --- PASO 3: GUARDAR EN BASE DE DATOS ---
    final entry = GanadoCompanion(
      id: id != null ? Value(id) : const Value.absent(),
      numeroArete: numeroArete != null && numeroArete.isNotEmpty
          ? Value(numeroArete)
          : const Value(null),
      nombre: Value(nombre),
      sexo: Value(sexo),
      tipo: Value(tipo),
      estado: Value(estado ?? GanadoEstado.activo),
      madreId: Value(madreId),
      padreId: Value(padreId),
      padreNombre: Value(padreNombre),
      color: Value(color),
      raza: Value(raza),
      fechaNacimiento: Value(fechaNacimiento),
      imagenUrl: Value(finalImagePath),
      notas: Value(notas),
      fechaRegistro: id == null ? Value(DateTime.now()) : const Value.absent(),
      areteBoton: Value(areteBoton),
      areteBandera: Value(areteBandera),
    );

    if (id == null || id == 0) {
      await _dao.insertGanado(entry);
    } else {
      await _dao.updateGanado(entry);
    }
  }

  Future<void> updateNotas(int id, String notas) =>
      _dao.updateNotasGanado(id, notas);

  Future<void> deleteGanado(int id) async {
    final animal = await _dao.getGanadoById(id).first;
    final historialFotos = await _dao.watchFotosPorAnimal(id).first;

    await _imageService.eliminarImagenesAnimal([
      animal?.imagenUrl,
      ...historialFotos.map((f) => f.fotoPath),
    ]);

    await NotificationService.cancelarPorAnimal(id);
    await _dao.deleteGanado(id);
  }

  Future<void> addFoto(int ganadoId, String path, {String? nota}) async {
    final processedPath = await _imageService.procesarImagen(path) ?? path;
    await _dao.insertFoto(
      GanadoFotosCompanion(
        ganadoId: Value(ganadoId),
        fotoPath: Value(processedPath),
        nota: Value(nota),
        fechaCaptura: Value(DateTime.now()),
      ),
    );
  }

  Stream<List<GanadoFoto>> getFotos(int ganadoId) =>
      _dao.watchFotosPorAnimal(ganadoId);

  Future<void> deleteFotoGaleria(int fotoId) async {
    final foto = await _dao.getFotoById(fotoId);
    if (foto != null) {
      await _imageService.eliminarImagen(foto.fotoPath);
      await _dao.deleteFoto(fotoId);
    }
  }

  Future<void> registrarSalida({
    required int ganadoId,
    required String tipoEvento,
    required DateTime fechaEvento,
    String? observaciones,
    String? tipoVenta,
    double? precioTotal,
    double? pesoFinal,
    double? precioPorKilo,
    String? comprador,
    String? causaMuerte,
  }) async {
    if (!SalidaTipoEvento.esValido(tipoEvento)) {
      throw ArgumentError('Tipo de evento inválido: $tipoEvento');
    }
    if (pesoFinal != null && pesoFinal <= 0) {
      throw ArgumentError('Peso final debe ser mayor a 0');
    }
    if (precioTotal != null && precioTotal < 0) {
      throw ArgumentError('Precio total no puede ser negativo');
    }
    if (precioPorKilo != null && precioPorKilo < 0) {
      throw ArgumentError('Precio por kilo no puede ser negativo');
    }

    late final int eventoSalidaId;
    await _dao.transaction(() async {
      eventoSalidaId = await _dao.insertEventoSalida(
        EventosSalidaCompanion(
          ganadoId: Value(ganadoId),
          tipoEvento: Value(tipoEvento),
          fechaEvento: Value(fechaEvento),
          observaciones: Value(observaciones),
          tipoVenta: Value(tipoVenta),
          precioTotal: Value(precioTotal),
          pesoFinal: Value(pesoFinal),
          precioPorKilo: Value(precioPorKilo),
          comprador: Value(comprador),
          causaMuerte: Value(causaMuerte),
        ),
      );

      final nuevoEstado = tipoEvento == SalidaTipoEvento.venta
          ? GanadoEstado.vendido
          : GanadoEstado.muerto;
      await _dao.updateEstadoGanado(ganadoId, nuevoEstado);
    });

    try {
      await _autoBitacoraLogger?.logSalida(
        eventoSalidaId: eventoSalidaId,
        ganadoId: ganadoId,
        tipoEvento: tipoEvento,
        fechaEvento: fechaEvento,
        observaciones: observaciones,
        tipoVenta: tipoVenta,
        precioTotal: precioTotal,
        comprador: comprador,
        causaMuerte: causaMuerte,
      );
    } catch (e, st) {
      AppLogger.error(e, st, 'GanadoRepository.registrarSalida.bitacora');
      // Nunca bloquear la salida por fallas de bitácora automática.
    }
  }

  Stream<List<Pesaje>> getPesajes(int ganadoId) =>
      _dao.watchPesajesPorAnimal(ganadoId);

  Future<int> agregarPesaje({
    required int ganadoId,
    required double peso,
    required DateTime fecha,
    String? notas,
  }) {
    return _dao.insertPesaje(
      PesajesCompanion(
        ganadoId: Value(ganadoId),
        peso: Value(peso),
        fecha: Value(fecha),
        notas: Value(notas),
      ),
    );
  }

  Future<void> eliminarPesaje(int id) => _dao.deletePesaje(id);

  Future<GanadoData?> getGanadoByIdOnce(int id) => _dao.getGanadoByIdOnce(id);

  Future<List<GanadoData>> getCriasByMadreId(int madreId) =>
      _dao.getCriasByMadreId(madreId);

  Stream<List<GanadoData>> watchCriasByMadreId(int madreId) =>
      _dao.watchCriasByMadreId(madreId);

  Future<void> actualizarPadres({
    required int childId,
    int? madreId,
    int? padreId,
  }) async {
    await _dao.updatePadresOnly(childId, madreId, padreId);
  }

  /// Promueve la madre de becerra a vaca si corresponde.
  /// No hace nada si madreId es null o si la madre no es becerra.
  Future<void> promoverSiBecerra(int? madreId) async {
    if (madreId == null) return;
    final madre = await _dao.getGanadoById(madreId).first;
    if (madre?.tipo.toLowerCase() == 'becerra') {
      await _dao.updateTipo(madreId, 'vaca');
    }
  }
}
