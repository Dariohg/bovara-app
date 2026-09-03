import '../../../core/database/app_database.dart';

enum ReproCycleOutcome {
  abierto,
  retornoCelo,
  vaciaConfirmada,
  partoExitoso,
  aborto,
  cierreManual,
}

enum ReproPhaseKind {
  celo,
  monta,
  inseminacion,
  palpacionPrenada,
  palpacionVacia,
  parto,
  aborto,
  retornoCelo,
  preniezProbable,
  cierreManual,
  observacion,
}

enum ReproPromptType { chooseService, serviceOutcome, pregnancyCheck }

class ReproGuidedAction {
  final String id;
  final String label;

  const ReproGuidedAction({required this.id, required this.label});
}

class ReproPendingQuestion {
  final ReproPromptType type;
  final String question;
  final String helpText;
  final List<ReproGuidedAction> actions;

  const ReproPendingQuestion({
    required this.type,
    required this.question,
    required this.helpText,
    required this.actions,
  });
}

class ReproTimelinePhase {
  final ReproPhaseKind kind;
  final DateTime fecha;
  final String titulo;
  final String? detalle;
  final int? eventoId;
  final bool sintetico;

  const ReproTimelinePhase({
    required this.kind,
    required this.fecha,
    required this.titulo,
    this.detalle,
    this.eventoId,
    this.sintetico = false,
  });
}

class ReproCycle {
  final int numero;
  final DateTime inicio;
  final DateTime? fin;
  final ReproCycleOutcome outcome;
  final List<ReproTimelinePhase> fases;
  final List<GanadoData> criasNacimiento;
  final List<int> eventoIds;

  const ReproCycle({
    required this.numero,
    required this.inicio,
    required this.fin,
    required this.outcome,
    required this.fases,
    required this.criasNacimiento,
    required this.eventoIds,
  });

  bool get cerrado => outcome != ReproCycleOutcome.abierto;
}

class ReproCurrentStatus {
  final String titulo;
  final String detalle;
  final DateTime fechaBase;
  final DateTime? fechaSiguienteSugerida;

  const ReproCurrentStatus({
    required this.titulo,
    required this.detalle,
    required this.fechaBase,
    this.fechaSiguienteSugerida,
  });
}

class ReproductiveTimeline {
  final List<ReproCycle> ciclos;
  final ReproCurrentStatus? estadoActual;
  final ReproPendingQuestion? preguntaPendiente;
  final bool puedeIniciarNuevoProceso;
  final DateTime? bloqueoHasta;

  const ReproductiveTimeline({
    required this.ciclos,
    this.estadoActual,
    this.preguntaPendiente,
    this.puedeIniciarNuevoProceso = true,
    this.bloqueoHasta,
  });

  ReproCycle? get procesoActual {
    for (final c in ciclos) {
      if (!c.cerrado) return c;
    }
    return null;
  }
}

class ReproCycleConfig {
  final int retornoCeloMinDias;
  final int retornoCeloMaxDias;
  final int retornoCeloMaxFlexibleDias;
  final int preniezProbableDespuesDeDias;
  final int bloqueoPostpartoDias;
  final int ventanaCriaAntesPartoDias;
  final int ventanaCriaDespuesPartoDias;

  const ReproCycleConfig({
    this.retornoCeloMinDias = 18,
    this.retornoCeloMaxDias = 24,
    this.retornoCeloMaxFlexibleDias = 30,
    this.preniezProbableDespuesDeDias = 25,
    this.bloqueoPostpartoDias = 40,
    this.ventanaCriaAntesPartoDias = 3,
    this.ventanaCriaDespuesPartoDias = 15,
  });
}

