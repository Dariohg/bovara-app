import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../ganado/domain/ganado_domain_constants.dart';
import '../../../ganado/presentation/providers/ganado_providers.dart';
import '../../domain/reproductive_timeline.dart';

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

class IndicadoresRepro {
  final double tasaConcepcion;
  final double diasAbiertosPromedio;
  final double intervaloEntrePartos;
  final double tasaAbortos;
  final double serviciosPorConcepcion;
  final int vacasEnSeguimiento;
  final int vacasPrenadasConfirmadas;
  final int totalCiclos;
  final int totalPartos;
  final int totalAbortos;
  final int totalServicios;
  final List<ProximoParto> proximosPartos;
  final List<FertilidadSemental> fertilidadSementales;

  const IndicadoresRepro({
    required this.tasaConcepcion,
    required this.diasAbiertosPromedio,
    required this.intervaloEntrePartos,
    required this.tasaAbortos,
    required this.serviciosPorConcepcion,
    required this.vacasEnSeguimiento,
    required this.vacasPrenadasConfirmadas,
    required this.totalCiclos,
    required this.totalPartos,
    required this.totalAbortos,
    required this.totalServicios,
    required this.proximosPartos,
    required this.fertilidadSementales,
  });
}

class ProximoParto {
  final int ganadoId;
  final String nombre;
  final DateTime fechaEstimada;
  final int diasRestantes;

  const ProximoParto({
    required this.ganadoId,
    required this.nombre,
    required this.fechaEstimada,
    required this.diasRestantes,
  });
}

class FertilidadSemental {
  final int sementalId;
  final String nombre;
  final int totalCrias;

  const FertilidadSemental({
    required this.sementalId,
    required this.nombre,
    required this.totalCrias,
  });
}

// ---------------------------------------------------------------------------
// Provider
// ---------------------------------------------------------------------------

