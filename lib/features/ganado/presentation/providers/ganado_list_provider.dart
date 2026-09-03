import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../domain/ganado_domain_constants.dart';
import '../../domain/ganado_extensions.dart';

// ── Filter state ────────────────────────────────────────────────
final ganadoStatusFilterProvider = StateProvider.autoDispose<String>(
  (ref) => GanadoEstado.activo,
);
final ganadoCategoryFilterProvider = StateProvider.autoDispose<String?>(
  (ref) => null,
);
final ganadoSearchQueryProvider = StateProvider.autoDispose<String>(
  (ref) => '',
);

// ── 1. Filter by status ─────────────────────────────────────────
// Recalculates only when allGanado changes or status filter changes.
// Category/search filters do NOT trigger a rebuild of this provider.
final ganadoByStatusProvider = Provider.autoDispose<List<GanadoData>>((ref) {
  final all = ref.watch(allGanadoProvider).value ?? [];
  final status = ref.watch(ganadoStatusFilterProvider);
  return all.where((a) => a.estado == status).toList();
});

// ── 2. Filter by category ───────────────────────────────────────
// Depends on ganadoByStatusProvider. Recalculates only when status
// result or category filter changes — search changes do NOT trigger it.
final ganadoByCategoryProvider = Provider.autoDispose<List<GanadoData>>((ref) {
  final byStatus = ref.watch(ganadoByStatusProvider);
  final category = ref.watch(ganadoCategoryFilterProvider);

  if (category == null) return byStatus;

  return byStatus.where((animal) {
    final tipo = animal.tipo.toLowerCase();
    switch (category) {
      case 'Vacas':
        return tipo == 'vaca';
      case 'Toros':
        return tipo == 'toro';
      case 'Becerras':
        return tipo == 'becerra';
      case 'Becerros':
        return tipo == 'becerro' || tipo == 'torito';
      default:
        return true;
    }
  }).toList();
});

// ── 3. Filter by search query ───────────────────────────────────
// This is the hot path — recalculates on every keystroke, but only
// iterates over the already-reduced category-filtered list, not allGanado.
final ganadoBySearchProvider = Provider.autoDispose<List<GanadoData>>((ref) {
  final byCategory = ref.watch(ganadoByCategoryProvider);
  final query = ref.watch(ganadoSearchQueryProvider).toLowerCase();

  if (query.isEmpty) return byCategory;

  return byCategory
      .where((animal) => animal.searchText.contains(query))
      .toList();
});

// ── 4. Group and sort ───────────────────────────────────────────
// Depends on ganadoBySearchProvider for data.
// Also watches categoryFilter to remove non-matching groups from the map.
final groupedGanadoProvider =
    Provider.autoDispose<Map<String, List<GanadoData>>>((ref) {
      final filtered = ref.watch(ganadoBySearchProvider);
      final categoryFilter = ref.watch(ganadoCategoryFilterProvider);

      final groups = filtered.groupByType();

      // Remove groups that don't belong to the active category filter.
      // (The pre-filter already removed the animals, but the map still has
      //  the empty keys — remove them so the UI doesn't render empty sections.)
      if (categoryFilter != null) {
        groups.removeWhere((key, _) {
          if (categoryFilter == 'Becerros') return key != 'Toritos y Becerros';
          return key != categoryFilter;
        });
      }

      // Sort each group: nombre (alpha) → arete (alpha) → id (stable)
      int compareAnimals(GanadoData a, GanadoData b) {
        final aHasName = a.nombre != null && a.nombre!.isNotEmpty;
        final bHasName = b.nombre != null && b.nombre!.isNotEmpty;

        if (aHasName && bHasName) {
          return a.nombre!.toLowerCase().compareTo(b.nombre!.toLowerCase());
        }
        if (aHasName && !bHasName) return -1;
        if (!aHasName && bHasName) return 1;

        final areteA = a.numeroArete ?? '';
        final areteB = b.numeroArete ?? '';
        if (areteA.isEmpty && areteB.isEmpty) return a.id.compareTo(b.id);
        return areteA.compareTo(areteB);
      }

      for (final list in groups.values) {
        list.sort(compareAnimals);
      }

      return groups;
    });
