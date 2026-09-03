import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/image_service.dart';
import '../../../bitacora/presentation/providers/bitacora_provider.dart';
import '../../../ganado/data/ganado_repository_impl.dart';
import '../../../ganado/domain/ganado_domain_constants.dart';
import '../../../ganado/domain/ganado_extensions.dart';

final ganadoRepositoryProvider = Provider<GanadoRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final imageService = ref.watch(imageServiceProvider);
  final autoLogger = ref.watch(autoBitacoraLoggerProvider);
  return GanadoRepository(
    db.ganadoDao,
    imageService,
    autoBitacoraLogger: autoLogger,
  );
});

final searchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

final allGanadoProvider = StreamProvider.autoDispose<List<GanadoData>>((ref) {
  final repository = ref.watch(ganadoRepositoryProvider);
  return repository.getAllGanado();
});

final filteredGanadoProvider = Provider.autoDispose<List<GanadoData>>((ref) {
  final allGanadoAsync = ref.watch(allGanadoProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase();

  return allGanadoAsync.when(
    data: (list) {
      if (query.isEmpty) return list;
      return list.where((ganado) => ganado.searchText.contains(query)).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Estadísticas detalladas — una sola pasada sobre la lista
final homeStatsProvider = Provider.autoDispose<Map<String, int>>((ref) {
  final list = ref.watch(allGanadoProvider).value ?? [];

  int activos = 0,
      vendidos = 0,
      toros = 0,
      vacas = 0,
      torites = 0,
      becerras = 0;
  for (final g in list) {
    final estado = g.estado;
    final tipo = g.tipo.toLowerCase();
    if (estado == GanadoEstado.activo) {
      activos++;
      if (tipo == 'toro') {
        toros++;
      } else if (tipo == 'vaca') {
        vacas++;
      } else if (tipo == 'torito' || tipo == 'becerro') {
        torites++;
      } else if (tipo == 'becerra') {
        becerras++;
      }
    } else if (estado == GanadoEstado.vendido) {
      vendidos++;
    }
  }

  return {
    'total': list.length,
    'activos': activos,
    'vendidos': vendidos,
    'Toros': toros,
    'Vacas': vacas,
    'Toritos y Becerros': torites,
    'Becerras': becerras,
  };
});
