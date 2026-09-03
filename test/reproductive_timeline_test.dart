import 'package:flutter_test/flutter_test.dart';
import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/reproduccion/domain/reproductive_timeline.dart';

EventosReproductivo _evento({
  required int id,
  required String tipo,
  required DateTime fecha,
  String? resultado,
  DateTime? fechaProbableParto,
  String? observaciones,
}) {
  return EventosReproductivo(
    id: id,
    ganadoId: 10,
    tipoEvento: tipo,
    fechaEvento: fecha,
    resultado: resultado,
    fechaProbableParto: fechaProbableParto,
    observaciones: observaciones,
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

void main() {
  test('detecta retorno a celo y abre nuevo ciclo', () {
    final base = DateTime(2026, 1, 1);
    final eventos = [
      _evento(id: 1, tipo: 'celo', fecha: base),
      _evento(
        id: 2,
        tipo: 'monta',
        fecha: base.add(const Duration(days: 1)),
        fechaProbableParto: base.add(const Duration(days: 284)),
      ),
      _evento(id: 3, tipo: 'celo', fecha: base.add(const Duration(days: 22))),
    ];

    final timeline = buildReproductiveTimeline(
      eventos: eventos,
      crias: const [],
    );

    expect(timeline.ciclos.length, 2);
    expect(
      timeline.ciclos.any((c) => c.outcome == ReproCycleOutcome.retornoCelo),
      isTrue,
    );
    expect(timeline.ciclos.first.outcome, ReproCycleOutcome.abierto);
  });

  test('marca preniez probable cuando no hay retorno tras servicio', () {
    final base = DateTime(2026, 2, 1);
    final eventos = [
      _evento(
        id: 1,
        tipo: 'inseminacion',
        fecha: base,
        fechaProbableParto: base.add(const Duration(days: 283)),
      ),
    ];

    final timeline = buildReproductiveTimeline(
      eventos: eventos,
      crias: const [],
      now: base.add(const Duration(days: 30)),
    );

    expect(timeline.ciclos.single.outcome, ReproCycleOutcome.abierto);
    expect(
      timeline.ciclos.single.fases.any(
        (f) => f.kind == ReproPhaseKind.preniezProbable,
      ),
      isTrue,
    );
    expect(timeline.estadoActual?.titulo, 'Puede estar preñada');
  });

  test('cierra en parto y relaciona cria del ciclo', () {
    final servicio = DateTime(2026, 1, 5);
    final parto = servicio.add(const Duration(days: 283));

    final eventos = [
      _evento(id: 1, tipo: 'monta', fecha: servicio, fechaProbableParto: parto),
      _evento(id: 2, tipo: 'parto', fecha: parto),
    ];

    final crias = [
      _cria(
        id: 55,
        fechaNacimiento: parto.add(const Duration(days: 1)),
        nombre: 'Nina',
      ),
    ];

    final timeline = buildReproductiveTimeline(eventos: eventos, crias: crias);

    final ciclo = timeline.ciclos.single;
    expect(ciclo.outcome, ReproCycleOutcome.partoExitoso);
    expect(ciclo.criasNacimiento.length, 1);
    expect(ciclo.criasNacimiento.single.nombre, 'Nina');
  });

  test(
    'cierre manual cierra proceso y habilita nuevo proceso sin bloqueo posparto',
    () {
      final base = DateTime(2026, 4, 1);
      final eventos = [
        _evento(id: 1, tipo: 'celo', fecha: base),
        _evento(
          id: 2,
          tipo: 'cierre_manual',
          fecha: base.add(const Duration(days: 5)),
        ),
      ];

      final timeline = buildReproductiveTimeline(
        eventos: eventos,
        crias: const [],
        now: base.add(const Duration(days: 6)),
      );

      expect(timeline.ciclos.single.outcome, ReproCycleOutcome.cierreManual);
      expect(timeline.puedeIniciarNuevoProceso, isTrue);
    },
  );

  test('postparto bloquea nuevo proceso 40 dias por defecto', () {
    final parto = DateTime(2026, 5, 1);
    final eventos = [_evento(id: 1, tipo: 'parto', fecha: parto)];

    final timelineBloqueado = buildReproductiveTimeline(
      eventos: eventos,
      crias: const [],
      now: parto.add(const Duration(days: 10)),
    );
    expect(timelineBloqueado.puedeIniciarNuevoProceso, isFalse);

    final timelineLibre = buildReproductiveTimeline(
      eventos: eventos,
      crias: const [],
      now: parto.add(const Duration(days: 45)),
    );
    expect(timelineLibre.puedeIniciarNuevoProceso, isTrue);
  });
}
