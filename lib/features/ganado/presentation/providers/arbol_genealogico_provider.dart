import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/ganado_dao.dart';
import '../../domain/ganado_nodo.dart';

final arbolGenealogicoProvider = FutureProvider.autoDispose
    .family<GanadoNodo?, int>((ref, id) async {
  final db = ref.watch(appDatabaseProvider);
  final dao = db.ganadoDao;
  final animal = await dao.getGanadoByIdOnce(id);
  if (animal == null) return null;
  return _buildNodo(dao, animal,
      ancestorDepth: 2, buildChildren: true, visited: {id});
});

Future<GanadoNodo> _buildNodo(
  GanadoDao dao,
  GanadoData animal, {
  required int ancestorDepth,
  required bool buildChildren,
  required Set<int> visited,
}) async {
  GanadoNodo? madreNodo;
  GanadoNodo? padreNodo;
  String? padreExternoNombre;
  List<GanadoNodo> hijosNodos = [];

  if (ancestorDepth > 0) {
    final futures = await Future.wait([
      animal.madreId != null
          ? dao.getGanadoByIdOnce(animal.madreId!)
          : Future.value(),
      animal.padreId != null
          ? dao.getGanadoByIdOnce(animal.padreId!)
          : Future.value(),
    ]);

    final madreData = futures[0];
    final padreData = futures[1];

    if (madreData != null && !visited.contains(madreData.id)) {
      madreNodo = await _buildNodo(dao, madreData,
          ancestorDepth: ancestorDepth - 1,
          buildChildren: false,
          visited: {...visited, madreData.id});
    }

    if (padreData != null && !visited.contains(padreData.id)) {
      padreNodo = await _buildNodo(dao, padreData,
          ancestorDepth: ancestorDepth - 1,
          buildChildren: false,
          visited: {...visited, padreData.id});
    } else if (animal.padreId == null &&
        animal.padreNombre != null &&
        animal.padreNombre!.isNotEmpty) {
      padreExternoNombre = animal.padreNombre;
    }
  } else {
    if (animal.padreId == null &&
        animal.padreNombre != null &&
        animal.padreNombre!.isNotEmpty) {
      padreExternoNombre = animal.padreNombre;
    }
  }

  if (buildChildren) {
    final crias = await dao.getCriasByMadreId(animal.id);
    final filteredCrias =
        crias.where((c) => !visited.contains(c.id)).toList();
    final hijosResults = await Future.wait(
      filteredCrias.map((c) => _buildNodo(dao, c,
          ancestorDepth: 0,
          buildChildren: true,
          visited: {...visited, c.id})),
    );
    hijosNodos = hijosResults;
  }

  return GanadoNodo(
    animal: animal,
    madre: madreNodo,
    padre: padreNodo,
    padreExternoNombre: padreExternoNombre,
    hijos: hijosNodos,
  );
}