ReproductiveTimeline buildReproductiveTimeline({
  required List<EventosReproductivo> eventos,
  required List<GanadoData> crias,
  DateTime? now,
  ReproCycleConfig config = const ReproCycleConfig(),
}) {
  final fechaCorte = now ?? DateTime.now();
  final ordenados = [...eventos]
    ..sort((a, b) {
      final cmp = a.fechaEvento.compareTo(b.fechaEvento);
      if (cmp != 0) return cmp;
      return a.id.compareTo(b.id);
    });

  final ciclosAcc = <_CycleAccumulator>[];
  _CycleAccumulator? actual;

  for (final e in ordenados) {
    final tipo = e.tipoEvento.toLowerCase();

    void ensureCycle({required String motivo}) {
      actual ??= _CycleAccumulator(inicio: e.fechaEvento, motivoInicio: motivo);
    }

    if (tipo == 'celo') {
      if (actual != null && actual!.tieneServicioAbierto) {
        final ref = actual!.ultimaFechaServicio!;
        final dias = _daysBetween(ref, e.fechaEvento);
        if (dias >= config.retornoCeloMinDias &&
            dias <= config.retornoCeloMaxFlexibleDias) {
          actual!.fases.add(
            ReproTimelinePhase(
              kind: ReproPhaseKind.retornoCelo,
              fecha: e.fechaEvento,
              titulo: 'Retorno a celo',
              detalle:
                  'Volvio a presentar celo $dias dias despues del servicio.',
              sintetico: true,
            ),
          );
          actual!.outcome = ReproCycleOutcome.retornoCelo;
          actual!.fin = e.fechaEvento;
          ciclosAcc.add(actual!);
          actual =
              _CycleAccumulator(
                inicio: e.fechaEvento,
                motivoInicio: 'retorno_celo',
              )..addEvento(
                e,
                ReproTimelinePhase(
                  kind: ReproPhaseKind.celo,
                  fecha: e.fechaEvento,
                  titulo: 'Celo',
                  detalle: e.observaciones,
                  eventoId: e.id,
                ),
              );
          continue;
        }
      }

      ensureCycle(motivo: 'celo');
      actual!.addEvento(
        e,
        ReproTimelinePhase(
          kind: ReproPhaseKind.celo,
          fecha: e.fechaEvento,
          titulo: 'Celo',
          detalle: e.observaciones,
          eventoId: e.id,
        ),
      );
      continue;
    }

    if (tipo == 'monta' || tipo == 'inseminacion') {
      if (actual == null || actual!.cerrado) {
        actual = _CycleAccumulator(inicio: e.fechaEvento, motivoInicio: tipo);
      }

      actual!.ultimaFechaServicio = e.fechaEvento;
      actual!.tieneServicioAbierto = true;
      actual!.embarazoConfirmado = false;
      actual!.addEvento(
        e,
        ReproTimelinePhase(
          kind: tipo == 'monta'
              ? ReproPhaseKind.monta
              : ReproPhaseKind.inseminacion,
          fecha: e.fechaEvento,
          titulo: tipo == 'monta' ? 'Monta / Salto' : 'Inseminacion',
          detalle: _detailForServicio(e),
          eventoId: e.id,
        ),
      );
      continue;
    }

    if (tipo == 'palpacion') {
      ensureCycle(motivo: 'palpacion');
      final resultado = (e.resultado ?? '').toLowerCase();
      if (resultado == 'prenada' || resultado == 'preñada') {
        actual!.embarazoConfirmado = true;
        actual!.addEvento(
          e,
          ReproTimelinePhase(
            kind: ReproPhaseKind.palpacionPrenada,
            fecha: e.fechaEvento,
            titulo: 'Revision: preñada',
            detalle: e.observaciones,
            eventoId: e.id,
          ),
        );
      } else if (resultado == 'vacia') {
        actual!.embarazoConfirmado = false;
        actual!.tieneServicioAbierto = false;
        actual!.outcome = ReproCycleOutcome.vaciaConfirmada;
        actual!.fin = e.fechaEvento;
        actual!.addEvento(
          e,
          ReproTimelinePhase(
            kind: ReproPhaseKind.palpacionVacia,
            fecha: e.fechaEvento,
            titulo: 'Revision: vacia',
            detalle: e.observaciones,
            eventoId: e.id,
          ),
        );
        ciclosAcc.add(actual!);
        actual = null;
      } else {
        actual!.addEvento(
          e,
          ReproTimelinePhase(
            kind: ReproPhaseKind.observacion,
            fecha: e.fechaEvento,
            titulo: 'Palpacion',
            detalle: e.observaciones,
            eventoId: e.id,
          ),
        );
      }
      continue;
    }

    if (tipo == 'parto') {
      ensureCycle(motivo: 'parto');
      actual!.outcome = ReproCycleOutcome.partoExitoso;
      actual!.fin = e.fechaEvento;
      actual!.embarazoConfirmado = false;
      actual!.tieneServicioAbierto = false;
      actual!.addEvento(
        e,
        ReproTimelinePhase(
          kind: ReproPhaseKind.parto,
          fecha: e.fechaEvento,
          titulo: 'Parto',
          detalle: e.observaciones,
          eventoId: e.id,
        ),
      );
      actual!.criasNacimiento = _findCriasForParto(
        crias: crias,
        fechaParto: e.fechaEvento,
        config: config,
      );
      ciclosAcc.add(actual!);
      actual = null;
      continue;
    }

    if (tipo == 'aborto') {
      ensureCycle(motivo: 'aborto');
      actual!.outcome = ReproCycleOutcome.aborto;
      actual!.fin = e.fechaEvento;
      actual!.embarazoConfirmado = false;
      actual!.tieneServicioAbierto = false;
      actual!.addEvento(
        e,
        ReproTimelinePhase(
          kind: ReproPhaseKind.aborto,
          fecha: e.fechaEvento,
          titulo: 'Aborto',
          detalle: e.observaciones,
          eventoId: e.id,
        ),
      );
      ciclosAcc.add(actual!);
      actual = null;
      continue;
    }

    if (tipo == 'cierre_manual') {
      ensureCycle(motivo: 'cierre_manual');
      actual!.outcome = ReproCycleOutcome.cierreManual;
      actual!.fin = e.fechaEvento;
      actual!.embarazoConfirmado = false;
      actual!.tieneServicioAbierto = false;
      actual!.addEvento(
        e,
        ReproTimelinePhase(
          kind: ReproPhaseKind.cierreManual,
          fecha: e.fechaEvento,
          titulo: 'Cierre manual',
          detalle: e.observaciones,
          eventoId: e.id,
        ),
      );
      ciclosAcc.add(actual!);
      actual = null;
      continue;
    }

    ensureCycle(motivo: tipo);
    actual!.addEvento(
      e,
      ReproTimelinePhase(
        kind: ReproPhaseKind.observacion,
        fecha: e.fechaEvento,
        titulo: _titleForUnknown(tipo),
        detalle: e.observaciones,
        eventoId: e.id,
      ),
    );
  }

  if (actual != null) {
    if (actual!.tieneServicioAbierto &&
        actual!.ultimaFechaServicio != null &&
        !actual!.embarazoConfirmado) {
      final dias = _daysBetween(actual!.ultimaFechaServicio!, fechaCorte);
      if (dias >= config.preniezProbableDespuesDeDias) {
        actual!.fases.add(
          ReproTimelinePhase(
            kind: ReproPhaseKind.preniezProbable,
            fecha: actual!.ultimaFechaServicio!.add(
              Duration(days: config.preniezProbableDespuesDeDias),
            ),
            titulo: 'Posible preñez',
            detalle:
                'No hay nuevo celo en $dias dias desde el servicio. Conviene revisar si ya esta preñada.',
            sintetico: true,
          ),
        );
      }
    }
    ciclosAcc.add(actual!);
  }

  final ciclosCrono = <ReproCycle>[];
  for (var i = 0; i < ciclosAcc.length; i++) {
    final c = ciclosAcc[i];
    ciclosCrono.add(
      ReproCycle(
        numero: i + 1,
        inicio: c.inicio,
        fin: c.fin,
        outcome: c.outcome,
        fases: c.fases,
        criasNacimiento: c.criasNacimiento,
        eventoIds: c.eventoIds,
      ),
    );
  }

  final status = _buildCurrentStatus(
    ciclos: ciclosCrono,
    now: fechaCorte,
    config: config,
  );
  final pregunta = _buildPendingQuestion(
    ciclos: ciclosCrono,
    now: fechaCorte,
    config: config,
  );
  final bloqueo = _postPartoBlockUntil(ciclosCrono, config);
  final puedeIniciar = _canStartNewProcess(ciclosCrono, fechaCorte, config);

  return ReproductiveTimeline(
    ciclos: ciclosCrono.reversed.toList(),
    estadoActual: status,
    preguntaPendiente: pregunta,
    puedeIniciarNuevoProceso: puedeIniciar,
    bloqueoHasta: bloqueo,
  );
}

