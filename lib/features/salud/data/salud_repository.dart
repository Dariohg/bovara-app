import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import '../../../core/services/app_logger.dart';
import '../../../core/database/app_database.dart';
import '../../../core/services/notification_service.dart';
import '../../bitacora/data/auto_bitacora_logger.dart';
import '../../ganado/domain/ganado_extensions.dart';
import 'salud_dao.dart';

enum SaludAlertTipo {
  vacunaPendiente,
  vacunaVencida,
  partoProximo,
  seguimientoPostServicio,
  pesoPendiente,
  ordenaInactiva,
  destete,
  sinServicio,
}

// Modelo para la UI de alertas
class SaludAlert {
  final String titulo;
  final String descripcion;
  final DateTime fecha;
  final SaludAlertTipo tipo;
  final String alertKey;
  final bool dismissible;
  final List<int> notificationIds;
  final String? tipoSanitario;
  final String? producto;
  final int? medicamentoId;
  final String? loteId;
  final List<int> ganadoIds;
  final bool esUrgente;
  final int? ganadoId; // null para alertas de lote
  final bool esLote;

  SaludAlert({
    required this.titulo,
    required this.descripcion,
    required this.fecha,
    required this.tipo,
    required this.alertKey,
    this.dismissible = false,
    this.notificationIds = const [],
    this.tipoSanitario,
    this.producto,
    this.medicamentoId,
    this.loteId,
    this.ganadoIds = const [],
    required this.esUrgente,
    this.ganadoId,
    this.esLote = false,
  });
}

class SaludProductoLoteResumen {
  final String producto;
  final int? medicamentoId;

  const SaludProductoLoteResumen({
    required this.producto,
    required this.medicamentoId,
  });
}

class SaludLoteResumen {
  final String loteKey;
  final String? loteId;
  final DateTime fecha;
  final String tipo;
  final String producto;
  final int? medicamentoId;
  final String? dosis;
  final String? observaciones;
  final DateTime? proximaDosis;
  final int totalAnimales;

  const SaludLoteResumen({
    required this.loteKey,
    required this.loteId,
    required this.fecha,
    required this.tipo,
    required this.producto,
    required this.medicamentoId,
    required this.dosis,
    required this.observaciones,
    required this.proximaDosis,
    required this.totalAnimales,
  });
}

class SaludRepository {
  final SaludDao _dao;
  final AutoBitacoraLogger? _autoBitacoraLogger;

  SaludRepository(this._dao, {AutoBitacoraLogger? autoBitacoraLogger})
    : _autoBitacoraLogger = autoBitacoraLogger;

  String _normalizeProducto(String producto) => producto.trim();

  Stream<List<EventosSanitario>> getHistorial(int ganadoId) =>
      _dao.watchHistorialPorAnimal(ganadoId);
  Stream<List<EventosSanitario>> getHistorialLote(int ganadoId) =>
      _dao.watchHistorialLotePorAnimal(ganadoId);

  Future<List<String>> sugerirProductosLote(String query, String tipo) =>
      _dao.buscarProductosLote(query, tipo);
  Future<List<String>> sugerirProductosGeneral(String query, String tipo) =>
      _dao.buscarProductosIndividuales(query, tipo);

  Future<List<SaludProductoLoteResumen>> getListaProductosLote({
    String? tipo,
  }) async {
    final rows = await _dao.getProductosResumenLote(tipo);
    return rows
        .map(
          (r) => SaludProductoLoteResumen(
            producto: r.producto,
            medicamentoId: r.medicamentoId,
          ),
        )
        .toList();
  }

  Future<List<DateTime>> getFechasDeAplicacionLote({
    required String producto,
    int? medicamentoId,
  }) => _dao.getFechasPorProductoLote(
    producto: _normalizeProducto(producto),
    medicamentoId: medicamentoId,
  );
  Future<List<GanadoData>> getAnimalesVacunados(
    String producto,
    DateTime fecha, {
    int? medicamentoId,
  }) => _dao.getAnimalesPorAplicacion(
    _normalizeProducto(producto),
    fecha,
    medicamentoId: medicamentoId,
  );

