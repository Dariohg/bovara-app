import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/image_service.dart';
import '../../data/medicamentos_repository.dart';

final medicamentosRepositoryProvider = Provider<MedicamentosRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final imgSvc = ref.watch(imageServiceProvider);
  return MedicamentosRepository(db.medicamentosDao, imgSvc);
});

/// Todos los medicamentos, sin filtro.
final medicamentosProvider = StreamProvider.autoDispose<List<Medicamento>>((ref) {
  return ref.watch(medicamentosRepositoryProvider).watchAll();
});

/// Query de búsqueda en pantallas que muestran el catálogo.
final medicamentosSearchQueryProvider =
    StateProvider.autoDispose<String>((ref) => '');

/// Medicamentos filtrados por la búsqueda activa.
final medicamentosFiltradosProvider =
    StreamProvider.autoDispose<List<Medicamento>>((ref) {
  final query = ref.watch(medicamentosSearchQueryProvider);
  return ref.watch(medicamentosRepositoryProvider).search(query);
});
