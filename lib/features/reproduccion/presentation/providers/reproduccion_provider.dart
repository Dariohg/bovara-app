import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/database/app_database.dart';
import '../../../bitacora/presentation/providers/bitacora_provider.dart';
import '../../data/reproduccion_repository.dart';

// Provider del Repositorio
final reproduccionRepositoryProvider = Provider<ReproduccionRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final autoLogger = ref.watch(autoBitacoraLoggerProvider);
  return ReproduccionRepository(
    db.reproduccionDao,
    autoBitacoraLogger: autoLogger,
  );
});

// Provider para listar el historial de un animal específico
final reproduccionHistorialProvider = StreamProvider.autoDispose
    .family<List<EventosReproductivo>, int>((ref, ganadoId) {
      final repo = ref.watch(reproduccionRepositoryProvider);
      return repo.getHistorial(ganadoId);
    });
