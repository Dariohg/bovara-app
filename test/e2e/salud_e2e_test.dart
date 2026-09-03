import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/salud/data/salud_dao.dart';
import 'package:bovara_multiplatform/features/salud/data/salud_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_db.dart';
import 'helpers/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Stub the flutter_local_notifications platform channel so that
  // NotificationService.cancelar does not throw MissingPluginException.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('dexterous.com/flutter/local_notifications'),
    (MethodCall methodCall) async => null,
  );

  late AppDatabase db;
  late SaludRepository repository;
  late TestData data;

  setUp(() {
    db = createTestDb();
    repository = SaludRepository(db.saludDao);
    data = TestData(db);
  });

  tearDown(() async => await db.close());

  group('Salud E2E', () {
    test('register a vaccination event and verify it appears in historial',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Luna');
      final fecha = DateTime(2026, 6, 1);

      await repository.registrarEvento(
        ganadoId: vacaId,
        fecha: fecha,
        tipo: 'Vacuna',
        producto: 'Clostridial',
      );

      final historial = await repository.getHistorial(vacaId).first;

      expect(historial, hasLength(1));
      expect(historial.first.ganadoId, vacaId);
      expect(historial.first.tipo, 'Vacuna');
      expect(historial.first.producto, 'Clostridial');
    });

    test(
        'register multiple health events (vacuna, desparasitacion) and verify both show up',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Estrella');

      await repository.registrarEvento(
        ganadoId: vacaId,
        fecha: DateTime(2026, 5, 1),
        tipo: 'Vacuna',
        producto: 'Brucelosis',
      );
      await repository.registrarEvento(
        ganadoId: vacaId,
        fecha: DateTime(2026, 5, 15),
        tipo: 'Desparasitacion',
        producto: 'Ivermectina',
      );

      final historial = await repository.getHistorial(vacaId).first;

      expect(historial, hasLength(2));
      final tipos = historial.map((e) => e.tipo).toSet();
      expect(tipos, containsAll(['Vacuna', 'Desparasitacion']));
    });

    test('event fields are stored correctly (tipo, producto, dosis, observaciones)',
        () async {
      final toroId = await data.insertToro(nombre: 'Titan');
      final fecha = DateTime(2026, 7, 10);

      await repository.registrarEvento(
        ganadoId: toroId,
        fecha: fecha,
        tipo: 'Vacuna',
        producto: 'Derriengue',
        dosis: '5ml',
        observaciones: 'Aplicada en cuello',
      );

      final historial = await repository.getHistorial(toroId).first;

      expect(historial, hasLength(1));
      final evento = historial.first;
      expect(evento.ganadoId, toroId);
      expect(evento.fecha, fecha);
      expect(evento.tipo, 'Vacuna');
      expect(evento.producto, 'Derriengue');
      expect(evento.dosis, '5ml');
      expect(evento.observaciones, 'Aplicada en cuello');
    });

    test(
        'registrar lote event for multiple animals creates one event per animal',
        () async {
      final id1 = await data.insertVaca(nombre: 'Paloma');
      final id2 = await data.insertVaca(nombre: 'Canela');
      final id3 = await data.insertToro(nombre: 'Bravo');
      final fecha = DateTime(2026, 8, 1);

      final insertedIds = await repository.registrarEventoLote(
        ganadoIds: [id1, id2, id3],
        fecha: fecha,
        tipo: 'Vacuna',
        producto: 'Clostridial',
        dosis: '3ml',
        loteId: 'LOTE-001',
      );

      expect(insertedIds, hasLength(3));

      // Verify each animal has exactly one event
      final historial1 = await repository.getHistorial(id1).first;
      final historial2 = await repository.getHistorial(id2).first;
      final historial3 = await repository.getHistorial(id3).first;

      expect(historial1, hasLength(1));
      expect(historial2, hasLength(1));
      expect(historial3, hasLength(1));
    });

    test('lote events have esLote=true and share the same loteId', () async {
      final id1 = await data.insertVaca(nombre: 'Mariposa');
      final id2 = await data.insertVaca(nombre: 'Perla');
      final fecha = DateTime(2026, 8, 5);

      await repository.registrarEventoLote(
        ganadoIds: [id1, id2],
        fecha: fecha,
        tipo: 'Desparasitacion',
        producto: 'Ivermectina',
        loteId: 'LOTE-DESP-01',
      );

      final historial1 = await repository.getHistorial(id1).first;
      final historial2 = await repository.getHistorial(id2).first;

      expect(historial1.first.esLote, isTrue);
      expect(historial2.first.esLote, isTrue);
      expect(historial1.first.loteId, 'LOTE-DESP-01');
      expect(historial2.first.loteId, 'LOTE-DESP-01');
    });

    test('proximaDosis is stored correctly when provided', () async {
      final vacaId = await data.insertVaca(nombre: 'Diamante');
      final fecha = DateTime(2026, 6, 1);
      final proxima = DateTime(2026, 12, 1);

      await repository.registrarEvento(
        ganadoId: vacaId,
        fecha: fecha,
        tipo: 'Vacuna',
        producto: 'Clostridial',
        proximaDosis: proxima,
      );

      final historial = await repository.getHistorial(vacaId).first;

      expect(historial, hasLength(1));
      expect(historial.first.proximaDosis, proxima);
    });

    test('delete a health event and verify it is removed', () async {
      final vacaId = await data.insertVaca(nombre: 'Sombra');

      await repository.registrarEvento(
        ganadoId: vacaId,
        fecha: DateTime(2026, 4, 1),
        tipo: 'Vacuna',
        producto: 'Brucelosis',
      );
      await repository.registrarEvento(
        ganadoId: vacaId,
        fecha: DateTime(2026, 5, 1),
        tipo: 'Vitamina',
        producto: 'AD3E',
      );

      var historial = await repository.getHistorial(vacaId).first;
      expect(historial, hasLength(2));

      final idToDelete = historial.first.id;
      // Use the DAO directly to avoid NotificationService platform channel calls
      await db.saludDao.deleteEvento(idToDelete);

      historial = await repository.getHistorial(vacaId).first;
      expect(historial, hasLength(1));
      // The remaining event should not be the deleted one
      expect(historial.first.id, isNot(idToDelete));
    });

    test('historial only shows events for the requested ganadoId', () async {
      final vaca1Id = await data.insertVaca(nombre: 'Aurora');
      final vaca2Id = await data.insertVaca(nombre: 'Brisa');

      await repository.registrarEvento(
        ganadoId: vaca1Id,
        fecha: DateTime(2026, 3, 1),
        tipo: 'Vacuna',
        producto: 'Clostridial',
      );
      await repository.registrarEvento(
        ganadoId: vaca1Id,
        fecha: DateTime(2026, 4, 1),
        tipo: 'Vitamina',
        producto: 'AD3E',
      );
      await repository.registrarEvento(
        ganadoId: vaca2Id,
        fecha: DateTime(2026, 3, 15),
        tipo: 'Desparasitacion',
        producto: 'Ivermectina',
      );

      final historial1 = await repository.getHistorial(vaca1Id).first;
      final historial2 = await repository.getHistorial(vaca2Id).first;

      expect(historial1, hasLength(2));
      expect(historial2, hasLength(1));

      // All events for vaca1 belong to vaca1
      for (final evento in historial1) {
        expect(evento.ganadoId, vaca1Id);
      }
      // The single event for vaca2 belongs to vaca2
      expect(historial2.first.ganadoId, vaca2Id);
      expect(historial2.first.producto, 'Ivermectina');
    });

    test(
        'registering a second event for same animal+producto clears old proximaDosis',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Fortuna');
      final fecha1 = DateTime(2026, 3, 1);
      final proxima1 = DateTime(2026, 9, 1);

      // Register the first event with a proximaDosis
      final firstEventId = await repository.registrarEvento(
        ganadoId: vacaId,
        fecha: fecha1,
        tipo: 'Vacuna',
        producto: 'Clostridial',
        proximaDosis: proxima1,
      );

      // Verify proximaDosis was stored
      var historial = await repository.getHistorial(vacaId).first;
      expect(historial, hasLength(1));
      expect(historial.first.proximaDosis, proxima1);

      // Register a second event for the same animal + producto
      final fecha2 = DateTime(2026, 9, 1);
      final proxima2 = DateTime(2027, 3, 1);

      await repository.registrarEvento(
        ganadoId: vacaId,
        fecha: fecha2,
        tipo: 'Vacuna',
        producto: 'Clostridial',
        proximaDosis: proxima2,
      );

      // Read all events for this animal and verify the old proximaDosis was cleared
      historial = await repository.getHistorial(vacaId).first;
      expect(historial, hasLength(2));

      // historial is ordered by fecha DESC, so the newer event is first
      final newerEvent =
          historial.firstWhere((e) => e.id != firstEventId);
      final olderEvent =
          historial.firstWhere((e) => e.id == firstEventId);

      // The newer event should have the new proximaDosis
      expect(newerEvent.proximaDosis, proxima2);
      // The older event's proximaDosis should have been cleared
      expect(olderEvent.proximaDosis, isNull);
    });
  });
}
