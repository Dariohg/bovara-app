import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';

class DashboardLecheData {
  final double totalLitros;
  final int vacasEnOrdena;
  final double promedioPorVaca;
  final double promedioDiario;
  final int totalRegistros;
  final List<({DateTime fecha, double litros})> produccionDiaria;
  final List<({String mes, double litros})> produccionMensual;
  final List<RankingVaca> ranking;

  const DashboardLecheData({
    required this.totalLitros,
    required this.vacasEnOrdena,
    required this.promedioPorVaca,
    required this.promedioDiario,
    required this.totalRegistros,
    required this.produccionDiaria,
    required this.produccionMensual,
    required this.ranking,
  });
}

class RankingVaca {
  final int ganadoId;
  final String nombre;
  final double totalLitros;
  final double promedioDiario;
  final int registros;

  const RankingVaca({
    required this.ganadoId,
    required this.nombre,
    required this.totalLitros,
    required this.promedioDiario,
    required this.registros,
  });
}

/// Periodo seleccionado para el dashboard
enum PeriodoLeche { semana, mes, trimestre, ano, todo }

final periodoLecheProvider = StateProvider<PeriodoLeche>((ref) => PeriodoLeche.mes);

final dashboardLecheProvider = FutureProvider.autoDispose<DashboardLecheData>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  final periodo = ref.watch(periodoLecheProvider);
  final dao = db.produccionDao;

  final now = DateTime.now();
  final hoy = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

  late DateTime desde;
  switch (periodo) {
    case PeriodoLeche.semana:
      desde = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 7));
    case PeriodoLeche.mes:
      desde = DateTime(now.year, now.month - 1, now.day);
    case PeriodoLeche.trimestre:
      desde = DateTime(now.year, now.month - 3, now.day);
    case PeriodoLeche.ano:
      desde = DateTime(now.year - 1, now.month, now.day);
    case PeriodoLeche.todo:
      desde = DateTime(2000);
  }

  final totalLitros = await dao.totalLitrosInRange(desde, hoy);
  final vacasEnOrdena = await dao.countVacasEnOrdena(desde, hoy);
  final produccionPorAnimal = await dao.produccionPorAnimal(desde, hoy);
  final diaria = await dao.produccionDiaria(desde, hoy);
  final mensual = await dao.produccionMensual(desde, hoy);

  final diasEnPeriodo = hoy.difference(desde).inDays.clamp(1, 99999);
  final promedioDiario = totalLitros / diasEnPeriodo;
  final promedioPorVaca = vacasEnOrdena > 0 ? totalLitros / vacasEnOrdena : 0.0;
  final totalRegistros = produccionPorAnimal.fold<int>(0, (sum, e) => sum + e.registros);

  // Build ranking with animal names — batch load instead of N+1
  final allGanado = await db.ganadoDao.getAllGanado();
  final ganadoMap = {for (final g in allGanado) g.id: g};

  final ranking = <RankingVaca>[];
  for (final entry in produccionPorAnimal) {
    final ganado = ganadoMap[entry.ganadoId];
    final nombre = ganado != null
        ? (ganado.nombre ?? ganado.numeroArete ?? 'Sin ID')
        : 'Animal #${entry.ganadoId}';
    final promedio = entry.registros > 0 ? entry.totalLitros / entry.registros : 0.0;
    ranking.add(RankingVaca(
      ganadoId: entry.ganadoId,
      nombre: nombre,
      totalLitros: entry.totalLitros,
      promedioDiario: promedio,
      registros: entry.registros,
    ));
  }

  return DashboardLecheData(
    totalLitros: totalLitros,
    vacasEnOrdena: vacasEnOrdena,
    promedioPorVaca: promedioPorVaca,
    promedioDiario: promedioDiario,
    totalRegistros: totalRegistros,
    produccionDiaria: diaria,
    produccionMensual: mensual,
    ranking: ranking,
  );
});