final indicadoresReproProvider =
    FutureProvider.autoDispose<IndicadoresRepro>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  final allGanado = await ref.watch(allGanadoProvider.future);

  // Get all reproductive events
  final allEventos = await db.reproduccionDao.getAll();

  // Group events by ganadoId
  final eventosPorAnimal = <int, List<EventosReproductivo>>{};
  for (final e in allEventos) {
    eventosPorAnimal.putIfAbsent(e.ganadoId, () => []).add(e);
  }

  // Pre-build crias lookup by madreId to avoid N+1 queries
  final criasByMadre = <int, List<GanadoData>>{};
  for (final g in allGanado) {
    if (g.madreId != null) {
      criasByMadre.putIfAbsent(g.madreId!, () => []).add(g);
    }
  }

  // Accumulators
  int totalCiclosConServicio = 0;
  int ciclosConParto = 0;
  int totalPartos = 0;
  int totalAbortos = 0;
  int totalServicios = 0;
  int vacasEnSeguimiento = 0;
  int vacasPrenadasConfirmadas = 0;
  int totalCiclos = 0;
  final diasAbiertos = <double>[];
  final intervalosPartos = <double>[];

  for (final ganadoId in eventosPorAnimal.keys) {
    final eventos = eventosPorAnimal[ganadoId]!;

    // Get crias for this animal from in-memory map
    final crias = criasByMadre[ganadoId] ?? [];

    final timeline =
        buildReproductiveTimeline(eventos: eventos, crias: crias);

    // The timeline returns ciclos in REVERSE chronological order,
    // so reverse back for correct sequential analysis.
    final ciclosChron = timeline.ciclos.reversed.toList();

    // Count services from raw events
    for (final e in eventos) {
      final tipo = e.tipoEvento.toLowerCase();
      if (tipo == 'monta' || tipo == 'inseminacion') {
        totalServicios++;
      }
    }

    totalCiclos += ciclosChron.length;

    // Analyze cycles
    final fechasPartos = <DateTime>[];

    for (final ciclo in ciclosChron) {
      final hadService = ciclo.fases.any((f) =>
          f.kind == ReproPhaseKind.monta ||
          f.kind == ReproPhaseKind.inseminacion);

      if (hadService) totalCiclosConServicio++;

      if (ciclo.outcome == ReproCycleOutcome.partoExitoso) {
        totalPartos++;
        if (hadService) ciclosConParto++;
        if (ciclo.fin != null) fechasPartos.add(ciclo.fin!);
      }

      if (ciclo.outcome == ReproCycleOutcome.aborto) {
        totalAbortos++;
      }

      if (ciclo.outcome == ReproCycleOutcome.abierto) {
        vacasEnSeguimiento++;
        final hasPrenada = ciclo.fases
            .any((f) => f.kind == ReproPhaseKind.palpacionPrenada);
        if (hasPrenada) vacasPrenadasConfirmadas++;
      }
    }

    // Intervalo entre partos (consecutive partos for same animal)
    fechasPartos.sort();
    for (int i = 1; i < fechasPartos.length; i++) {
      final diff =
          fechasPartos[i].difference(fechasPartos[i - 1]).inDays.toDouble();
      if (diff > 0) intervalosPartos.add(diff);
    }

    // Dias abiertos: for each parto, find the next service in a subsequent cycle
    for (int ci = 0; ci < ciclosChron.length; ci++) {
      final ciclo = ciclosChron[ci];
      if (ciclo.outcome != ReproCycleOutcome.partoExitoso ||
          ciclo.fin == null) {
        continue;
      }
      final partoDate = ciclo.fin!;

      // Look forward in chronological order for next cycle with a service
      for (int ni = ci + 1; ni < ciclosChron.length; ni++) {
        final nextCiclo = ciclosChron[ni];
        if (!nextCiclo.inicio.isAfter(partoDate) &&
            nextCiclo.inicio != partoDate) {
          continue;
        }
        final nextServicePhases = nextCiclo.fases.where((f) =>
            f.kind == ReproPhaseKind.monta ||
            f.kind == ReproPhaseKind.inseminacion);
        if (nextServicePhases.isNotEmpty) {
          final diff = nextServicePhases.first.fecha
              .difference(partoDate)
              .inDays
              .toDouble();
          if (diff > 0 && diff < 500) {
            diasAbiertos.add(diff);
          }
          break;
        }
      }
    }
  }

  // Proximos partos (next 30 days)
  final now = DateTime.now();
  final in30 = now.add(const Duration(days: 30));
  final proximosPartosRaw =
      await db.reproduccionDao.getProximosPartos(now, in30);

  // Build a set of ganadoIds that already had a parto after their
  // fechaProbableParto, so we can filter them out.
  final ganadoIdsWithPastParto = <int>{};
  for (final e in proximosPartosRaw) {
    final animalEventos = eventosPorAnimal[e.ganadoId];
    if (animalEventos == null) continue;
    final hasPartoAfter = animalEventos.any((ev) =>
        ev.tipoEvento.toLowerCase() == 'parto' &&
        e.fechaProbableParto != null &&
        ev.fechaEvento.isAfter(
            e.fechaProbableParto!.subtract(const Duration(days: 30))));
    if (hasPartoAfter) ganadoIdsWithPastParto.add(e.ganadoId);
  }

  final proximosPartos = <ProximoParto>[];
  for (final e in proximosPartosRaw) {
    if (ganadoIdsWithPastParto.contains(e.ganadoId)) continue;
    final animal =
        allGanado.where((g) => g.id == e.ganadoId).firstOrNull;
    if (animal == null) continue;
    final nombre = animal.nombre ??
        (animal.numeroArete != null
            ? '#${animal.numeroArete}'
            : 'Animal');
    final dias = e.fechaProbableParto!.difference(now).inDays;
    proximosPartos.add(ProximoParto(
      ganadoId: e.ganadoId,
      nombre: nombre,
      fechaEstimada: e.fechaProbableParto!,
      diasRestantes: dias,
    ));
  }
  proximosPartos.sort((a, b) => a.diasRestantes.compareTo(b.diasRestantes));

  // Fertilidad por semental — group crias by padreId
  final criasPorPadre = <int, int>{};
  for (final g in allGanado) {
    if (g.padreId != null) {
      criasPorPadre[g.padreId!] = (criasPorPadre[g.padreId!] ?? 0) + 1;
    }
  }
  final sementales = <FertilidadSemental>[];
  for (final entry in criasPorPadre.entries) {
    final padre =
        allGanado.where((g) => g.id == entry.key).firstOrNull;
    if (padre == null) continue;
    if (padre.estado != GanadoEstado.activo) continue;
    final nombre = padre.nombre ??
        (padre.numeroArete != null
            ? '#${padre.numeroArete}'
            : 'Semental');
    sementales.add(FertilidadSemental(
      sementalId: entry.key,
      nombre: nombre,
      totalCrias: entry.value,
    ));
  }
  sementales.sort((a, b) => b.totalCrias.compareTo(a.totalCrias));

  // Compute final percentages
  final tasaConcepcion = totalCiclosConServicio > 0
      ? (ciclosConParto / totalCiclosConServicio) * 100
      : 0.0;
  final tasaAbortos = (totalPartos + totalAbortos) > 0
      ? (totalAbortos / (totalPartos + totalAbortos)) * 100
      : 0.0;
  final serviciosPorConcepcion =
      ciclosConParto > 0 ? totalServicios / ciclosConParto.toDouble() : 0.0;
  final diasAbiertosPromedio = diasAbiertos.isNotEmpty
      ? diasAbiertos.reduce((a, b) => a + b) / diasAbiertos.length
      : 0.0;
  final iep = intervalosPartos.isNotEmpty
      ? intervalosPartos.reduce((a, b) => a + b) / intervalosPartos.length
      : 0.0;

  return IndicadoresRepro(
    tasaConcepcion: tasaConcepcion,
    diasAbiertosPromedio: diasAbiertosPromedio,
    intervaloEntrePartos: iep,
    tasaAbortos: tasaAbortos,
    serviciosPorConcepcion: serviciosPorConcepcion,
    vacasEnSeguimiento: vacasEnSeguimiento,
    vacasPrenadasConfirmadas: vacasPrenadasConfirmadas,
    totalCiclos: totalCiclos,
    totalPartos: totalPartos,
    totalAbortos: totalAbortos,
    totalServicios: totalServicios,
    proximosPartos: proximosPartos,
    fertilidadSementales: sementales,
  );
});
