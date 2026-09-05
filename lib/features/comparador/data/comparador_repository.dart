import '../../../core/database/app_database.dart';
import '../presentation/providers/comparador_providers.dart';

class ComparadorRepository {
  final AppDatabase _db;

  ComparadorRepository(this._db);

  /// Loads full comparison data for the given animal IDs.
  Future<ComparadorData?> getComparadorData(List<int> ids) async {
    if (ids.isEmpty) return null;

    final animals = <AnimalComparison>[];

    for (final id in ids) {
      final ganado = await _db.ganadoDao.getGanadoByIdOnce(id);
      if (ganado == null) continue;

      final pesajes = await _db.ganadoDao.getPesajesPorAnimal(id);
      final produccion = await _db.produccionDao.getProduccionOnce(id);
      final reproEventos =
          await _db.reproduccionDao.getHistorialPorAnimalOnce(id);
      final saludEventos = await _db.saludDao.getHistorialPorAnimal(id);

      animals.add(AnimalComparison(
        ganado: ganado,
        pesajes: pesajes,
        produccion: produccion,
        reproEventos: reproEventos,
        saludEventos: saludEventos,
      ));
    }

    return ComparadorData(animals: animals);
  }
}
