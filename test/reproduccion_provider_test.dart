import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:bovara_multiplatform/features/reproduccion/data/reproduccion_repository.dart';
import 'package:bovara_multiplatform/features/reproduccion/domain/reproductive_timeline.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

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

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> crearVaca({String? nombre}) {
    return db.ganadoDao.insertGanado(
      GanadoCompanion.insert(
        nombre: Value(nombre),
        sexo: 'hembra',
        tipo: 'vaca',
        estado: const Value(GanadoEstado.activo),
      ),
    );
  }

  group('reproduccionHistorial via repository', () {
    test('returns events filtered by animal ID', () async {
      final id1 = await crearVaca(nombre: 'Luna');
      final id2 = await crearVaca(nombre: 'Brisa');
      final repo = ReproduccionRepository(db.reproduccionDao);

      await repo.saveEvento(
        ganadoId: id1,
        tipoEvento: 'celo',
        fechaEvento: DateTime(2026, 3, 1),
      );
      await repo.saveEvento(
        ganadoId: id1,
        tipoEvento: 'monta',
        fechaEvento: DateTime(2026, 3, 2),
        fechaProbableParto: DateTime(2026, 12, 10),
      );
      await repo.saveEvento(
        ganadoId: id2,
        tipoEvento: 'celo',
        fechaEvento: DateTime(2026, 3, 5),
      );

      final historial1 = await repo.getHistorial(id1).first;
      expect(historial1.length, 2);
      expect(historial1.every((e) => e.ganadoId == id1), isTrue);

      final historial2 = await repo.getHistorial(id2).first;
      expect(historial2.length, 1);
      expect(historial2.single.tipoEvento, 'celo');
    });

    test('saveEvento inserts and updates correctly', () async {
      final id = await crearVaca(nombre: 'Luna');
      final repo = ReproduccionRepository(db.reproduccionDao);

      final eventId = await repo.saveEvento(
        ganadoId: id,
        tipoEvento: 'monta',
        fechaEvento: DateTime(2026, 4, 1),
        observaciones: 'Primera monta',
      );

      var historial = await repo.getHistorial(id).first;
      expect(historial.length, 1);
      expect(historial.single.observaciones, 'Primera monta');

      // Update
      await repo.saveEvento(
        id: eventId,
        ganadoId: id,
        tipoEvento: 'monta',
        fechaEvento: DateTime(2026, 4, 1),
        observaciones: 'Monta actualizada',
      );

      historial = await repo.getHistorial(id).first;
      expect(historial.length, 1);
      expect(historial.single.observaciones, 'Monta actualizada');
    });
  });

  group('buildReproductiveTimeline', () {
    test('empty events produces empty timeline', () {
      final timeline = buildReproductiveTimeline(
        eventos: const [],
        crias: const [],
      );

      expect(timeline.ciclos, isEmpty);
      expect(timeline.estadoActual, isNull);
      expect(timeline.preguntaPendiente, isNull);
      expect(timeline.puedeIniciarNuevoProceso, isTrue);
    });

    test('single celo event creates open cycle with chooseService question', () {
      final base = DateTime(2026, 3, 1);
      final eventos = [
        _evento(id: 1, tipo: 'celo', fecha: base),
      ];

      final timeline = buildReproductiveTimeline(
        eventos: eventos,
        crias: const [],
        now: base.add(const Duration(days: 1)),
      );

      expect(timeline.ciclos.length, 1);
      expect(timeline.ciclos.single.outcome, ReproCycleOutcome.abierto);
      expect(timeline.preguntaPendiente, isNotNull);
      expect(
        timeline.preguntaPendiente!.type,
        ReproPromptType.chooseService,
      );
    });

    test('monta followed by waiting period generates serviceOutcome question', () {
      final base = DateTime(2026, 3, 1);
      final eventos = [
        _evento(
          id: 1,
          tipo: 'monta',
          fecha: base,
          fechaProbableParto: base.add(const Duration(days: 283)),
        ),
      ];

      final timeline = buildReproductiveTimeline(
        eventos: eventos,
        crias: const [],
        now: base.add(const Duration(days: 20)),
      );

      expect(timeline.ciclos.single.outcome, ReproCycleOutcome.abierto);
      expect(timeline.preguntaPendiente, isNotNull);
      expect(
        timeline.preguntaPendiente!.type,
        ReproPromptType.serviceOutcome,
      );
    });

    test('monta followed by long wait generates pregnancyCheck question', () {
      final base = DateTime(2026, 3, 1);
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
        now: base.add(const Duration(days: 35)),
      );

      expect(timeline.preguntaPendiente, isNotNull);
      expect(
        timeline.preguntaPendiente!.type,
        ReproPromptType.pregnancyCheck,
      );
    });

    test('palpacion vacia closes cycle', () {
      final base = DateTime(2026, 3, 1);
      final eventos = [
        _evento(id: 1, tipo: 'monta', fecha: base),
        _evento(
          id: 2,
          tipo: 'palpacion',
          fecha: base.add(const Duration(days: 30)),
          resultado: 'vacia',
        ),
      ];

      final timeline = buildReproductiveTimeline(
        eventos: eventos,
        crias: const [],
        now: base.add(const Duration(days: 35)),
      );

      expect(timeline.ciclos.single.outcome, ReproCycleOutcome.vaciaConfirmada);
      expect(timeline.ciclos.single.cerrado, isTrue);
    });

    test('aborto closes cycle', () {
      final base = DateTime(2026, 3, 1);
      final eventos = [
        _evento(id: 1, tipo: 'monta', fecha: base),
        _evento(
          id: 2,
          tipo: 'aborto',
          fecha: base.add(const Duration(days: 60)),
        ),
      ];

      final timeline = buildReproductiveTimeline(
        eventos: eventos,
        crias: const [],
      );

      expect(timeline.ciclos.single.outcome, ReproCycleOutcome.aborto);
    });

    test('palpacion prenada followed by parto closes cycle', () {
      final base = DateTime(2026, 3, 1);
      final parto = base.add(const Duration(days: 283));
      final eventos = [
        _evento(
          id: 1,
          tipo: 'monta',
          fecha: base,
          fechaProbableParto: parto,
        ),
        _evento(
          id: 2,
          tipo: 'palpacion',
          fecha: base.add(const Duration(days: 45)),
          resultado: 'preñada',
        ),
        _evento(id: 3, tipo: 'parto', fecha: parto),
      ];

      final timeline = buildReproductiveTimeline(
        eventos: eventos,
        crias: const [],
      );

      expect(timeline.ciclos.single.outcome, ReproCycleOutcome.partoExitoso);
      expect(
        timeline.ciclos.single.fases.any(
          (f) => f.kind == ReproPhaseKind.palpacionPrenada,
        ),
        isTrue,
      );
    });

    test('multiple cycles are numbered correctly', () {
      final base = DateTime(2026, 1, 1);
      final eventos = [
        _evento(id: 1, tipo: 'celo', fecha: base),
        _evento(
          id: 2,
          tipo: 'monta',
          fecha: base.add(const Duration(days: 1)),
        ),
        // Return to heat -> closes cycle 1
        _evento(
          id: 3,
          tipo: 'celo',
          fecha: base.add(const Duration(days: 22)),
        ),
        // New service in cycle 2
        _evento(
          id: 4,
          tipo: 'inseminacion',
          fecha: base.add(const Duration(days: 23)),
          fechaProbableParto: base.add(const Duration(days: 306)),
        ),
        // Parto closes cycle 2
        _evento(
          id: 5,
          tipo: 'parto',
          fecha: base.add(const Duration(days: 306)),
        ),
      ];

      final timeline = buildReproductiveTimeline(
        eventos: eventos,
        crias: const [],
      );

      // Cycles are returned in reversed order (most recent first)
      expect(timeline.ciclos.length, 2);
      // Most recent is first
      expect(timeline.ciclos.first.outcome, ReproCycleOutcome.partoExitoso);
      expect(timeline.ciclos.last.outcome, ReproCycleOutcome.retornoCelo);
    });

    test('status shows "Puede estar preñada" after long wait', () {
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

      expect(timeline.estadoActual, isNotNull);
      expect(timeline.estadoActual!.titulo, 'Puede estar preñada');
    });

    test('status shows "En seguimiento" in early wait period', () {
      final base = DateTime(2026, 2, 1);
      final eventos = [
        _evento(
          id: 1,
          tipo: 'monta',
          fecha: base,
          fechaProbableParto: base.add(const Duration(days: 283)),
        ),
      ];

      final timeline = buildReproductiveTimeline(
        eventos: eventos,
        crias: const [],
        now: base.add(const Duration(days: 10)),
      );

      expect(timeline.estadoActual, isNotNull);
      expect(
        timeline.estadoActual!.titulo,
        'En seguimiento despues del servicio',
      );
    });

    test('status shows "En celo" when last event is celo', () {
      final base = DateTime(2026, 2, 1);
      final eventos = [
        _evento(id: 1, tipo: 'celo', fecha: base),
      ];

      final timeline = buildReproductiveTimeline(
        eventos: eventos,
        crias: const [],
        now: base.add(const Duration(days: 1)),
      );

      expect(timeline.estadoActual, isNotNull);
      expect(timeline.estadoActual!.titulo, 'En celo');
    });
  });

  group('buildProcessLabel', () {
    test('generates correct labels for each outcome', () {
      final base = DateTime(2026, 1, 1);
      final open = ReproCycle(
        numero: 1,
        inicio: base,
        fin: null,
        outcome: ReproCycleOutcome.abierto,
        fases: const [],
        criasNacimiento: const [],
        eventoIds: const [],
      );
      expect(buildProcessLabel(open), contains('En curso'));

      final partoFinished = ReproCycle(
        numero: 2,
        inicio: base,
        fin: base.add(const Duration(days: 283)),
        outcome: ReproCycleOutcome.partoExitoso,
        fases: const [],
        criasNacimiento: const [],
        eventoIds: const [],
      );
      expect(buildProcessLabel(partoFinished), contains('Parto'));
    });
  });
}
