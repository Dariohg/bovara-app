import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/calendario_event.dart';
import '../../data/calendario_repository.dart';

// ── Repository provider ─────────────────────────────────────────────────────
final calendarioRepositoryProvider = Provider<CalendarioRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return CalendarioRepository(db);
});

/// Mes seleccionado en el calendario
final calendarioMesProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month);
});

/// Dia seleccionado
final calendarioDiaProvider = StateProvider<DateTime?>((ref) => null);

/// Filtro de categorias activas (null = todas)
final calendarioFiltrosProvider =
    StateProvider<Set<EventoCategoria>?>((ref) => null);

/// Todos los eventos del mes seleccionado
final calendarioEventosProvider =
    FutureProvider.autoDispose<List<CalendarioEvent>>((ref) async {
  final mes = ref.watch(calendarioMesProvider);
  final repository = ref.watch(calendarioRepositoryProvider);
  return repository.getEventosPorMes(mes);
});

/// Eventos filtrados (por categoria)
final eventosFiltradosProvider =
    Provider.autoDispose<List<CalendarioEvent>>((ref) {
  final eventosAsync = ref.watch(calendarioEventosProvider);
  final filtros = ref.watch(calendarioFiltrosProvider);

  return eventosAsync.when(
    data: (eventos) {
      if (filtros == null || filtros.isEmpty) return eventos;
      return eventos.where((e) => filtros.contains(e.categoria)).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Eventos del dia seleccionado
final eventosDiaProvider = Provider.autoDispose<List<CalendarioEvent>>((ref) {
  final dia = ref.watch(calendarioDiaProvider);
  if (dia == null) return [];
  final eventos = ref.watch(eventosFiltradosProvider);
  return eventos
      .where((e) =>
          e.fecha.year == dia.year &&
          e.fecha.month == dia.month &&
          e.fecha.day == dia.day)
      .toList();
});

/// Mapa de dia -> categorias de eventos (para los dots del calendario)
final eventosPorDiaProvider =
    Provider.autoDispose<Map<int, Set<EventoCategoria>>>((ref) {
  final eventos = ref.watch(eventosFiltradosProvider);
  final mapa = <int, Set<EventoCategoria>>{};
  for (final e in eventos) {
    mapa.putIfAbsent(e.fecha.day, () => {}).add(e.categoria);
  }
  return mapa;
});