String buildProcessLabel(ReproCycle cycle) {
  final tag = switch (cycle.outcome) {
    ReproCycleOutcome.abierto => 'En curso',
    ReproCycleOutcome.retornoCelo => 'Retorno a celo',
    ReproCycleOutcome.vaciaConfirmada => 'Vacia',
    ReproCycleOutcome.partoExitoso => 'Parto',
    ReproCycleOutcome.aborto => 'Aborto',
    ReproCycleOutcome.cierreManual => 'Cerrado',
  };
  return 'Inicio ${_fmt(cycle.inicio)} - $tag';
}

ReproCurrentStatus? _buildCurrentStatus({
  required List<ReproCycle> ciclos,
  required DateTime now,
  required ReproCycleConfig config,
}) {
  if (ciclos.isEmpty) return null;

  final abierto = ciclos
      .where((c) => c.outcome == ReproCycleOutcome.abierto)
      .toList();
  if (abierto.isNotEmpty) {
    final c = abierto.last;
    final ultima = c.fases.isEmpty ? null : c.fases.last;
    final ultimoServicio = c.fases
        .where(
          (f) =>
              f.kind == ReproPhaseKind.monta ||
              f.kind == ReproPhaseKind.inseminacion,
        )
        .toList();

    if (ultimoServicio.isNotEmpty) {
      final servicio = ultimoServicio.last;
      final dias = _daysBetween(servicio.fecha, now);
      if (dias >= config.preniezProbableDespuesDeDias) {
        return ReproCurrentStatus(
          titulo: 'Puede estar preñada',
          detalle:
              'Ya van $dias dias desde la monta/inseminacion y no se ha reportado nuevo celo.',
          fechaBase: servicio.fecha,
          fechaSiguienteSugerida: servicio.fecha.add(const Duration(days: 30)),
        );
      }

      return ReproCurrentStatus(
        titulo: 'En seguimiento despues del servicio',
        detalle: 'Han pasado $dias dias desde la ultima monta/inseminacion.',
        fechaBase: servicio.fecha,
        fechaSiguienteSugerida: servicio.fecha.add(const Duration(days: 21)),
      );
    }

    if (ultima != null && ultima.kind == ReproPhaseKind.celo) {
      return ReproCurrentStatus(
        titulo: 'En celo',
        detalle: 'Se registro celo el ${_fmt(ultima.fecha)}.',
        fechaBase: ultima.fecha,
      );
    }

    if (ultima != null) {
      return ReproCurrentStatus(
        titulo: ultima.titulo,
        detalle: ultima.detalle ?? 'Proceso reproductivo en curso.',
        fechaBase: ultima.fecha,
      );
    }
  }

  final ultimo = ciclos.last;
  final ultimaFase = ultimo.fases.isNotEmpty ? ultimo.fases.last : null;
  if (ultimaFase == null) return null;

  return ReproCurrentStatus(
    titulo: _outcomeLabel(ultimo.outcome),
    detalle: 'Ultimo proceso cerrado: ${_fmt(ultimaFase.fecha)}.',
    fechaBase: ultimaFase.fecha,
  );
}