  Future<List<SaludLoteResumen>> getLotesAplicacion({String? tipo}) async {
    final rows = await _dao.getLotesAplicacionResumen(tipo);
    return rows
        .map(
          (r) => SaludLoteResumen(
            loteKey: r.loteKey,
            loteId: r.loteId,
            fecha: r.fecha,
            tipo: r.tipo,
            producto: r.producto,
            medicamentoId: r.medicamentoId,
            dosis: r.dosis,
            observaciones: r.observaciones,
            proximaDosis: r.proximaDosis,
            totalAnimales: r.totalAnimales,
          ),
        )
        .toList(growable: false);
  }

  Future<List<GanadoData>> getAnimalesPorLote(SaludLoteResumen lote) {
    return _dao.getAnimalesPorLote(
      loteId: lote.loteId,
      legacyFecha: lote.fecha,
      legacyTipo: lote.tipo,
      legacyProducto: _normalizeProducto(lote.producto),
      legacyMedicamentoId: lote.medicamentoId,
    );
  }

  // --- LÓGICA DE ALERTAS ---
  Future<List<SaludAlert>> obtenerAlertasPendientes() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(const Duration(days: 365));
    final end = today.add(const Duration(days: 60));

    final rows = await _dao.getProximasDosis(start, end);

    final Map<String, Map<int, GanadoData>> agrupados = {};
    final Map<String, DateTime> fechasMap = {};
    final Map<String, String> productosMap = {};
    final Map<String, String> productoKeysMap = {};
    final Map<String, String> tipoSanitarioMap = {};
    final Map<String, String?> loteIdMap = {};
    final Map<String, bool> esLoteMap = {};
    final Map<String, Set<int>> eventoIdsMap = {};

    for (var row in rows) {
      final evento = row.readTable(_dao.eventosSanitarios);
      final animal = row.readTable(_dao.ganado);

      if (evento.proximaDosis == null) continue;

      final fechaKey = DateFormat('yyyy-MM-dd', 'es_MX').format(evento.proximaDosis!);
      final productoKey = evento.medicamentoId != null
          ? 'med:${evento.medicamentoId}'
          : 'txt:${_normalizeProducto(evento.producto)}';
      final loteKey = (evento.loteId ?? '').trim().isNotEmpty
          ? evento.loteId!.trim()
          : 'legacy:$fechaKey|$productoKey';
      final key = evento.esLote
          ? 'lote|$loteKey'
          : 'ind|${animal.id}|$fechaKey|$productoKey';

      if (!agrupados.containsKey(key)) {
        agrupados[key] = <int, GanadoData>{};
        fechasMap[key] = evento.proximaDosis!;
        productosMap[key] = evento.producto;
        productoKeysMap[key] = productoKey;
        tipoSanitarioMap[key] = evento.tipo;
        loteIdMap[key] = evento.loteId;
        esLoteMap[key] = evento.esLote;
        eventoIdsMap[key] = <int>{};
      }

      agrupados[key]![animal.id] = animal;
      eventoIdsMap[key]!.add(evento.id);
    }

    final List<SaludAlert> alertas = [];

