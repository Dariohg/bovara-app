import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/image_service.dart';
import '../../../bitacora/presentation/providers/bitacora_provider.dart';
import '../../data/ganado_repository_impl.dart';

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

final allGanadoProvider = StreamProvider.autoDispose<List<GanadoData>>((ref) {
  final repository = ref.watch(ganadoRepositoryProvider);
  return repository.getAllGanado();
});