ReproPendingQuestion? _buildPendingQuestion({
  required List<ReproCycle> ciclos,
  required DateTime now,
  required ReproCycleConfig config,
}) {
  if (ciclos.isEmpty) return null;
  final abierto = ciclos
      .where((c) => c.outcome == ReproCycleOutcome.abierto)
      .toList();
  if (abierto.isEmpty) return null;

  final actual = abierto.last;
  final servicios = actual.fases
      .where(
        (f) =>
            f.kind == ReproPhaseKind.monta ||
            f.kind == ReproPhaseKind.inseminacion,
      )
      .toList();

  if (servicios.isEmpty) {
    return const ReproPendingQuestion(
      type: ReproPromptType.chooseService,
      question: '¿Ya hubo servicio?',
      helpText: 'Elige si fue monta o inseminacion.',
      actions: [
        ReproGuidedAction(id: 'registrar_monta', label: 'Si, hubo monta'),
        ReproGuidedAction(
          id: 'registrar_inseminacion',
          label: 'Si, hubo inseminacion',
        ),
      ],
    );
  }

  final servicio = servicios.last;
  final hasOutcomeAfterService = actual.fases.any((f) {
    if (f.fecha.isBefore(servicio.fecha)) return false;
    return f.kind == ReproPhaseKind.retornoCelo ||
        f.kind == ReproPhaseKind.palpacionPrenada ||
        f.kind == ReproPhaseKind.palpacionVacia ||
        f.kind == ReproPhaseKind.parto ||
        f.kind == ReproPhaseKind.aborto;
  });
  if (hasOutcomeAfterService) return null;

  final dias = _daysBetween(servicio.fecha, now);
  if (dias <= config.retornoCeloMaxFlexibleDias) {
    return const ReproPendingQuestion(
      type: ReproPromptType.serviceOutcome,
      question: '¿Como va despues del servicio?',
      helpText: 'Si volvio a celo o hubo otro servicio, registralo aqui.',
      actions: [
        ReproGuidedAction(id: 'servicio_exitoso', label: 'Parece que pego'),
        ReproGuidedAction(id: 'volvio_celo', label: 'Volvio a celo'),
        ReproGuidedAction(
          id: 'nuevo_servicio_monta',
          label: 'Hubo nueva monta',
        ),
        ReproGuidedAction(
          id: 'nuevo_servicio_inseminacion',
          label: 'Hubo nueva inseminacion',
        ),
      ],
    );
  }

  return const ReproPendingQuestion(
    type: ReproPromptType.pregnancyCheck,
    question: '¿Ya revisaste si quedo preñada?',
    helpText: 'Registra palpacion para confirmar si esta preñada o vacia.',
    actions: [
      ReproGuidedAction(id: 'confirmar_prenada', label: 'Si, esta preñada'),
      ReproGuidedAction(id: 'confirmar_vacia', label: 'No, esta vacia'),
      ReproGuidedAction(id: 'volvio_celo', label: 'Volvio a celo'),
    ],
  );
}

