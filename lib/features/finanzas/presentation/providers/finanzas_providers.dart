import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../data/finanzas_repository.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Periodo de consulta
// ─────────────────────────────────────────────────────────────────────────────

enum FinanzasPeriodo { mes, trimestre, anio, todo }

// ─────────────────────────────────────────────────────────────────────────────
// Resumen financiero
// ─────────────────────────────────────────────────────────────────────────────

class FinanzasResumen {
  final double totalIngresos;
  final double totalGastos;
  final double balance;
  final int ventasCount;
  final Map<String, double> gastosPorCategoria;

  const FinanzasResumen({
    required this.totalIngresos,
    required this.totalGastos,
    required this.balance,
    required this.ventasCount,
    required this.gastosPorCategoria,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Dato mensual para la gráfica
// ─────────────────────────────────────────────────────────────────────────────

class MonthlyFinanceData {
  final String label; // e.g. 'Ene', 'Feb'
  final String key; // e.g. '2026-01'
  final double ingresos;
  final double gastos;

  const MonthlyFinanceData({
    required this.label,
    required this.key,
    required this.ingresos,
    required this.gastos,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Item unificado para el historial (venta o movimiento manual)
// ─────────────────────────────────────────────────────────────────────────────

class FinanzasHistorialItem {
  final int id;
  final String tipo; // 'ingreso' | 'gasto'
  final double monto;
  final DateTime fecha;
  final String categoria;
  final String descripcion;
  final bool esVenta; // true si viene de EventosSalida

  const FinanzasHistorialItem({
    required this.id,
    required this.tipo,
    required this.monto,
    required this.fecha,
    required this.categoria,
    required this.descripcion,
    required this.esVenta,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Providers
// ─────────────────────────────────────────────────────────────────────────────

/// Provee el repositorio de finanzas.
final finanzasRepositoryProvider = Provider<FinanzasRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return FinanzasRepository(db.finanzasDao);
});

/// Periodo seleccionado para el dashboard.
final finanzasPeriodoProvider =
    StateProvider<FinanzasPeriodo>((ref) => FinanzasPeriodo.mes);

/// Rango de fechas calculado a partir del periodo seleccionado.
final finanzasRangoProvider = Provider<({DateTime desde, DateTime hasta})>((ref) {
  final periodo = ref.watch(finanzasPeriodoProvider);
  final now = DateTime.now();
  final DateTime desde;

  switch (periodo) {
    case FinanzasPeriodo.mes:
      desde = DateTime(now.year, now.month, 1);
    case FinanzasPeriodo.trimestre:
      desde = DateTime(now.year, now.month - 2, 1);
    case FinanzasPeriodo.anio:
      desde = DateTime(now.year, 1, 1);
    case FinanzasPeriodo.todo:
      desde = DateTime(2000, 1, 1);
  }

  final hasta = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
  return (desde: desde, hasta: hasta);
});

/// Stream de movimientos financieros filtrados por rango.
final finanzasMovimientosProvider =
    StreamProvider.autoDispose<List<MovimientosFinanciero>>((ref) {
  final repo = ref.watch(finanzasRepositoryProvider);
  final rango = ref.watch(finanzasRangoProvider);
  return repo.watchPorRango(rango.desde, rango.hasta);
});

/// Stream de ventas (EventosSalida) filtradas por rango.
final finanzasVentasProvider =
    StreamProvider.autoDispose<List<EventosSalidaData>>((ref) {
  final repo = ref.watch(finanzasRepositoryProvider);
  final rango = ref.watch(finanzasRangoProvider);
  return repo.watchVentasPorRango(rango.desde, rango.hasta);
});

/// Resumen financiero calculado del periodo seleccionado.
final finanzasResumenProvider =
    FutureProvider.autoDispose<FinanzasResumen>((ref) async {
  final repo = ref.watch(finanzasRepositoryProvider);
  final rango = ref.watch(finanzasRangoProvider);

  // Escuchar los streams para que el resumen se recompute al cambiar datos.
  ref.watch(finanzasMovimientosProvider);
  ref.watch(finanzasVentasProvider);

  final results = await Future.wait([
    repo.sumVentasPorRango(rango.desde, rango.hasta),
    repo.sumMovimientosPorTipoYRango('ingreso', rango.desde, rango.hasta),
    repo.sumMovimientosPorTipoYRango('gasto', rango.desde, rango.hasta),
    repo.getVentasPorRango(rango.desde, rango.hasta),
    repo.gastosPorCategoria(rango.desde, rango.hasta),
  ]);

  final ventasTotal = results[0] as double;
  final ingresosOtros = results[1] as double;
  final gastos = results[2] as double;
  final ventasList = results[3] as List<EventosSalidaData>;
  final gastosPorCat = results[4] as Map<String, double>;

  final totalIngresos = ventasTotal + ingresosOtros;
  final balance = totalIngresos - gastos;

  return FinanzasResumen(
    totalIngresos: totalIngresos,
    totalGastos: gastos,
    balance: balance,
    ventasCount: ventasList.length,
    gastosPorCategoria: gastosPorCat,
  );
});

/// Datos mensuales para la gráfica de barras (ingresos vs gastos).
final finanzasChartDataProvider =
    FutureProvider.autoDispose<List<MonthlyFinanceData>>((ref) async {
  final repo = ref.watch(finanzasRepositoryProvider);
  final rango = ref.watch(finanzasRangoProvider);

  // Escuchar streams para reactividad.
  ref.watch(finanzasMovimientosProvider);
  ref.watch(finanzasVentasProvider);

  final results = await Future.wait([
    repo.ventasPorMes(rango.desde, rango.hasta),
    repo.movimientosPorMes(rango.desde, rango.hasta),
  ]);

  final ventasPorMes = results[0] as Map<String, double>;
  final movimientosPorMes = results[1] as Map<String, Map<String, double>>;

  // Recopilar todos los meses que aparecen en cualquier fuente.
  final allMonths = <String>{
    ...ventasPorMes.keys,
    ...movimientosPorMes.keys,
  };
  final sortedMonths = allMonths.toList()..sort();

  final monthNames = [
    'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
    'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
  ];

  return sortedMonths.map((mes) {
    final monthNum = int.tryParse(mes.split('-').last) ?? 1;
    final label = monthNames[monthNum - 1];

    final ventaIngreso = ventasPorMes[mes] ?? 0;
    final movData = movimientosPorMes[mes] ?? {};
    final otrosIngresos = movData['ingreso'] ?? 0;
    final gastos = movData['gasto'] ?? 0;

    return MonthlyFinanceData(
      label: label,
      key: mes,
      ingresos: ventaIngreso + otrosIngresos,
      gastos: gastos,
    );
  }).toList();
});

/// Historial unificado: movimientos manuales + ventas, mezclados y ordenados.
final finanzasHistorialProvider =
    Provider.autoDispose<List<FinanzasHistorialItem>>((ref) {
  final movimientos = ref.watch(finanzasMovimientosProvider).valueOrNull ?? [];
  final ventas = ref.watch(finanzasVentasProvider).valueOrNull ?? [];

  final items = <FinanzasHistorialItem>[];

  for (final m in movimientos) {
    items.add(FinanzasHistorialItem(
      id: m.id,
      tipo: m.tipo,
      monto: m.monto,
      fecha: m.fecha,
      categoria: m.categoria,
      descripcion: m.descripcion,
      esVenta: false,
    ));
  }

  for (final v in ventas) {
    items.add(FinanzasHistorialItem(
      id: v.id,
      tipo: 'ingreso',
      monto: v.precioTotal ?? 0,
      fecha: v.fechaEvento,
      categoria: 'venta_ganado',
      descripcion: 'Venta de ganado',
      esVenta: true,
    ));
  }

  items.sort((a, b) => b.fecha.compareTo(a.fecha));
  return items;
});

/// Historial con filtro opcional por tipo.
final finanzasFiltroHistorialProvider =
    StateProvider<String>((ref) => 'todos'); // 'todos' | 'ingresos' | 'gastos'

final finanzasHistorialFiltradoProvider =
    Provider.autoDispose<List<FinanzasHistorialItem>>((ref) {
  final items = ref.watch(finanzasHistorialProvider);
  final filtro = ref.watch(finanzasFiltroHistorialProvider);

  if (filtro == 'ingresos') {
    return items.where((i) => i.tipo == 'ingreso').toList();
  } else if (filtro == 'gastos') {
    return items.where((i) => i.tipo == 'gasto').toList();
  }
  return items;
});

/// Formateadores de moneda reutilizables.
final NumberFormat currencyCompact =
    NumberFormat.currency(symbol: '\$', decimalDigits: 0, locale: 'es_MX');

final NumberFormat currencyFull =
    NumberFormat.currency(symbol: '\$', decimalDigits: 2, locale: 'es_MX');

final DateFormat dateFormatShort = DateFormat('dd/MM/yyyy', 'es_MX');
