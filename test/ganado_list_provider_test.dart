import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/home/presentation/providers/home_providers.dart';
import 'package:bovara_multiplatform/features/ganado/presentation/providers/ganado_list_provider.dart';

GanadoData _g({
  required int id,
  required String tipo,
  String estado = 'activo',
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
  group('ganadoByStatusProvider', () {
    test('filters by status correctly', () async {
      final data = [
        _g(id: 1, tipo: 'toro', estado: 'activo'),
        _g(id: 2, tipo: 'vaca', estado: 'vendido'),
        _g(id: 3, tipo: 'becerra', estado: 'activo'),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      final activos = container.read(ganadoByStatusProvider);
      expect(activos.length, 2);
      expect(activos.every((g) => g.estado == 'activo'), isTrue);
    });
  });

  group('ganadoByCategoryProvider', () {
    test('filters vacas when category is Vacas', () async {
      final data = [
        _g(id: 1, tipo: 'toro', estado: 'activo'),
        _g(id: 2, tipo: 'vaca', estado: 'activo'),
        _g(id: 3, tipo: 'becerra', estado: 'activo'),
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
      expect(result.length, 1);
      expect(result.first.tipo, 'vaca');
    });

    test('returns all when category is null', () async {
      final data = [
        _g(id: 1, tipo: 'toro', estado: 'activo'),
        _g(id: 2, tipo: 'vaca', estado: 'activo'),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      final result = container.read(ganadoByCategoryProvider);
      expect(result.length, 2);
    });
  });

  group('ganadoBySearchProvider', () {
    test('filters by search query', () async {
      final data = [
        _g(id: 1, tipo: 'toro', estado: 'activo', nombre: 'Ramón'),
        _g(id: 2, tipo: 'vaca', estado: 'activo', nombre: 'Luna'),
        _g(id: 3, tipo: 'becerra', estado: 'activo', arete: 'A001'),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      container.read(ganadoSearchQueryProvider.notifier).state = 'luna';
      final result = container.read(ganadoBySearchProvider);
      expect(result.length, 1);
      expect(result.first.nombre, 'Luna');
    });

    test('returns all when query is empty', () async {
      final data = [
        _g(id: 1, tipo: 'toro', estado: 'activo', nombre: 'A'),
        _g(id: 2, tipo: 'vaca', estado: 'activo', nombre: 'B'),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      final result = container.read(ganadoBySearchProvider);
      expect(result.length, 2);
    });
  });

  group('groupedGanadoProvider', () {
    test('groups animals by type', () async {
      final data = [
        _g(id: 1, tipo: 'toro', estado: 'activo', nombre: 'Zeus'),
        _g(id: 2, tipo: 'vaca', estado: 'activo', nombre: 'Luna'),
        _g(id: 3, tipo: 'vaca', estado: 'activo', nombre: 'Estrella'),
        _g(id: 4, tipo: 'becerra', estado: 'activo', nombre: 'Rosa'),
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
      expect(grouped['Vacas']?.length, 2);
      expect(grouped['Becerras']?.length, 1);
    });

    test('sorts animals alphabetically within groups', () async {
      final data = [
        _g(id: 1, tipo: 'vaca', estado: 'activo', nombre: 'Zara'),
        _g(id: 2, tipo: 'vaca', estado: 'activo', nombre: 'Alfa'),
        _g(id: 3, tipo: 'vaca', estado: 'activo', nombre: 'Media'),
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
