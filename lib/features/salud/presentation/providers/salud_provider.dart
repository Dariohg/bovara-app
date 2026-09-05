import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/notification_service.dart';
import '../../../bitacora/presentation/providers/bitacora_provider.dart';
import '../../../reproduccion/domain/reproductive_timeline.dart';
import '../../../../core/services/app_logger.dart';
import '../../data/salud_repository.dart';
export '../../data/salud_repository.dart' show SaludAlert, SaludAlertTipo;
import '../../../ganado/presentation/providers/ganado_providers.dart';
import '../../../ganado/domain/ganado_extensions.dart';

final saludRepositoryProvider = Provider<SaludRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final autoLogger = ref.watch(autoBitacoraLoggerProvider);
  return SaludRepository(db.saludDao, autoBitacoraLogger: autoLogger);
});

final saludHistorialProvider = StreamProvider.autoDispose
    .family<List<EventosSanitario>, int>((ref, ganadoId) {
      final repo = ref.watch(saludRepositoryProvider);
      return repo.getHistorial(ganadoId);
    });

/// Solo eventos de vacunación masiva (esLote = true) — para "Carnet Sanitario"
final saludHistorialLoteProvider = StreamProvider.autoDispose
    .family<List<EventosSanitario>, int>((ref, ganadoId) {
      final repo = ref.watch(saludRepositoryProvider);
      return repo.getHistorialLote(ganadoId);
    });

// ALERTAS
final homeAlertsProvider = FutureProvider.autoDispose<List<SaludAlert>>((
  ref,
) async {
  final repo = ref.watch(saludRepositoryProvider);
  return repo.obtenerAlertasPendientes();
});

const _dismissedAlertsPrefKey = 'home_alerts_dismissed_v1';

final _alertsRefreshTickProvider = StateProvider.autoDispose<int>((ref) => 0);

final alertsActionsProvider = Provider<AlertsActions>((ref) {
  return AlertsActions(ref);
});

class AlertsActions {
  final Ref _ref;
  AlertsActions(this._ref);

  Future<void> dismissFromHome(SaludAlert alert) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_dismissedAlertsPrefKey) ?? <String>[];
    final set = current.toSet();
    set.add(alert.alertKey);
    await prefs.setStringList(_dismissedAlertsPrefKey, set.toList());
    _ref.read(_alertsRefreshTickProvider.notifier).state++;
  }

  Future<void> markDone(
    SaludAlert alert, {
    List<int>? ganadoIdsOverride,
  }) async {
    if (!alert.dismissible) return;
    if (alert.tipo == SaludAlertTipo.vacunaPendiente ||
        alert.tipo == SaludAlertTipo.vacunaVencida) {
      final repo = _ref.read(saludRepositoryProvider);
      final ganadoIds = (ganadoIdsOverride ?? alert.ganadoIds).toSet().toList(
        growable: false,
      );
      final producto = alert.producto;
      if (ganadoIds.isEmpty || producto == null || producto.trim().isEmpty) {
        throw StateError(
          'No se pudo registrar la vacuna desde la alerta: faltan datos.',
        );
      }
      final tipo = alert.tipoSanitario?.trim().isNotEmpty == true
          ? alert.tipoSanitario!.trim()
          : 'Vacuna';
      final observacion =
          'Registro creado desde alerta de inicio (${alert.alertKey}).';
      if (alert.esLote || ganadoIds.length > 1) {
        await repo.registrarEventoLote(
          ganadoIds: ganadoIds,
          fecha: DateTime.now(),
          tipo: tipo,
          producto: producto,
          medicamentoId: alert.medicamentoId,
          observaciones: observacion,
          ganadoIdsPendientesOriginales: alert.ganadoIds,
          registradoDesdeAlertaHome: true,
        );
      } else {
        await repo.registrarEvento(
          ganadoId: ganadoIds.first,
          fecha: DateTime.now(),
          tipo: tipo,
          producto: producto,
          medicamentoId: alert.medicamentoId,
          observaciones: observacion,
        );
      }
      // En vacunas no ocultamos por preferencia: se resuelve por datos.
      // Si quedan animales pendientes, la alerta seguirá visible.
      final prefs = await SharedPreferences.getInstance();
      final current =
          prefs.getStringList(_dismissedAlertsPrefKey) ?? <String>[];
      if (current.contains(alert.alertKey)) {
        final updated = current.where((k) => k != alert.alertKey).toList();
        await prefs.setStringList(_dismissedAlertsPrefKey, updated);
      }
      _ref.read(_alertsRefreshTickProvider.notifier).state++;
      return;
    }
    for (final id in alert.notificationIds) {
      try {
        await NotificationService.cancelar(id);
      } catch (_) {
        // No bloqueamos marcado manual por fallas de notificación.
      }
    }
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_dismissedAlertsPrefKey) ?? <String>[];
    final set = current.toSet();
    set.add(alert.alertKey);
    await prefs.setStringList(_dismissedAlertsPrefKey, set.toList());
    _ref.read(_alertsRefreshTickProvider.notifier).state++;
  }
}