DateTime? _postPartoBlockUntil(
  List<ReproCycle> ciclos,
  ReproCycleConfig config,
) {
  if (ciclos.isEmpty) return null;
  final closed = ciclos.where((c) => c.cerrado).toList();
  if (closed.isEmpty) return null;
  final last = closed.last;
  if (last.outcome != ReproCycleOutcome.partoExitoso) return null;
  final fin = last.fin;
  if (fin == null) return null;
  return _dayOnly(fin).add(Duration(days: config.bloqueoPostpartoDias));
}

bool _canStartNewProcess(
  List<ReproCycle> ciclos,
  DateTime now,
  ReproCycleConfig config,
) {
  final hasOpen = ciclos.any((c) => c.outcome == ReproCycleOutcome.abierto);
  if (hasOpen) return false;

  final bloqueo = _postPartoBlockUntil(ciclos, config);
  if (bloqueo == null) return true;
  return !_dayOnly(now).isBefore(_dayOnly(bloqueo));
}

String _outcomeLabel(ReproCycleOutcome o) {
  switch (o) {
    case ReproCycleOutcome.abierto:
      return 'Proceso en curso';
    case ReproCycleOutcome.retornoCelo:
      return 'Retorno a celo';
    case ReproCycleOutcome.vaciaConfirmada:
      return 'Vacia';
    case ReproCycleOutcome.partoExitoso:
      return 'Parto';
    case ReproCycleOutcome.aborto:
      return 'Aborto';
    case ReproCycleOutcome.cierreManual:
      return 'Cierre manual';
  }
}

