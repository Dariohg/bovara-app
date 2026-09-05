import '../../../core/database/app_database.dart';
import 'calendario_event.dart';

class CalendarioRepository {
  final AppDatabase _db;

  CalendarioRepository(this._db);

  /// Loads all calendar events for the given month from every source.
  Future<List<CalendarioEvent>> getEventosPorMes(DateTime mes) async {
    final inicio = DateTime(mes.year, mes.month);
    final fin = DateTime(mes.year, mes.month + 1, 0, 23, 59, 59);

    bool enRango(DateTime fecha) =>
        !fecha.isBefore(inicio) && !fecha.isAfter(fin);

    // Cargar ganado para lookup de nombres
    final ganadoList = await _db.ganadoDao.getAllGanado();
    final ganadoMap = {for (final g in ganadoList) g.id: g};

    final eventos = <CalendarioEvent>[];

    // 1. Eventos sanitarios
    final sanitarios = await _db.saludDao.getAll();
    for (final e in sanitarios) {
      if (!enRango(e.fecha)) continue;
      final g = ganadoMap[e.ganadoId];
      eventos.add(CalendarioEvent(
        fecha: e.fecha,
        titulo: '${e.tipo}: ${e.producto}',
        subtitulo: e.dosis != null ? 'Dosis: ${e.dosis}' : e.observaciones,
        categoria: _categoriaSanitaria(e.tipo),
        ganadoId: e.ganadoId,
        ganadoNombre: g?.nombre,
        ganadoArete: g?.numeroArete,
      ));
    }

    // 2. Proximas dosis programadas que caen en este mes
    final proximasDosis = await _db.saludDao.getProximasDosis(inicio, fin);
    for (final row in proximasDosis) {
      final evento = row.readTable(_db.eventosSanitarios);
      final g = ganadoMap[evento.ganadoId];
      if (evento.proximaDosis == null) continue;
      eventos.add(CalendarioEvent(
        fecha: evento.proximaDosis!,
        titulo: 'Proxima dosis: ${evento.producto}',
        subtitulo: 'Programada',
        categoria: _categoriaSanitaria(evento.tipo),
        ganadoId: evento.ganadoId,
        ganadoNombre: g?.nombre,
        ganadoArete: g?.numeroArete,
      ));
    }

    // 3. Eventos reproductivos
    final reproductivos = await _db.reproduccionDao.getAll();
    for (final e in reproductivos) {
      if (!enRango(e.fechaEvento)) continue;
      final g = ganadoMap[e.ganadoId];
      final esParto = e.tipoEvento.toLowerCase() == 'parto';
      eventos.add(CalendarioEvent(
        fecha: e.fechaEvento,
        titulo: _displayTipoRepro(e.tipoEvento),
        subtitulo: e.resultado != null
            ? 'Resultado: ${e.resultado}'
            : e.observaciones,
        categoria:
            esParto ? EventoCategoria.parto : EventoCategoria.reproduccion,
        ganadoId: e.ganadoId,
        ganadoNombre: g?.nombre,
        ganadoArete: g?.numeroArete,
      ));
    }

    // 4. Partos estimados que caen en este mes
    final partosEstimados =
        await _db.reproduccionDao.getProximosPartos(inicio, fin);
    for (final e in partosEstimados) {
      final g = ganadoMap[e.ganadoId];
      if (e.fechaProbableParto == null) continue;
      eventos.add(CalendarioEvent(
        fecha: e.fechaProbableParto!,
        titulo: 'Parto estimado',
        subtitulo: 'Fecha probable de parto',
        categoria: EventoCategoria.parto,
        ganadoId: e.ganadoId,
        ganadoNombre: g?.nombre,
        ganadoArete: g?.numeroArete,
      ));
    }

    // 5. Pesajes
    final pesajes = await _db.ganadoDao.getAllPesajes();
    for (final e in pesajes) {
      if (!enRango(e.fecha)) continue;
      final g = ganadoMap[e.ganadoId];
      eventos.add(CalendarioEvent(
        fecha: e.fecha,
        titulo: 'Pesaje: ${e.peso} kg',
        categoria: EventoCategoria.pesaje,
        ganadoId: e.ganadoId,
        ganadoNombre: g?.nombre,
        ganadoArete: g?.numeroArete,
      ));
    }

    // 6. Bitacora
    final bitacoraNotas = await _db.bitacoraDao.getAllNotas();
    for (final e in bitacoraNotas) {
      if (!enRango(e.fechaCreacion)) continue;
      eventos.add(CalendarioEvent(
        fecha: e.fechaCreacion,
        titulo: e.titulo,
        subtitulo: e.contenido.length > 80
            ? '${e.contenido.substring(0, 80)}...'
            : e.contenido,
        categoria: EventoCategoria.bitacora,
      ));
    }

    // 7. Eventos de salida — batch query instead of per-animal N+1
    final allEventosSalida = await _db.ganadoDao.getAllEventosSalida();
    final salidaByGanadoId = <int, EventosSalidaData>{};
    for (final es in allEventosSalida) {
      salidaByGanadoId[es.ganadoId] = es;
    }
    for (final g in ganadoList) {
      if (g.estado != 'vendido' && g.estado != 'muerto') continue;
      final salidaEvento = salidaByGanadoId[g.id];
      if (salidaEvento == null || !enRango(salidaEvento.fechaEvento)) continue;
      eventos.add(CalendarioEvent(
        fecha: salidaEvento.fechaEvento,
        titulo: 'Salida: ${salidaEvento.tipoEvento}',
        subtitulo: salidaEvento.observaciones,
        categoria: EventoCategoria.salida,
        ganadoId: g.id,
        ganadoNombre: g.nombre,
        ganadoArete: g.numeroArete,
      ));
    }

    eventos.sort((a, b) => a.fecha.compareTo(b.fecha));
    return eventos;
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  static EventoCategoria _categoriaSanitaria(String tipo) {
    switch (tipo.trim().toLowerCase()) {
      case 'vacuna':
        return EventoCategoria.vacunacion;
      case 'desparasitacion':
      case 'desparasitación':
        return EventoCategoria.desparasitacion;
      case 'vitamina':
        return EventoCategoria.vitamina;
      default:
        return EventoCategoria.tratamiento;
    }
  }

  static String _displayTipoRepro(String tipo) {
    switch (tipo.trim().toLowerCase()) {
      case 'celo':
        return 'Celo detectado';
      case 'monta':
        return 'Monta natural';
      case 'inseminacion':
      case 'inseminación':
        return 'Inseminacion artificial';
      case 'palpacion':
      case 'palpación':
        return 'Palpacion';
      case 'parto':
        return 'Parto';
      case 'aborto':
        return 'Aborto';
      default:
        return tipo;
    }
  }
}
