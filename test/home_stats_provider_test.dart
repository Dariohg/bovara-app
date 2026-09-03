import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/home/presentation/providers/home_providers.dart';

GanadoData _ganado({
  required int id,
  required String tipo,
  required String estado,
}) {
  return GanadoData(
    id: id,
    numeroArete: null,
    nombre: null,
    sexo: 'hembra',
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
  test('homeStatsProvider cuenta activos por categoría y vendidos', () async {
    final data = [
      _ganado(id: 1, tipo: 'toro', estado: 'activo'),
      _ganado(id: 2, tipo: 'vaca', estado: 'activo'),
      _ganado(id: 3, tipo: 'becerro', estado: 'activo'),
      _ganado(id: 4, tipo: 'torito', estado: 'activo'),
      _ganado(id: 5, tipo: 'becerra', estado: 'activo'),
      _ganado(id: 6, tipo: 'vaca', estado: 'vendido'),
      _ganado(id: 7, tipo: 'toro', estado: 'muerto'),
    ];

    final container = ProviderContainer(
      overrides: [allGanadoProvider.overrideWith((ref) => Stream.value(data))],
    );
    addTearDown(container.dispose);

    await container.read(allGanadoProvider.future);
    final stats = container.read(homeStatsProvider);

    expect(stats['total'], 7);
    expect(stats['activos'], 5);
    expect(stats['vendidos'], 1);
    expect(stats['Toros'], 1);
    expect(stats['Vacas'], 1);
    expect(stats['Toritos y Becerros'], 2);
    expect(stats['Becerras'], 1);
  });
}