/// Alertas unificadas: vacunas próximas + partos próximos (30 días), ordenadas por fecha.
/// Usa StreamController + Timer para control explícito del ciclo de vida — evita el
/// leak de Stream.periodic que nunca se cancela cuando el provider se dispone.
final alertasActivasProvider = StreamProvider.autoDispose<List<SaludAlert>>((
  ref,
) {
  final saludRepo = ref.watch(saludRepositoryProvider);
  final db = ref.watch(appDatabaseProvider);
  ref.watch(_alertsRefreshTickProvider);

  const postServiceMinDays = 18;
  const postServiceFlexibleMaxDays = 30;

  DateTime dayOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);
  int daysBetween(DateTime from, DateTime to) =>
      dayOnly(to).difference(dayOnly(from)).inDays;

  Future<List<SaludAlert>> buildAlertas() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end30 = today.add(const Duration(days: 30));

    final allGanado = await db.ganadoDao.getAllGanado();
    final ganadoActivos = allGanado.where((g) => g.estado == 'activo').toList();
    final ganadoById = {for (final g in allGanado) g.id: g};
    final prefs = await SharedPreferences.getInstance();
    final dismissed =
        (prefs.getStringList(_dismissedAlertsPrefKey) ?? <String>[]).toSet();

    final vacunas = await saludRepo.obtenerAlertasPendientes();
    final partosRaw = await db.reproduccionDao.getProximosPartos(today, end30);
    final partos = partosRaw.map((e) {
      final fecha = e.fechaProbableParto!;
      final diff = daysBetween(today, fecha);
      final esUrgente = diff <= 7;
      final animal = ganadoById[e.ganadoId];
      final nombre = animal?.displayTitle() ?? 'Animal #${e.ganadoId}';
      return SaludAlert(
        titulo: diff <= 0 ? 'Parto hoy' : 'Parto en $diff días',
        descripcion: nombre,
        fecha: fecha,
        tipo: SaludAlertTipo.partoProximo,
        alertKey:
            'parto:${e.ganadoId}:${fecha.year}-${fecha.month}-${fecha.day}',
        esUrgente: esUrgente,
        ganadoId: e.ganadoId,
      );
    }).toList();

    // Reproducción: revisión post-servicio por ventana.
    final reproAll = await db.reproduccionDao.watchAll().first;
    final reproByGanado = <int, List<EventosReproductivo>>{};
    for (final e in reproAll) {
      reproByGanado
          .putIfAbsent(e.ganadoId, () => <EventosReproductivo>[])
          .add(e);
    }
    final reproduccionAlerts = <SaludAlert>[];
    for (final g in ganadoActivos) {
      if (!g.permiteReproduccion) continue;
      final eventos = reproByGanado[g.id] ?? const <EventosReproductivo>[];
      if (eventos.isEmpty) continue;

      final timeline = buildReproductiveTimeline(
        eventos: eventos,
        crias: const <GanadoData>[],
        now: today,
      );
      final pregunta = timeline.preguntaPendiente;
      if (pregunta == null) continue;
      if (pregunta.type != ReproPromptType.serviceOutcome &&
          pregunta.type != ReproPromptType.pregnancyCheck) {
        continue;
      }

      final servicios =
          eventos.where((e) {
            final tipo = e.tipoEvento.toLowerCase();
            return tipo == 'monta' || tipo == 'inseminacion';
          }).toList()..sort((a, b) {
            final cmp = b.fechaEvento.compareTo(a.fechaEvento);
            if (cmp != 0) return cmp;
            return b.id.compareTo(a.id);
          });
      if (servicios.isEmpty) continue;

      final ultimoServicio = servicios.first.fechaEvento;
      final dias = daysBetween(ultimoServicio, today);
      if (dias < postServiceMinDays) continue;

      final esVentanaRetorno = dias <= postServiceFlexibleMaxDays;
      final dueDate = dayOnly(ultimoServicio.add(const Duration(days: 21)));
      reproduccionAlerts.add(
        SaludAlert(
          titulo: esVentanaRetorno
              ? 'Revisión post-servicio'
              : 'Confirmar si quedó preñada',
          descripcion:
              '${g.displayTitle()} • Han pasado $dias días desde el último servicio',
          fecha: dueDate,
          tipo: SaludAlertTipo.seguimientoPostServicio,
          alertKey:
              'post_servicio:${g.id}:${ultimoServicio.year}-${ultimoServicio.month}-${ultimoServicio.day}',
          dismissible: true,
          esUrgente: !esVentanaRetorno,
          ganadoId: g.id,
        ),
      );
    }

    // Becerros/becerras en edad de destete (7-8 meses)
    final desteteAlerts = <SaludAlert>[];
    for (final g in ganadoActivos) {
      final tipo = g.tipo.toLowerCase();
      if (tipo != 'becerro' && tipo != 'becerra' && tipo != 'torito') continue;
      if (g.fechaNacimiento == null) continue;
      final edadMeses = (today.difference(g.fechaNacimiento!).inDays / 30.44).floor();
      if (edadMeses >= 7 && edadMeses <= 10) {
        desteteAlerts.add(SaludAlert(
          titulo: edadMeses >= 8 ? 'Destete recomendado' : 'Próximo a destete',
          descripcion: '${g.displayTitle()} tiene $edadMeses meses',
          fecha: g.fechaNacimiento!.add(const Duration(days: 240)), // ~8 meses
          tipo: SaludAlertTipo.destete,
          alertKey: 'destete:${g.id}',
          dismissible: true,
          esUrgente: edadMeses >= 8,
          ganadoId: g.id,
        ));
      }
    }

    // Animales sin pesar en más de 60 días
    final pesoAlerts = <SaludAlert>[];
    final allPesajes = await db.ganadoDao.getAllPesajes();
    final ultimoPesajePorAnimal = <int, DateTime>{};
    for (final p in allPesajes) {
      final existing = ultimoPesajePorAnimal[p.ganadoId];
      if (existing == null || p.fecha.isAfter(existing)) {
        ultimoPesajePorAnimal[p.ganadoId] = p.fecha;
      }
    }
    for (final g in ganadoActivos) {
      final ultimoPesaje = ultimoPesajePorAnimal[g.id];
      if (ultimoPesaje == null) {
        // Si nunca ha sido pesado y tiene más de 30 días de registro
        final diasRegistrado = today.difference(g.fechaRegistro).inDays;
        if (diasRegistrado > 60) {
          pesoAlerts.add(SaludAlert(
            titulo: 'Sin pesajes registrados',
            descripcion: '${g.displayTitle()} nunca ha sido pesado',
            fecha: g.fechaRegistro.add(const Duration(days: 60)),
            tipo: SaludAlertTipo.pesoPendiente,
            alertKey: 'peso_pendiente:${g.id}',
            dismissible: true,
            esUrgente: false,
            ganadoId: g.id,
          ));
        }
      } else {
        final diasSinPesar = today.difference(ultimoPesaje).inDays;
        if (diasSinPesar > 60) {
          pesoAlerts.add(SaludAlert(
            titulo: 'Pesaje pendiente',
            descripcion: '${g.displayTitle()} • $diasSinPesar días sin pesar',
            fecha: ultimoPesaje.add(const Duration(days: 60)),
            tipo: SaludAlertTipo.pesoPendiente,
            alertKey: 'peso_pendiente:${g.id}',
            dismissible: true,
            esUrgente: diasSinPesar > 90,
            ganadoId: g.id,
          ));
        }
      }
    }

    // Vacas sin servicio >90 días después de su último parto
    final sinServicioAlerts = <SaludAlert>[];
    for (final g in ganadoActivos) {
      if (!g.permiteReproduccion) continue;
      final eventos = reproByGanado[g.id] ?? const <EventosReproductivo>[];
      if (eventos.isEmpty) continue;

      // Find last parto
      final partosList = eventos.where((e) => e.tipoEvento.toLowerCase() == 'parto').toList();
      if (partosList.isEmpty) continue;
      partosList.sort((a, b) => b.fechaEvento.compareTo(a.fechaEvento));
      final ultimoParto = partosList.first;

      // Check if there's a service after the last parto
      final serviciosPosterior = eventos.where((e) {
        final tipo = e.tipoEvento.toLowerCase();
        return (tipo == 'monta' || tipo == 'inseminacion') &&
               e.fechaEvento.isAfter(ultimoParto.fechaEvento);
      }).toList();

      if (serviciosPosterior.isEmpty) {
        final diasSinServicio = daysBetween(ultimoParto.fechaEvento, today);
        if (diasSinServicio > 90) {
          sinServicioAlerts.add(SaludAlert(
            titulo: 'Vaca sin servicio',
            descripcion: '${g.displayTitle()} • $diasSinServicio días desde el último parto',
            fecha: ultimoParto.fechaEvento.add(const Duration(days: 90)),
            tipo: SaludAlertTipo.sinServicio,
            alertKey: 'sin_servicio:${g.id}:${ultimoParto.id}',
            dismissible: true,
            esUrgente: diasSinServicio > 120,
            ganadoId: g.id,
          ));
        }
      }
    }

    final allAlerts = <SaludAlert>[
      ...vacunas,
      ...partos,
      ...reproduccionAlerts,
      ...desteteAlerts,
      ...pesoAlerts,
      ...sinServicioAlerts,
    ];
    final activeKeys = allAlerts.map((a) => a.alertKey).toSet();
    if (!dismissed.every(activeKeys.contains)) {
      final pruned = dismissed.where(activeKeys.contains).toList();
      await prefs.setStringList(_dismissedAlertsPrefKey, pruned);
    }
    final filtered = allAlerts
        .where((a) => !dismissed.contains(a.alertKey))
        .toList(growable: false);
    filtered.sort((a, b) {
      if (a.esUrgente != b.esUrgente) return a.esUrgente ? -1 : 1;
      final cmp = a.fecha.compareTo(b.fecha);
      if (cmp != 0) return cmp;
      return a.titulo.compareTo(b.titulo);
    });
    return filtered;
  }

  final controller = StreamController<List<SaludAlert>>();
  Timer? timer;
  Timer? debounceTimer;
  final subscriptions = <StreamSubscription<dynamic>>[];
  bool isComputing = false;
  bool needsRecompute = false;

  void emit() {
    if (controller.isClosed) return;
    if (isComputing) {
      needsRecompute = true;
      return;
    }
    isComputing = true;
    buildAlertas()
        .then((data) {
          if (!controller.isClosed) controller.add(data);
        })
        .catchError((e, s) {
          AppLogger.error(e, s, 'alertasActivasProvider');
          if (!controller.isClosed) controller.addError(e, s);
        })
        .whenComplete(() {
          isComputing = false;
          if (needsRecompute && !controller.isClosed) {
            needsRecompute = false;
            emit();
          }
        });
  }

  void scheduleEmit([Duration delay = const Duration(milliseconds: 180)]) {
    if (controller.isClosed) return;
    debounceTimer?.cancel();
    debounceTimer = Timer(delay, emit);
  }

  // Emitir inmediatamente al suscribirse
  emit();

  // Reaccionar a cambios de tablas clave.
  subscriptions.add(db.saludDao.watchAll().listen(
    (_) => scheduleEmit(),
    onError: (e, st) => AppLogger.error(e, st, 'alertasActivas.saludStream'),
  ));
  subscriptions.add(
    db.reproduccionDao.watchAll().listen(
      (_) => scheduleEmit(),
      onError: (e, st) => AppLogger.error(e, st, 'alertasActivas.reproduccionStream'),
    ),
  );
  subscriptions.add(
    db.ganadoDao.watchAllGanado().listen(
      (_) => scheduleEmit(),
      onError: (e, st) => AppLogger.error(e, st, 'alertasActivas.ganadoStream'),
    ),
  );

  // Refrescar cada 5 minutos sin depender del stream del hato
  timer = Timer.periodic(const Duration(minutes: 5), (_) => scheduleEmit());

  ref.onDispose(() {
    timer?.cancel();
    debounceTimer?.cancel();
    for (final sub in subscriptions) {
      sub.cancel();
    }
    controller.close();
  });

  return controller.stream;
});

