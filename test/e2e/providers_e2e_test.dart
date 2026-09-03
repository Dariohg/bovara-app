import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:bovara_multiplatform/features/home/presentation/providers/home_providers.dart';
import 'package:bovara_multiplatform/features/ganado/presentation/providers/ganado_list_provider.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/test_db.dart';
import 'helpers/test_data.dart';

GanadoData _ganado({
  required int id,
  required String tipo,
  required String estado,
  String? nombre,
  String? arete,
}) {
  return GanadoData(
    id: id,
    numeroArete: arete,
    nombre: nombre,
    sexo: tipo == 'vaca' || tipo == 'becerra' ? 'hembra' : 'macho',
    tipo: tipo,
    color: null,
    fechaNacimiento: null,
    estado: estado,
    fechaRegistro: DateTime(2026, 1, 1),
    imagenUrl: null,
    notas: null,
    madreId: null,
    padreId: null,
    padreNombre: null,
    areteBoton: false,
    areteBandera: false,
    raza: null,
  );
}

void main() {
  group('homeStatsProvider', () {
    test('counts activos by category plus vendidos and muertos', () async {
      final data = [
        _ganado(id: 1, tipo: 'toro', estado: GanadoEstado.activo),
        _ganado(id: 2, tipo: 'vaca', estado: GanadoEstado.activo),
        _ganado(id: 3, tipo: 'vaca', estado: GanadoEstado.activo),
        _ganado(id: 4, tipo: 'becerro', estado: GanadoEstado.activo),
        _ganado(id: 5, tipo: 'torito', estado: GanadoEstado.activo),
        _ganado(id: 6, tipo: 'becerra', estado: GanadoEstado.activo),
        _ganado(id: 7, tipo: 'vaca', estado: GanadoEstado.vendido),
        _ganado(id: 8, tipo: 'toro', estado: GanadoEstado.muerto),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      final stats = container.read(homeStatsProvider);

      expect(stats['total'], 8);
      expect(stats['activos'], 6);
      expect(stats['vendidos'], 1);
      expect(stats['Toros'], 1);
      expect(stats['Vacas'], 2);
      expect(stats['Toritos y Becerros'], 2);
      expect(stats['Becerras'], 1);
    });

    test('returns all zeros for empty list', () async {
      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(<GanadoData>[])),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      final stats = container.read(homeStatsProvider);

      expect(stats['total'], 0);
      expect(stats['activos'], 0);
      expect(stats['vendidos'], 0);
      expect(stats['Toros'], 0);
      expect(stats['Vacas'], 0);
      expect(stats['Toritos y Becerros'], 0);
      expect(stats['Becerras'], 0);
    });

    test('all vendidos means activos is zero', () async {
      final data = [
        _ganado(id: 1, tipo: 'vaca', estado: GanadoEstado.vendido),
        _ganado(id: 2, tipo: 'toro', estado: GanadoEstado.vendido),
        _ganado(id: 3, tipo: 'becerro', estado: GanadoEstado.vendido),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      final stats = container.read(homeStatsProvider);

      expect(stats['total'], 3);
      expect(stats['activos'], 0);
      expect(stats['vendidos'], 3);
      expect(stats['Toros'], 0);
      expect(stats['Vacas'], 0);
      expect(stats['Toritos y Becerros'], 0);
      expect(stats['Becerras'], 0);
    });
  });

  group('filteredGanadoProvider', () {
    test('returns all animals when search query is empty', () async {
      final data = [
        _ganado(id: 1, tipo: 'toro', estado: GanadoEstado.activo, nombre: 'Zeus'),
        _ganado(id: 2, tipo: 'vaca', estado: GanadoEstado.activo, nombre: 'Luna'),
        _ganado(id: 3, tipo: 'becerra', estado: GanadoEstado.activo, nombre: 'Rosa'),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      final result = container.read(filteredGanadoProvider);

      expect(result, hasLength(3));
    });

    test('filters by name (case insensitive)', () async {
      final data = [
        _ganado(id: 1, tipo: 'toro', estado: GanadoEstado.activo, nombre: 'Zeus'),
        _ganado(id: 2, tipo: 'vaca', estado: GanadoEstado.activo, nombre: 'Luna Azul'),
        _ganado(id: 3, tipo: 'becerra', estado: GanadoEstado.activo, nombre: 'Rosa'),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      container.read(searchQueryProvider.notifier).state = 'luna';
      final result = container.read(filteredGanadoProvider);

      expect(result, hasLength(1));
      expect(result.first.nombre, 'Luna Azul');
    });

    test('filters by arete number', () async {
      final data = [
        _ganado(id: 1, tipo: 'toro', estado: GanadoEstado.activo, nombre: 'Zeus', arete: 'A001'),
        _ganado(id: 2, tipo: 'vaca', estado: GanadoEstado.activo, nombre: 'Luna', arete: 'B002'),
        _ganado(id: 3, tipo: 'becerra', estado: GanadoEstado.activo, nombre: 'Rosa', arete: 'C003'),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      container.read(searchQueryProvider.notifier).state = 'b002';
      final result = container.read(filteredGanadoProvider);

      expect(result, hasLength(1));
      expect(result.first.nombre, 'Luna');
      expect(result.first.numeroArete, 'B002');
    });

    test('returns empty list when no matches found', () async {
      final data = [
        _ganado(id: 1, tipo: 'toro', estado: GanadoEstado.activo, nombre: 'Zeus'),
        _ganado(id: 2, tipo: 'vaca', estado: GanadoEstado.activo, nombre: 'Luna'),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      container.read(searchQueryProvider.notifier).state = 'NoExiste';
      final result = container.read(filteredGanadoProvider);

      expect(result, isEmpty);
    });
  });

  group('ganadoByStatusProvider', () {
    test('filters only activos by default', () async {
      final data = [
        _ganado(id: 1, tipo: 'toro', estado: GanadoEstado.activo),
        _ganado(id: 2, tipo: 'vaca', estado: GanadoEstado.vendido),
        _ganado(id: 3, tipo: 'becerra', estado: GanadoEstado.muerto),
        _ganado(id: 4, tipo: 'vaca', estado: GanadoEstado.activo),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      final result = container.read(ganadoByStatusProvider);

      expect(result, hasLength(2));
      expect(result.every((g) => g.estado == GanadoEstado.activo), isTrue);
    });

    test('filters vendidos when status filter is changed', () async {
      final data = [
        _ganado(id: 1, tipo: 'toro', estado: GanadoEstado.activo),
        _ganado(id: 2, tipo: 'vaca', estado: GanadoEstado.vendido),
        _ganado(id: 3, tipo: 'vaca', estado: GanadoEstado.vendido),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      container.read(ganadoStatusFilterProvider.notifier).state =
          GanadoEstado.vendido;
      final result = container.read(ganadoByStatusProvider);

      expect(result, hasLength(2));
      expect(result.every((g) => g.estado == GanadoEstado.vendido), isTrue);
    });
  });

  group('ganadoByCategoryProvider', () {
    test('returns all activos when category is null', () async {
      final data = [
        _ganado(id: 1, tipo: 'toro', estado: GanadoEstado.activo),
        _ganado(id: 2, tipo: 'vaca', estado: GanadoEstado.activo),
        _ganado(id: 3, tipo: 'becerra', estado: GanadoEstado.activo),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      final result = container.read(ganadoByCategoryProvider);

      expect(result, hasLength(3));
    });

    test('filters only Vacas when category is Vacas', () async {
      final data = [
        _ganado(id: 1, tipo: 'toro', estado: GanadoEstado.activo),
        _ganado(id: 2, tipo: 'vaca', estado: GanadoEstado.activo),
        _ganado(id: 3, tipo: 'becerra', estado: GanadoEstado.activo),
        _ganado(id: 4, tipo: 'vaca', estado: GanadoEstado.activo),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      container.read(ganadoCategoryFilterProvider.notifier).state = 'Vacas';
      final result = container.read(ganadoByCategoryProvider);

      expect(result, hasLength(2));
      expect(result.every((g) => g.tipo == 'vaca'), isTrue);
    });

    test('filters Becerros category includes becerro and torito', () async {
      final data = [
        _ganado(id: 1, tipo: 'becerro', estado: GanadoEstado.activo),
        _ganado(id: 2, tipo: 'torito', estado: GanadoEstado.activo),
        _ganado(id: 3, tipo: 'vaca', estado: GanadoEstado.activo),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      container.read(ganadoCategoryFilterProvider.notifier).state = 'Becerros';
      final result = container.read(ganadoByCategoryProvider);

      expect(result, hasLength(2));
      expect(
        result.every((g) => g.tipo == 'becerro' || g.tipo == 'torito'),
        isTrue,
      );
    });
  });

  group('groupedGanadoProvider', () {
    test('groups animals into the four standard categories', () async {
      final data = [
        _ganado(id: 1, tipo: 'toro', estado: GanadoEstado.activo, nombre: 'Zeus'),
        _ganado(id: 2, tipo: 'vaca', estado: GanadoEstado.activo, nombre: 'Luna'),
        _ganado(id: 3, tipo: 'becerro', estado: GanadoEstado.activo, nombre: 'Toby'),
        _ganado(id: 4, tipo: 'becerra', estado: GanadoEstado.activo, nombre: 'Rosa'),
        _ganado(id: 5, tipo: 'torito', estado: GanadoEstado.activo, nombre: 'Bravo'),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      final grouped = container.read(groupedGanadoProvider);

      expect(grouped['Toros']?.length, 1);
      expect(grouped['Vacas']?.length, 1);
      expect(grouped['Toritos y Becerros']?.length, 2);
      expect(grouped['Becerras']?.length, 1);
    });

    test('sorts animals alphabetically within groups', () async {
      final data = [
        _ganado(id: 1, tipo: 'vaca', estado: GanadoEstado.activo, nombre: 'Zara'),
        _ganado(id: 2, tipo: 'vaca', estado: GanadoEstado.activo, nombre: 'Alfa'),
        _ganado(id: 3, tipo: 'vaca', estado: GanadoEstado.activo, nombre: 'Media'),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      final vacas = container.read(groupedGanadoProvider)['Vacas']!;

      expect(vacas[0].nombre, 'Alfa');
      expect(vacas[1].nombre, 'Media');
      expect(vacas[2].nombre, 'Zara');
    });
  });
}
