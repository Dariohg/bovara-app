import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'reproduccion_dao.dart';
import '../../../core/database/app_database.dart';
import '../../../core/services/notification_service.dart';
import '../../bitacora/data/auto_bitacora_logger.dart';

class ReproduccionRepository {
  final ReproduccionDao _dao;
  final AutoBitacoraLogger? _autoBitacoraLogger;

  ReproduccionRepository(this._dao, {AutoBitacoraLogger? autoBitacoraLogger})
    : _autoBitacoraLogger = autoBitacoraLogger;

  Stream<List<EventosReproductivo>> getHistorial(int ganadoId) =>
      _dao.watchHistorialPorAnimal(ganadoId);

  Future<int> saveEvento({
    int? id,
    required int ganadoId,
    required String tipoEvento,
    required DateTime fechaEvento,
    String? resultado,
    DateTime? fechaProbableParto,
    String? observaciones,
  }) async {
    final entry = EventosReproductivosCompanion(
      id: id != null ? Value(id) : const Value.absent(),
      ganadoId: Value(ganadoId),
      tipoEvento: Value(tipoEvento),
      fechaEvento: Value(fechaEvento),
      resultado: Value(resultado),
      fechaProbableParto: Value(fechaProbableParto),
      observaciones: Value(observaciones),
    );

    late final int eventId;
    if (id == null) {
      eventId = await _dao.insertEvento(entry);
    } else {
      await _dao.updateEvento(entry);
      eventId = id;
    }

    try {
      await _autoBitacoraLogger?.logReproduccionResultado(
        eventoId: eventId,
        ganadoId: ganadoId,
        tipoEvento: tipoEvento,
        fechaEvento: fechaEvento,
        observaciones: observaciones,
      );
    } catch (_) {
      // Nunca bloquear el flujo principal por bitácora automática.
    }

    return eventId;
  }

  Future<void> deleteEvento(int id) async {
    final evento = await _dao.getEventoById(id);
    if (evento == null) return;

    await _dao.deleteEvento(id);
    await _reprogramarNotificacionesParto(evento.ganadoId);
  }

  Future<void> deleteProceso({
    required int ganadoId,
    required List<int> eventoIds,
  }) async {
    if (eventoIds.isEmpty) return;
    await _dao.deleteEventosByIds(eventoIds);
    await _reprogramarNotificacionesParto(ganadoId);
  }

  Future<void> cerrarProcesoManual({
    required int ganadoId,
    DateTime? fecha,
    String? observaciones,
  }) async {
    final fechaEvento = fecha ?? DateTime.now();
    await saveEvento(
      ganadoId: ganadoId,
      tipoEvento: 'cierre_manual',
      fechaEvento: fechaEvento,
      observaciones: observaciones,
    );
    await _reprogramarNotificacionesParto(ganadoId);
  }

  Future<void> iniciarProceso({
    required int ganadoId,
    required String eventoInicial,
    required DateTime fechaEvento,
    String? observaciones,
  }) async {
    if (eventoInicial == 'celo') {
      await saveEvento(
        ganadoId: ganadoId,
        tipoEvento: 'celo',
        fechaEvento: fechaEvento,
        observaciones: observaciones,
      );
      return;
    }

    if (eventoInicial == 'monta' || eventoInicial == 'inseminacion') {
      await saveEvento(
        ganadoId: ganadoId,
        tipoEvento: eventoInicial,
        fechaEvento: fechaEvento,
        resultado: 'pendiente',
        fechaProbableParto: fechaEvento.add(const Duration(days: 283)),
        observaciones: observaciones,
      );
    }
  }

  Future<void> aplicarAccionGuiada({
    required int ganadoId,
    required String actionId,
    DateTime? fecha,
    String? observaciones,
  }) async {
    final when = fecha ?? DateTime.now();

    switch (actionId) {
      case 'registrar_monta':
      case 'nuevo_servicio_monta':
        await saveEvento(
          ganadoId: ganadoId,
          tipoEvento: 'monta',
          fechaEvento: when,
          resultado: 'pendiente',
          fechaProbableParto: when.add(const Duration(days: 283)),
          observaciones: observaciones,
        );
        break;
      case 'registrar_inseminacion':
      case 'nuevo_servicio_inseminacion':
        await saveEvento(
          ganadoId: ganadoId,
          tipoEvento: 'inseminacion',
          fechaEvento: when,
          resultado: 'pendiente',
          fechaProbableParto: when.add(const Duration(days: 283)),
          observaciones: observaciones,
        );
        break;
      case 'volvio_celo':
        await saveEvento(
          ganadoId: ganadoId,
          tipoEvento: 'celo',
          fechaEvento: when,
          observaciones: observaciones,
        );
        break;
      case 'servicio_exitoso':
      case 'confirmar_prenada':
        await saveEvento(
          ganadoId: ganadoId,
          tipoEvento: 'palpacion',
          fechaEvento: when,
          resultado: 'preñada',
          observaciones: observaciones,
        );
        break;
      case 'confirmar_vacia':
        await saveEvento(
          ganadoId: ganadoId,
          tipoEvento: 'palpacion',
          fechaEvento: when,
          resultado: 'vacia',
          observaciones: observaciones,
        );
        break;
      default:
        return;
    }

    await _reprogramarNotificacionesParto(ganadoId);
  }

  Future<void> _reprogramarNotificacionesParto(int ganadoId) async {
    try {
      await NotificationService.cancelarPorAnimal(ganadoId);
    } catch (_) {
      // No bloqueamos el flujo por fallas de plugin/notificaciones.
    }

    final eventos = await _dao.watchHistorialPorAnimal(ganadoId).first;
    final fechaParto = _calcularSiguienteParto(eventos);
    if (fechaParto == null) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final aviso7Dias = fechaParto.subtract(const Duration(days: 7));
    if (aviso7Dias.isAfter(today)) {
      try {
        await NotificationService.programar(
          id: ganadoId * 1000 + 100,
          titulo: 'Parto proximo en 7 dias',
          cuerpo:
              'Prepara el area: parto estimado el ${DateFormat('dd/MM/yyyy', 'es_MX').format(fechaParto)}',
          fecha: aviso7Dias,
        );
      } catch (_) {
        // Non-blocking: notification plugin may fail on some devices.
      }
    }

    if (fechaParto.isAfter(today)) {
      try {
        await NotificationService.programar(
          id: ganadoId * 1000 + 101,
          titulo: 'Parto programado para hoy',
          cuerpo: 'Fecha estimada de parto. Revisa al animal.',
          fecha: fechaParto,
        );
      } catch (_) {
        // Non-blocking: notification plugin may fail on some devices.
      }
    }
  }

  DateTime? _calcularSiguienteParto(List<EventosReproductivo> eventos) {
    final ordenados = [...eventos]
      ..sort((a, b) {
        final cmp = a.fechaEvento.compareTo(b.fechaEvento);
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });

    DateTime? candidata;
    for (final e in ordenados) {
      final tipo = e.tipoEvento.toLowerCase();
      if ((tipo == 'monta' || tipo == 'inseminacion') &&
          e.fechaProbableParto != null) {
        candidata = e.fechaProbableParto;
        continue;
      }

      if (tipo == 'palpacion' && (e.resultado ?? '').toLowerCase() == 'vacia') {
        candidata = null;
        continue;
      }

      if (tipo == 'parto' || tipo == 'aborto') {
        candidata = null;
      }
    }

    if (candidata == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (!candidata.isAfter(today)) return null;
    return candidata;
  }
}
