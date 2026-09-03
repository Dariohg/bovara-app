import 'package:flutter_test/flutter_test.dart';
import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/produccion/domain/produccion_extensions.dart';

ProduccionLecheData _orde({
  required int id,
  required DateTime fecha,
  required double litros,
}) {
  return ProduccionLecheData(
    id: id,
    ganadoId: 10,
    fecha: fecha,
    litros: litros,
  );
}

GanadoData _cria({
  required int id,
  required DateTime fechaNacimiento,
  String? nombre,
}) {
  return GanadoData(
    id: id,
    numeroArete: 'C$id',
    nombre: nombre,
    sexo: 'hembra',
    tipo: 'becerra',
    color: null,
    fechaNacimiento: fechaNacimiento,
    estado: 'activo',
    fechaRegistro: fechaNacimiento,
    imagenUrl: null,
    notas: null,
    madreId: 10,
    padreId: null,
    padreNombre: null,
    areteBoton: false,
    areteBandera: false,
    raza: null,
  );
}

EventosReproductivo _evento({
  required int id,
  required String tipo,
  required DateTime fecha,
}) {
  return EventosReproductivo(
    id: id,
    ganadoId: 10,
    tipoEvento: tipo,
    fechaEvento: fecha,
    resultado: null,
    fechaProbableParto: null,
    observaciones: null,
  );
}

void main() {
  test('usa fecha de parto como corte principal del ciclo', () {
    final parto = DateTime(2026, 3, 10);
    final registros = [
      _orde(id: 1, fecha: DateTime(2026, 3, 8), litros: 6),
      _orde(id: 2, fecha: DateTime(2026, 3, 11), litros: 7),
      _orde(id: 3, fecha: DateTime(2026, 3, 12), litros: 8),
    ];

    final data = registros.calcularLactancia(
      crias: const [],
      eventosReproductivos: [_evento(id: 1, tipo: 'parto', fecha: parto)],
    );

    expect(data.fechaInicioCiclo, parto);
    expect(data.registrosCiclo.length, 2);
    expect(data.registrosCiclo.first.id, 2);
    expect(data.nombreCria, 'Ultimo parto');
  });

  test('si no hay parto, usa la cria mas reciente como corte', () {
    final registros = [
      _orde(id: 1, fecha: DateTime(2026, 1, 20), litros: 5),
      _orde(id: 2, fecha: DateTime(2026, 2, 5), litros: 7),
      _orde(id: 3, fecha: DateTime(2026, 2, 15), litros: 8),
    ];

    final cria = _cria(
      id: 50,
      fechaNacimiento: DateTime(2026, 2, 1),
      nombre: 'Luna',
    );
    final data = registros.calcularLactancia(
      crias: [cria],
      eventosReproductivos: const [],
    );

    expect(data.fechaInicioCiclo, cria.fechaNacimiento);
    expect(data.registrosCiclo.length, 2);
    expect(data.nombreCria, 'Luna');
  });
}
