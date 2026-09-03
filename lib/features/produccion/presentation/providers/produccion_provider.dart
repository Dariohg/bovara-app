import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/produccion_repository.dart';
import '../../domain/produccion_extensions.dart';

export '../../domain/produccion_extensions.dart' show LactanciaData;

final produccionRepositoryProvider = Provider<ProduccionRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ProduccionRepository(db.produccionDao);
});

final produccionHistorialProvider = StreamProvider.autoDispose
    .family<List<ProduccionLecheData>, int>((ref, ganadoId) {
      final repository = ref.watch(produccionRepositoryProvider);
      return repository.getHistorial(ganadoId);
    });

final lactanciasLecheProvider = StreamProvider.autoDispose
    .family<List<Lactancia>, int>((ref, ganadoId) {
      final repository = ref.watch(produccionRepositoryProvider);
      return repository.getLactancias(ganadoId);
    });

final criasLactanciaProvider = StreamProvider.autoDispose
    .family<List<GanadoData>, int>((ref, ganadoId) {
      return ref
          .watch(appDatabaseProvider)
          .ganadoDao
          .watchCriasByMadreId(ganadoId);
    });

final lactanciaDataProvider = Provider.autoDispose
    .family<AsyncValue<LactanciaData>, ({int ganadoId, int? lactanciaId})>((
      ref,
      params,
    ) {
      final recordsAsync = ref.watch(
        produccionHistorialProvider(params.ganadoId),
      );
      final lactanciasAsync = ref.watch(
        lactanciasLecheProvider(params.ganadoId),
      );
      final criasAsync = ref.watch(criasLactanciaProvider(params.ganadoId));

      if (recordsAsync.isLoading ||
          lactanciasAsync.isLoading ||
          criasAsync.isLoading) {
        return const AsyncValue.loading();
      }

      if (recordsAsync.hasError) {
        return AsyncValue.error(recordsAsync.error!, recordsAsync.stackTrace!);
      }
      if (lactanciasAsync.hasError) {
        return AsyncValue.error(
          lactanciasAsync.error!,
          lactanciasAsync.stackTrace!,
        );
      }
      if (criasAsync.hasError) {
        return AsyncValue.error(criasAsync.error!, criasAsync.stackTrace!);
      }

      final records = recordsAsync.value ?? const <ProduccionLecheData>[];
      final lactancias = lactanciasAsync.value ?? const <Lactancia>[];
      final crias = _sortCrias(criasAsync.value ?? const <GanadoData>[]);

      if (lactancias.isEmpty) {
        return AsyncValue.data(
          LactanciaData(
            registrosCiclo: records,
            registrosHistoricos: records,
          ),
        );
      }

      final byId = {for (final l in lactancias) l.id: l};
      final active = lactancias.firstWhere(
        (l) => l.estado.toLowerCase() == 'activa',
        orElse: () => lactancias.first,
      );
      final selected = params.lactanciaId != null
          ? (byId[params.lactanciaId!] ?? active)
          : active;
      final ciclo = records
          .where((r) => r.lactanciaId == selected.id)
          .toList(growable: false);
      final nombre = _lactanciaNombreCiclo(selected, crias);
      return AsyncValue.data(
        LactanciaData(
          registrosCiclo: ciclo,
          registrosHistoricos: records,
          fechaInicioCiclo: selected.fechaInicio,
          nombreCria: nombre,
          lactanciaId: selected.id,
        ),
      );
    });

final lactanciaActualProvider = Provider.autoDispose
    .family<AsyncValue<LactanciaData>, int>((ref, ganadoId) {
      return ref.watch(
        lactanciaDataProvider((ganadoId: ganadoId, lactanciaId: null)),
      );
    });

List<GanadoData> _sortCrias(List<GanadoData> crias) {
  final sorted = List<GanadoData>.from(crias);
  sorted.sort((a, b) {
    final hasA = a.fechaNacimiento != null;
    final hasB = b.fechaNacimiento != null;
    if (hasA && hasB) {
      return b.fechaNacimiento!.compareTo(a.fechaNacimiento!);
    }
    if (hasA) return -1;
    if (hasB) return 1;
    return b.fechaRegistro.compareTo(a.fechaRegistro);
  });
  return sorted;
}

String _ganadoNombreCorto(GanadoData ganado) {
  final nombre = ganado.nombre?.trim() ?? '';
  final arete = ganado.numeroArete?.trim() ?? '';
  if (nombre.isNotEmpty && arete.isNotEmpty) return '$nombre (#$arete)';
  if (nombre.isNotEmpty) return nombre;
  if (arete.isNotEmpty) return '#$arete';
  return 'Sin identificar';
}

GanadoData? _inferCriaPorFecha(List<GanadoData> crias, DateTime fechaInicio) {
  if (crias.isEmpty) return null;
  int diffDays(DateTime a, DateTime b) {
    final aa = DateTime(a.year, a.month, a.day);
    final bb = DateTime(b.year, b.month, b.day);
    return aa.difference(bb).inDays.abs();
  }

  final conFecha = crias.where((c) => c.fechaNacimiento != null).toList();
  if (conFecha.isEmpty) return crias.first;
  conFecha.sort((a, b) {
    final ad = diffDays(fechaInicio, a.fechaNacimiento!);
    final bd = diffDays(fechaInicio, b.fechaNacimiento!);
    return ad.compareTo(bd);
  });
  return conFecha.first;
}

String _lactanciaNombreCiclo(Lactancia lactancia, List<GanadoData> crias) {
  if (lactancia.criaId != null) {
    for (final cria in crias) {
      if (cria.id == lactancia.criaId) {
        return _ganadoNombreCorto(cria);
      }
    }
  }

  final inferida = _inferCriaPorFecha(crias, lactancia.fechaInicio);
  if (inferida != null) return _ganadoNombreCorto(inferida);

  final nombreRef = lactancia.nombreReferencia.trim();
  if (nombreRef.isEmpty) return 'Sin cría asignada';
  if (nombreRef.toLowerCase().contains('histórica')) return 'Sin cría asignada';
  return nombreRef;
}