    agrupados.forEach((key, animalesMap) {
      final listaAnimales = animalesMap.values.toList();
      final producto = productosMap[key]!;
      final productoKey = productoKeysMap[key] ?? '';
      final tipoSanitarioOriginal = tipoSanitarioMap[key] ?? 'Vacuna';
      final loteId = loteIdMap[key];
      final fecha = fechasMap[key]!;
      final grupoEsLote = esLoteMap[key] ?? false;
      final notificationIds = (eventoIdsMap[key] ?? <int>{}).toList();

      final diasDiferencia = fecha.difference(today).inDays;
      final esUrgente = diasDiferencia <= 3;

      String titulo;
      String desc;
      SaludAlertTipo tipo;
      int? ganadoId;
      bool esLote;

      if (!grupoEsLote) {
        if (diasDiferencia < 0) {
          titulo = 'Vacuna vencida: $producto';
          tipo = SaludAlertTipo.vacunaVencida;
        } else {
          titulo = 'Aplicar $producto';
          tipo = SaludAlertTipo.vacunaPendiente;
        }
        desc = 'Toca a: ${listaAnimales.first.displayTitle()}';
        ganadoId = listaAnimales.first.id;
        esLote = false;
      } else {
        if (diasDiferencia < 0) {
          titulo = 'Vacuna vencida (lote): $producto';
          tipo = SaludAlertTipo.vacunaVencida;
        } else {
          titulo = 'Masiva: $producto';
          tipo = SaludAlertTipo.vacunaPendiente;
        }
        desc =
            "${listaAnimales.length} animal${listaAnimales.length == 1 ? '' : 'es'} pendiente${listaAnimales.length == 1 ? '' : 's'}";
        ganadoId = null;
        esLote = true;
      }

      alertas.add(
        SaludAlert(
          titulo: titulo,
          descripcion: desc,
          fecha: fecha,
          tipo: tipo,
          alertKey: 'vacuna:$key',
          dismissible: true,
          notificationIds: notificationIds,
          tipoSanitario: eventoTipoToTitulo(tipoSanitarioOriginal),
          producto: producto,
          medicamentoId: _medicamentoIdFromProductoKey(productoKey),
          loteId: loteId,
          ganadoIds: listaAnimales.map((a) => a.id).toList(growable: false),
          esUrgente: esUrgente,
          ganadoId: ganadoId,
          esLote: esLote,
        ),
      );
    });

