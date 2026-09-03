import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';

/// Lista de IDs de animales seleccionados para comparar (max 3).
final selectedAnimalsProvider = StateProvider<List<int>>((ref) => []);

/// Datos comparativos para los animales seleccionados.
final comparadorDataProvider =
    FutureProvider.autoDispose<ComparadorData?>((ref) async {
  final ids = ref.watch(selectedAnimalsProvider);
  if (ids.isEmpty) return null;

  final db = ref.watch(appDatabaseProvider);

  final animals = <AnimalComparison>[];

  for (final id in ids) {
    final ganado = await db.ganadoDao.getGanadoByIdOnce(id);
    if (ganado == null) continue;

    final pesajes = await db.ganadoDao.getPesajesPorAnimal(id);
    final produccion = await db.produccionDao.getProduccionOnce(id);
    final reproEventos = await db.reproduccionDao.getHistorialPorAnimalOnce(id);
    final saludEventos = await db.saludDao.getHistorialPorAnimal(id);

    animals.add(AnimalComparison(
      ganado: ganado,
      pesajes: pesajes,
      produccion: produccion,
      reproEventos: reproEventos,
      saludEventos: saludEventos,
    ));
  }

  return ComparadorData(animals: animals);
});

class AnimalComparison {
  final GanadoData ganado;
  final List<Pesaje> pesajes;
  final List<ProduccionLecheData> produccion;
  final List<EventosReproductivo> reproEventos;
  final List<EventosSanitario> saludEventos;

  const AnimalComparison({
    required this.ganado,
    required this.pesajes,
    required this.produccion,
    required this.reproEventos,
    required this.saludEventos,
  });

  double? get pesoActual => pesajes.isNotEmpty ? pesajes.first.peso : null;

  double? get pesoPromedio => pesajes.isEmpty
      ? null
      : pesajes.fold(0.0, (s, p) => s + p.peso) / pesajes.length;

  double get litrosTotales =>
      produccion.fold(0.0, (s, p) => s + p.litros);

  int get totalPartos =>
      reproEventos.where((e) => e.tipoEvento == 'parto').length;

  int get totalServicios => reproEventos
      .where((e) =>
          e.tipoEvento == 'monta' || e.tipoEvento == 'inseminacion')
      .length;

  int get totalVacunas =>
      saludEventos.where((e) => e.tipo.toLowerCase() == 'vacuna').length;

  int get totalTratamientos =>
      saludEventos.where((e) => e.tipo.toLowerCase() != 'vacuna').length;
}

class ComparadorData {
  final List<AnimalComparison> animals;

  const ComparadorData({required this.animals});

  bool get hasProduccion => animals.any((a) => a.produccion.isNotEmpty);
}