// SUGERENCIAS
final sugerenciasLoteProvider = FutureProvider.autoDispose
    .family<List<String>, ({String query, String tipo})>((ref, params) async {
      if (params.query.isEmpty) return [];
      return ref
          .watch(saludRepositoryProvider)
          .sugerirProductosLote(params.query, params.tipo);
    });

final sugerenciasGeneralProvider = FutureProvider.autoDispose
    .family<List<String>, ({String query, String tipo})>((ref, params) async {
      if (params.query.isEmpty) return [];
      return ref
          .watch(saludRepositoryProvider)
          .sugerirProductosGeneral(params.query, params.tipo);
    });

// AGRUPACIÓN PARA VACUNACIÓN MASIVA
/// Pre-computa el mapa de animales activos agrupados por tipo.
/// Usado por BatchHealthEventScreen para evitar recalcular en cada build.
final ganadoAgrupadoBatchProvider =
    Provider.autoDispose<Map<String, List<GanadoData>>>((ref) {
      final ganado = ref.watch(allGanadoProvider).value ?? [];
      final activeGanado = ganado.where((a) => a.estado == 'activo').toList();
      return activeGanado.groupByType();
    });

// REPORTES
final reporteProductosLoteProvider = FutureProvider.autoDispose
    .family<List<SaludProductoLoteResumen>, String?>((ref, tipoFilter) async {
      return ref
          .watch(saludRepositoryProvider)
          .getListaProductosLote(tipo: tipoFilter);
    });

final reporteFechasLoteProvider = FutureProvider.autoDispose
    .family<List<DateTime>, ({String producto, int? medicamentoId})>((
      ref,
      params,
    ) async {
      return ref
          .watch(saludRepositoryProvider)
          .getFechasDeAplicacionLote(
            producto: params.producto,
            medicamentoId: params.medicamentoId,
          );
    });

final reporteAnimalesProvider = FutureProvider.autoDispose
    .family<
      List<GanadoData>,
      ({String producto, int? medicamentoId, DateTime fecha})
    >((ref, params) async {
      return ref
          .watch(saludRepositoryProvider)
          .getAnimalesVacunados(
            params.producto,
            params.fecha,
            medicamentoId: params.medicamentoId,
          );
    });

final reporteLotesProvider = FutureProvider.autoDispose
    .family<List<SaludLoteResumen>, String?>((ref, tipoFilter) async {
      return ref
          .watch(saludRepositoryProvider)
          .getLotesAplicacion(tipo: tipoFilter);
    });

final reporteAnimalesLoteProvider = FutureProvider.autoDispose
    .family<List<GanadoData>, SaludLoteResumen>((ref, lote) async {
      return ref.watch(saludRepositoryProvider).getAnimalesPorLote(lote);
    });
