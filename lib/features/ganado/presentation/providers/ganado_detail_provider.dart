import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../../../core/database/app_database.dart';
import '../../../home/presentation/providers/home_providers.dart';

/// Resuelve la ruta de una imagen reparando cambios de directorio (iOS).
/// Cacheado por Riverpod — no repite el acceso a filesystem en cada rebuild.
final imagenResueltaProvider = FutureProvider.autoDispose
    .family<File?, String?>((ref, imagenUrl) async {
  if (imagenUrl == null || imagenUrl.isEmpty) return null;
  try {
    final file = File(imagenUrl);
    if (await file.exists()) return file;
    final appDir = await getApplicationDocumentsDirectory();
    final filename = p.basename(imagenUrl);
    final inImages = File('${appDir.path}/images/$filename');
    if (await inImages.exists()) return inImages;
    final inRoot = File('${appDir.path}/$filename');
    if (await inRoot.exists()) return inRoot;
    return null;
  } catch (_) {
    // File system error (permissions, disk) — non-critical, image just won't show.
    return null;
  }
});

final ganadoDetailProvider = StreamProvider.autoDispose.family<GanadoData?, int>((ref, id) {
  final repository = ref.watch(ganadoRepositoryProvider);
  return repository.getGanadoById(id);
});

final ganadoFotosProvider = StreamProvider.autoDispose.family<List<GanadoFoto>, int>((ref, id) {
  final repository = ref.watch(ganadoRepositoryProvider);
  return repository.getFotos(id);
});

final criasProvider = StreamProvider.autoDispose.family<List<GanadoData>, int>((ref, madreId) {
  return ref.watch(appDatabaseProvider).ganadoDao.watchCriasByMadreId(madreId);
});

final madreProvider = StreamProvider.autoDispose.family<GanadoData?, int?>((ref, madreId) {
  if (madreId == null) return Stream.value(null);
  final repository = ref.watch(ganadoRepositoryProvider);
  return repository.getGanadoById(madreId);
});

final padreProvider = StreamProvider.autoDispose.family<GanadoData?, int?>((ref, padreId) {
  if (padreId == null) return Stream.value(null);
  final repository = ref.watch(ganadoRepositoryProvider);
  return repository.getGanadoById(padreId);
});

final eventoSalidaProvider = StreamProvider.autoDispose.family<EventosSalidaData?, int>((ref, ganadoId) {
  final repository = ref.watch(ganadoRepositoryProvider);
  return repository.getEventoSalida(ganadoId);
});

final pesajesProvider = StreamProvider.autoDispose.family<List<Pesaje>, int>((ref, ganadoId) {
  final repository = ref.watch(ganadoRepositoryProvider);
  return repository.getPesajes(ganadoId);
});