    alertas.sort((a, b) => a.fecha.compareTo(b.fecha));
    return alertas;
  }

  String eventoTipoToTitulo(String tipo) {
    final t = tipo.trim().toLowerCase();
    if (t == 'vacuna') return 'Vacuna';
    if (t == 'desparasitación' || t == 'desparasitacion') {
      return 'Desparasitación';
    }
    if (t == 'vitamina') return 'Vitamina';
    if (t == 'tratamiento') return 'Tratamiento';
    return tipo.trim().isEmpty ? 'Vacuna' : tipo.trim();
  }

  int? _medicamentoIdFromProductoKey(String productoKey) {
    if (!productoKey.startsWith('med:')) return null;
    return int.tryParse(productoKey.substring(4));
  }

  // --- REGISTROS ---
  /// Retorna el ID del evento insertado.
  /// También limpia la proximaDosis del evento anterior para el mismo
  /// animal + producto, cancelando su notificación (Mejora 3).
  Future<int> registrarEvento({
    required int ganadoId,
    required DateTime fecha,
    required String tipo,
    required String producto,
    int? medicamentoId,
    String? dosis,
    String? observaciones,
    DateTime? proximaDosis,
  }) async {
    final productoNormalizado = _normalizeProducto(producto);
    final anterior = await _dao.getUltimoEventoConProximaDosis(
      ganadoId: ganadoId,
      producto: productoNormalizado,
      medicamentoId: medicamentoId,
    );
    if (anterior != null) {
      await NotificationService.cancelar(anterior.id);
      await _dao.clearProximaDosis(anterior.id);
    }

    return _dao.insertEvento(
      EventosSanitariosCompanion(
        ganadoId: Value(ganadoId),
        fecha: Value(fecha),
        tipo: Value(tipo),
        producto: Value(productoNormalizado),
        medicamentoId: Value(medicamentoId),
        dosis: Value(dosis),
        observaciones: Value(observaciones),
        proximaDosis: Value(proximaDosis),
        esLote: const Value(false),
      ),
    );
  }

  Future<List<int>> registrarEventoLote({
    required List<int> ganadoIds,
    required DateTime fecha,
    required String tipo,
    required String producto,
    int? medicamentoId,
    String? dosis,
    String? observaciones,
    DateTime? proximaDosis,
    String? loteId,
    List<int>? ganadoIdsPendientesOriginales,
    bool registradoDesdeAlertaHome = false,
  }) async {
    if (ganadoIds.isEmpty) return [];
    final productoNormalizado = _normalizeProducto(producto);
    final loteRef = _resolveLoteId(
      loteId: loteId,
      fecha: fecha,
      ganadoIds: ganadoIds,
      producto: productoNormalizado,
    );

    for (final id in ganadoIds) {
      final anterior = await _dao.getUltimoEventoConProximaDosis(
        ganadoId: id,
        producto: productoNormalizado,
        medicamentoId: medicamentoId,
      );
      if (anterior != null) {
        await NotificationService.cancelar(anterior.id);
        await _dao.clearProximaDosis(anterior.id);
      }
    }

    final entries = ganadoIds
        .map(
          (id) => EventosSanitariosCompanion(
            ganadoId: Value(id),
            fecha: Value(fecha),
            tipo: Value(tipo),
            producto: Value(productoNormalizado),
            medicamentoId: Value(medicamentoId),
            dosis: Value(dosis),
            observaciones: Value(observaciones),
            proximaDosis: Value(proximaDosis),
            esLote: const Value(true),
            loteId: Value(loteRef),
          ),
        )
        .toList();

    final insertedIds = await _dao.insertEventoLote(entries);
    try {
      await _autoBitacoraLogger?.logVacunacionLote(
        eventoIds: insertedIds,
        ganadoIds: ganadoIds,
        fechaEvento: fecha,
        tipo: tipo,
        producto: productoNormalizado,
        dosis: dosis,
        observaciones: observaciones,
        loteId: loteRef,
        ganadoIdsPendientesOriginales: ganadoIdsPendientesOriginales,
        registradoDesdeAlertaHome: registradoDesdeAlertaHome,
      );
    } catch (e, st) {
      AppLogger.error(e, st, 'SaludRepository.registrarEventoLote.bitacora');
      // Nunca bloquear el registro sanitario por bitácora automática.
    }
    return insertedIds;
  }

  Future<void> eliminarEvento(int id) async {
    await NotificationService.cancelar(id);
    await _dao.deleteEvento(id);
  }

  Future<int> actualizarLote({
    required SaludLoteResumen lote,
    required DateTime fecha,
    required String tipo,
    required String producto,
    required int? medicamentoId,
    String? dosis,
    String? observaciones,
    DateTime? proximaDosis,
  }) {
    return _dao.actualizarLoteAplicacion(
      loteId: lote.loteId,
      legacyFecha: lote.fecha,
      legacyTipo: lote.tipo,
      legacyProducto: _normalizeProducto(lote.producto),
      legacyMedicamentoId: lote.medicamentoId,
      nuevaFecha: fecha,
      nuevoTipo: tipo,
      nuevoProducto: _normalizeProducto(producto),
      nuevoMedicamentoId: medicamentoId,
      nuevaDosis: dosis,
      nuevasObservaciones: observaciones,
      nuevaProximaDosis: proximaDosis,
    );
  }

  Future<int> eliminarLote(SaludLoteResumen lote) {
    return _dao.eliminarLoteAplicacion(
      loteId: lote.loteId,
      legacyFecha: lote.fecha,
      legacyTipo: lote.tipo,
      legacyProducto: _normalizeProducto(lote.producto),
      legacyMedicamentoId: lote.medicamentoId,
    );
  }

  String _resolveLoteId({
    required String? loteId,
    required DateTime fecha,
    required List<int> ganadoIds,
    required String producto,
  }) {
    final clean = loteId?.trim();
    if (clean != null && clean.isNotEmpty) return clean;
    final ids = [...ganadoIds]..sort();
    final productoHash = producto.toLowerCase().codeUnits.fold<int>(
      0,
      (acc, c) => (acc * 31 + c) & 0x7fffffff,
    );
    final nowMicros = DateTime.now().microsecondsSinceEpoch;
    return 'lote_${fecha.millisecondsSinceEpoch}_${ids.length}_${productoHash}_$nowMicros';
  }
}
