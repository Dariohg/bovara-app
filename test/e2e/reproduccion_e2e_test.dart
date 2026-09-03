import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/reproduccion/data/reproduccion_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/test_db.dart';
import 'helpers/test_data.dart';

void main() {
  late AppDatabase db;
  late ReproduccionRepository repository;
  late TestData data;

  setUp(() {
    db = createTestDb();
    repository = ReproduccionRepository(db.reproduccionDao);
    data = TestData(db);
  });

  tearDown(() async => await db.close());

  test('1. Save a celo event and verify it appears in historial', () async {
    final vacaId = await data.insertVaca(nombre: 'Luna');
    final fecha = DateTime(2026, 3, 10);

    final eventId = await repository.saveEvento(
      ganadoId: vacaId,
      tipoEvento: 'celo',
      fechaEvento: fecha,
    );

    expect(eventId, greaterThan(0));

    final historial = await repository.getHistorial(vacaId).first;
    expect(historial, hasLength(1));
    expect(historial.first.id, eventId);
    expect(historial.first.ganadoId, vacaId);
    expect(historial.first.tipoEvento, 'celo');
    expect(historial.first.fechaEvento, fecha);
  });

  test('2. Save a servicio event with observaciones', () async {
    final vacaId = await data.insertVaca(nombre: 'Estrella');
    final fecha = DateTime(2026, 4, 5);

    final eventId = await repository.saveEvento(
      ganadoId: vacaId,
      tipoEvento: 'servicio',
      fechaEvento: fecha,
      observaciones: 'Inseminacion artificial con semen importado',
    );

    final historial = await repository.getHistorial(vacaId).first;
    expect(historial, hasLength(1));

    final evento = historial.first;
    expect(evento.id, eventId);
    expect(evento.tipoEvento, 'servicio');
    expect(evento.observaciones, 'Inseminacion artificial con semen importado');
  });

  test('3. Save a parto event with fechaProbableParto', () async {
    final vacaId = await data.insertVaca(nombre: 'Paloma');
    final fechaEvento = DateTime(2026, 5, 1);
    final fechaParto = DateTime(2027, 2, 10);

    final eventId = await repository.saveEvento(
      ganadoId: vacaId,
      tipoEvento: 'parto',
      fechaEvento: fechaEvento,
      fechaProbableParto: fechaParto,
    );

    final historial = await repository.getHistorial(vacaId).first;
    expect(historial, hasLength(1));

    final evento = historial.first;
    expect(evento.id, eventId);
    expect(evento.tipoEvento, 'parto');
    expect(evento.fechaEvento, fechaEvento);
    expect(evento.fechaProbableParto, fechaParto);
  });

  test(
    '4. Save multiple events for one animal — verify ordering and count',
    () async {
      final vacaId = await data.insertVaca(nombre: 'Canela');

      final fechaCelo = DateTime(2026, 1, 10);
      final fechaServicio = DateTime(2026, 1, 15);
      final fechaDiagnostico = DateTime(2026, 3, 1);

      await repository.saveEvento(
        ganadoId: vacaId,
        tipoEvento: 'celo',
        fechaEvento: fechaCelo,
      );
      await repository.saveEvento(
        ganadoId: vacaId,
        tipoEvento: 'servicio',
        fechaEvento: fechaServicio,
        observaciones: 'Monta natural',
      );
      await repository.saveEvento(
        ganadoId: vacaId,
        tipoEvento: 'diagnostico_gestacion',
        fechaEvento: fechaDiagnostico,
        resultado: 'positivo',
      );

      final historial = await repository.getHistorial(vacaId).first;
      expect(historial, hasLength(3));

      // DAO orders by fechaEvento DESC, so most recent first
      expect(historial[0].tipoEvento, 'diagnostico_gestacion');
      expect(historial[1].tipoEvento, 'servicio');
      expect(historial[2].tipoEvento, 'celo');
    },
  );

  test('5. Update an existing event — verify changes persist', () async {
    final vacaId = await data.insertVaca(nombre: 'Mora');
    final fecha = DateTime(2026, 6, 1);

    final eventId = await repository.saveEvento(
      ganadoId: vacaId,
      tipoEvento: 'celo',
      fechaEvento: fecha,
      observaciones: 'Observacion original',
    );

    // Update the event: change tipo, add resultado, change observaciones
    final updatedFecha = DateTime(2026, 6, 2);
    await repository.saveEvento(
      id: eventId,
      ganadoId: vacaId,
      tipoEvento: 'servicio',
      fechaEvento: updatedFecha,
      resultado: 'pendiente',
      observaciones: 'Observacion actualizada',
    );

    final historial = await repository.getHistorial(vacaId).first;
    expect(historial, hasLength(1));

    final evento = historial.first;
    expect(evento.id, eventId);
    expect(evento.tipoEvento, 'servicio');
    expect(evento.fechaEvento, updatedFecha);
    expect(evento.resultado, 'pendiente');
    expect(evento.observaciones, 'Observacion actualizada');
  });

  test('6. Delete an event — verify it is removed from historial', () async {
    final vacaId = await data.insertVaca(nombre: 'Flor');
    final fecha1 = DateTime(2026, 7, 1);
    final fecha2 = DateTime(2026, 7, 10);

    final id1 = await repository.saveEvento(
      ganadoId: vacaId,
      tipoEvento: 'celo',
      fechaEvento: fecha1,
    );
    final id2 = await repository.saveEvento(
      ganadoId: vacaId,
      tipoEvento: 'servicio',
      fechaEvento: fecha2,
    );

    // Verify both exist
    var historial = await repository.getHistorial(vacaId).first;
    expect(historial, hasLength(2));

    // Delete the first event
    await repository.deleteEvento(id1);

    historial = await repository.getHistorial(vacaId).first;
    expect(historial, hasLength(1));
    expect(historial.first.id, id2);
    expect(historial.first.tipoEvento, 'servicio');
  });

  test(
    '7. Events for different animals do not leak into each other historial',
    () async {
      final vaca1 = await data.insertVaca(nombre: 'Vaca A');
      final vaca2 = await data.insertVaca(nombre: 'Vaca B');

      await repository.saveEvento(
        ganadoId: vaca1,
        tipoEvento: 'celo',
        fechaEvento: DateTime(2026, 8, 1),
      );
      await repository.saveEvento(
        ganadoId: vaca1,
        tipoEvento: 'servicio',
        fechaEvento: DateTime(2026, 8, 5),
      );
      await repository.saveEvento(
        ganadoId: vaca2,
        tipoEvento: 'parto',
        fechaEvento: DateTime(2026, 8, 10),
      );

      final historial1 = await repository.getHistorial(vaca1).first;
      final historial2 = await repository.getHistorial(vaca2).first;

      expect(historial1, hasLength(2));
      expect(historial2, hasLength(1));

      // All events in historial1 belong to vaca1
      for (final e in historial1) {
        expect(e.ganadoId, vaca1);
      }

      // The single event in historial2 belongs to vaca2
      expect(historial2.first.ganadoId, vaca2);
      expect(historial2.first.tipoEvento, 'parto');
    },
  );

  test(
    '8. Full reproductive cycle: celo -> servicio -> diagnostico_gestacion -> parto',
    () async {
      final vacaId = await data.insertVaca(nombre: 'Reina');

      // Step 1: Celo detected
      final fechaCelo = DateTime(2026, 1, 5);
      final celoId = await repository.saveEvento(
        ganadoId: vacaId,
        tipoEvento: 'celo',
        fechaEvento: fechaCelo,
        observaciones: 'Celo detectado visualmente',
      );

      var historial = await repository.getHistorial(vacaId).first;
      expect(historial, hasLength(1));
      expect(historial.first.tipoEvento, 'celo');

      // Step 2: Servicio (breeding)
      final fechaServicio = DateTime(2026, 1, 6);
      final fechaProbableParto = DateTime(2026, 10, 16);
      final servicioId = await repository.saveEvento(
        ganadoId: vacaId,
        tipoEvento: 'servicio',
        fechaEvento: fechaServicio,
        fechaProbableParto: fechaProbableParto,
        observaciones: 'Monta natural con toro Bravo',
      );

      historial = await repository.getHistorial(vacaId).first;
      expect(historial, hasLength(2));

      // Step 3: Diagnostico gestacion — positivo
      final fechaDiagnostico = DateTime(2026, 3, 10);
      final diagnosticoId = await repository.saveEvento(
        ganadoId: vacaId,
        tipoEvento: 'diagnostico_gestacion',
        fechaEvento: fechaDiagnostico,
        resultado: 'positivo',
        observaciones: 'Palpacion rectal confirma gestacion',
      );

      historial = await repository.getHistorial(vacaId).first;
      expect(historial, hasLength(3));

      // Verify diagnostico has resultado positivo
      final diagnostico = historial.firstWhere(
        (e) => e.id == diagnosticoId,
      );
      expect(diagnostico.resultado, 'positivo');

      // Step 4: Parto
      final fechaParto = DateTime(2026, 10, 14);
      final partoId = await repository.saveEvento(
        ganadoId: vacaId,
        tipoEvento: 'parto',
        fechaEvento: fechaParto,
        resultado: 'exitoso',
        observaciones: 'Parto sin complicaciones, cria macho',
      );

      historial = await repository.getHistorial(vacaId).first;
      expect(historial, hasLength(4));

      // Verify all event IDs are distinct
      final ids = historial.map((e) => e.id).toSet();
      expect(ids, containsAll([celoId, servicioId, diagnosticoId, partoId]));

      // Verify chronological order (DESC: most recent first)
      expect(historial[0].tipoEvento, 'parto');
      expect(historial[1].tipoEvento, 'diagnostico_gestacion');
      expect(historial[2].tipoEvento, 'servicio');
      expect(historial[3].tipoEvento, 'celo');

      // Verify all events belong to the same animal
      for (final e in historial) {
        expect(e.ganadoId, vacaId);
      }
    },
  );
}