String _detailForServicio(EventosReproductivo e) {
  final detalle = <String>[];
  if ((e.resultado ?? '').trim().isNotEmpty) {
    detalle.add('Resultado inicial: ${e.resultado}.');
  }
  if (e.fechaProbableParto != null) {
    detalle.add('Parto estimado: ${_fmt(e.fechaProbableParto!)}.');
  }
  if ((e.observaciones ?? '').trim().isNotEmpty) {
    detalle.add(e.observaciones!.trim());
  }
  return detalle.join(' ');
}

String _titleForUnknown(String tipo) {
  if (tipo.isEmpty) return 'Evento reproductivo';
  final c = tipo[0].toUpperCase();
  return '$c${tipo.substring(1)}';
}

List<GanadoData> _findCriasForParto({
  required List<GanadoData> crias,
  required DateTime fechaParto,
  required ReproCycleConfig config,
}) {
  final from = _dayOnly(
    fechaParto,
  ).subtract(Duration(days: config.ventanaCriaAntesPartoDias));
  final to = _dayOnly(
    fechaParto,
  ).add(Duration(days: config.ventanaCriaDespuesPartoDias));

  final candidatas =
      crias.where((c) {
        if (c.fechaNacimiento == null) return false;
        final fn = _dayOnly(c.fechaNacimiento!);
        return !fn.isBefore(from) && !fn.isAfter(to);
      }).toList()..sort((a, b) {
        final ad = _daysBetween(fechaParto, a.fechaNacimiento!);
        final bd = _daysBetween(fechaParto, b.fechaNacimiento!);
        return ad.abs().compareTo(bd.abs());
      });

  return candidatas;
}

DateTime _dayOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

int _daysBetween(DateTime a, DateTime b) =>
    _dayOnly(b).difference(_dayOnly(a)).inDays;

String _fmt(DateTime d) {
  final dd = d.day.toString().padLeft(2, '0');
  final mm = d.month.toString().padLeft(2, '0');
  final yyyy = d.year.toString();
  return '$dd/$mm/$yyyy';
}

class _CycleAccumulator {
  final DateTime inicio;
  final String motivoInicio;
  DateTime? fin;
  ReproCycleOutcome outcome;
  final List<ReproTimelinePhase> fases;
  List<GanadoData> criasNacimiento;
  final List<int> eventoIds;
  DateTime? ultimaFechaServicio;
  bool tieneServicioAbierto;
  bool embarazoConfirmado;

  _CycleAccumulator({required this.inicio, required this.motivoInicio})
    : fin = null,
      outcome = ReproCycleOutcome.abierto,
      fases = [],
      criasNacimiento = [],
      eventoIds = [],
      ultimaFechaServicio = null,
      tieneServicioAbierto = false,
      embarazoConfirmado = false;

  bool get cerrado => outcome != ReproCycleOutcome.abierto;

  void addEvento(EventosReproductivo evento, ReproTimelinePhase phase) {
    fases.add(phase);
    eventoIds.add(evento.id);
  }
}
