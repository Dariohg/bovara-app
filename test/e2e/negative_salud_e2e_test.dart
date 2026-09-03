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

  // ---------------------------------------------------------------------------
  // Group 1: DB constraint violations (should throw)
  // ---------------------------------------------------------------------------
  group('DB constraint violations', () {
    late AppDatabase db;
    late TestData data;

    setUp(() {
      db = createTestDb();
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test('1 - insert evento without ganadoId throws (NOT NULL)', () async {
      expect(
        () => db.saludDao.insertEvento(
          EventosSanitariosCompanion(
            // ganadoId intentionally omitted
            fecha: Value(DateTime(2026, 6, 1)),
            tipo: const Value('Vacuna'),
            producto: const Value('Clostridial'),
          ),
        ),
        throwsA(anything),
      );
    });

    test('2 - insert evento without fecha throws (NOT NULL)', () async {
      final vacaId = await data.insertVaca(nombre: 'SinFecha');
      expect(
        () => db.saludDao.insertEvento(
          EventosSanitariosCompanion(
            ganadoId: Value(vacaId),
            // fecha intentionally omitted
            tipo: const Value('Vacuna'),
            producto: const Value('Clostridial'),
          ),
        ),
        throwsA(anything),
      );
    });

    test('3 - insert evento without tipo throws (NOT NULL)', () async {
      final vacaId = await data.insertVaca(nombre: 'SinTipo');
      expect(
        () => db.saludDao.insertEvento(
          EventosSanitariosCompanion(
            ganadoId: Value(vacaId),
            fecha: Value(DateTime(2026, 6, 1)),
            // tipo intentionally omitted
            producto: const Value('Clostridial'),
          ),
        ),
        throwsA(anything),
      );
    });

    test('4 - insert evento without producto throws (NOT NULL)', () async {
      final vacaId = await data.insertVaca(nombre: 'SinProducto');
      expect(
        () => db.saludDao.insertEvento(
          EventosSanitariosCompanion(
            ganadoId: Value(vacaId),
            fecha: Value(DateTime(2026, 6, 1)),
            tipo: const Value('Vacuna'),
            // producto intentionally omitted
          ),
        ),
        throwsA(anything),
      );
    });

    test('5 - insert evento for non-existent ganadoId throws (FK violation)',
        () async {
      // Enable FK enforcement (not enabled by default in forTesting)
      await db.customStatement('PRAGMA foreign_keys = ON');

      expect(
        () => db.saludDao.insertEvento(
          EventosSanitariosCompanion(
            ganadoId: const Value(99999),
            fecha: Value(DateTime(2026, 6, 1)),
            tipo: const Value('Vacuna'),
            producto: const Value('Clostridial'),
          ),
        ),
        throwsA(anything),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // Group 2: Invalid/edge-case business data
  // ---------------------------------------------------------------------------
  group('Invalid/edge-case business data', () {
    late AppDatabase db;
    late SaludRepository repository;
    late TestData data;

    setUp(() {
      db = createTestDb();
      repository = SaludRepository(db.saludDao);
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test('6 - insert evento with empty string tipo stores it (no DB check)',
        () async {
      final vacaId = await data.insertVaca(nombre: 'EmptyTipo');

      final id = await db.saludDao.insertEvento(
        EventosSanitariosCompanion(
          ganadoId: Value(vacaId),
          fecha: Value(DateTime(2026, 6, 1)),
          tipo: const Value(''),
          producto: const Value('Clostridial'),
        ),
      );

      final historial = await db.saludDao.getHistorialPorAnimal(vacaId);
      expect(historial, hasLength(1));
      expect(historial.first.id, id);
      expect(historial.first.tipo, '');
    });

    test('7 - insert evento with empty string producto stores it', () async {
      final vacaId = await data.insertVaca(nombre: 'EmptyProducto');

      final id = await db.saludDao.insertEvento(
        EventosSanitariosCompanion(
          ganadoId: Value(vacaId),
          fecha: Value(DateTime(2026, 6, 1)),
          tipo: const Value('Vacuna'),
          producto: const Value(''),
        ),
      );

      final historial = await db.saludDao.getHistorialPorAnimal(vacaId);
      expect(historial, hasLength(1));
      expect(historial.first.id, id);
      expect(historial.first.producto, '');
    });

    test(
        '8 - insert evento with proximaDosis BEFORE fecha stores it (no business rule at DB level)',
        () async {
      final vacaId = await data.insertVaca(nombre: 'BackwardsDosis');
      final fecha = DateTime(2026, 12, 1);
      final proximaDosis = DateTime(2026, 1, 1); // Before fecha

      final id = await db.saludDao.insertEvento(
        EventosSanitariosCompanion(
          ganadoId: Value(vacaId),
          fecha: Value(fecha),
          tipo: const Value('Vacuna'),
          producto: const Value('Derriengue'),
          proximaDosis: Value(proximaDosis),
        ),
      );

      final historial = await db.saludDao.getHistorialPorAnimal(vacaId);
      expect(historial, hasLength(1));
      expect(historial.first.id, id);
      expect(historial.first.fecha, fecha);
      expect(historial.first.proximaDosis, proximaDosis);
      // Confirm proximaDosis is indeed before fecha
      expect(
        historial.first.proximaDosis!.isBefore(historial.first.fecha),
        isTrue,
      );
    });

    test('9 - delete a non-existent evento ID returns 0 rows affected',
        () async {
      final rowsDeleted = await db.saludDao.deleteEvento(99999);
      expect(rowsDeleted, 0);
    });

    test(
        '10 - clearProximaDosis on non-existent event ID completes without error',
        () async {
      // Should not throw; it just matches zero rows
      await db.saludDao.clearProximaDosis(99999);
      // If we reach here, no exception was thrown
    });

    test(
        '11 - registrarEventoLote with empty ganadoIds list returns empty list',
        () async {
      final result = await repository.registrarEventoLote(
        ganadoIds: [],
        fecha: DateTime(2026, 6, 1),
        tipo: 'Vacuna',
        producto: 'Clostridial',
      );

      expect(result, isEmpty);

      // Verify nothing was inserted
      final all = await db.saludDao.getAll();
      expect(all, isEmpty);
    });

    test('12 - getHistorialPorAnimal for non-existent animal returns empty list',
        () async {
      final historial = await db.saludDao.getHistorialPorAnimal(99999);
      expect(historial, isEmpty);
    });

    test(
        '13 - watchHistorialPorAnimal for non-existent animal emits empty list',
        () async {
      final stream = db.saludDao.watchHistorialPorAnimal(99999);
      final firstEmission = await stream.first;
      expect(firstEmission, isEmpty);
    });

    test(
        '14 - duplicate events (same animal, date, product) are both stored (no unique constraint)',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Duplicada');
      final fecha = DateTime(2026, 6, 1);

      final id1 = await db.saludDao.insertEvento(
        EventosSanitariosCompanion(
          ganadoId: Value(vacaId),
          fecha: Value(fecha),
          tipo: const Value('Vacuna'),
          producto: const Value('Clostridial'),
          dosis: const Value('5ml'),
        ),
      );

      final id2 = await db.saludDao.insertEvento(
        EventosSanitariosCompanion(
          ganadoId: Value(vacaId),
          fecha: Value(fecha),
          tipo: const Value('Vacuna'),
          producto: const Value('Clostridial'),
          dosis: const Value('5ml'),
        ),
      );

      // Both IDs should be different
      expect(id1, isNot(id2));

      final historial = await db.saludDao.getHistorialPorAnimal(vacaId);
      expect(historial, hasLength(2));

      // Both events have identical data
      for (final evento in historial) {
        expect(evento.ganadoId, vacaId);
        expect(evento.fecha, fecha);
        expect(evento.tipo, 'Vacuna');
        expect(evento.producto, 'Clostridial');
        expect(evento.dosis, '5ml');
      }
    });

    test(
        '15 - getUltimoEventoConProximaDosis for animal with no events returns null',
        () async {
      final vacaId = await data.insertVaca(nombre: 'SinEventos');

      final result = await db.saludDao.getUltimoEventoConProximaDosis(
        ganadoId: vacaId,
        producto: 'Clostridial',
      );

      expect(result, isNull);
    });

    test(
        '16 - actualizarLoteAplicacion with non-matching WHERE returns 0 rows affected',
        () async {
      // Insert a real lote event to prove the update only targets matching rows
      final vacaId = await data.insertVaca(nombre: 'LoteReal');
      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 6, 1),
        tipo: 'Vacuna',
        producto: 'Clostridial',
        esLote: true,
        loteId: 'LOTE-REAL',
      );

      // Try to update with a loteId that does not exist
      final rowsAffected = await db.saludDao.actualizarLoteAplicacion(
        loteId: 'LOTE-INEXISTENTE',
        legacyFecha: DateTime(2026, 6, 1),
        legacyTipo: 'Vacuna',
        legacyProducto: 'Clostridial',
        legacyMedicamentoId: null,
        nuevaFecha: DateTime(2026, 7, 1),
        nuevoTipo: 'Vacuna',
        nuevoProducto: 'Derriengue',
        nuevoMedicamentoId: null,
      );

      expect(rowsAffected, 0);

      // Original event unchanged
      final historial = await db.saludDao.getHistorialPorAnimal(vacaId);
      expect(historial, hasLength(1));
      expect(historial.first.producto, 'Clostridial');
    });

    test(
        '17 - eliminarLoteAplicacion with non-matching WHERE returns 0 rows affected',
        () async {
      // Insert a real lote event
      final vacaId = await data.insertVaca(nombre: 'LoteNoEliminar');
      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 6, 1),
        tipo: 'Vacuna',
        producto: 'Clostridial',
        esLote: true,
        loteId: 'LOTE-KEEP',
      );

      // Try to delete with a loteId that does not exist
      final rowsDeleted = await db.saludDao.eliminarLoteAplicacion(
        loteId: 'LOTE-FANTASMA',
        legacyFecha: DateTime(2026, 6, 1),
        legacyTipo: 'Vacuna',
        legacyProducto: 'Clostridial',
        legacyMedicamentoId: null,
      );

      expect(rowsDeleted, 0);

      // Original event still exists
      final historial = await db.saludDao.getHistorialPorAnimal(vacaId);
      expect(historial, hasLength(1));
    });

    test(
        '18 - buscarProductosLote with SQL injection characters is handled safely',
        () async {
      final vacaId = await data.insertVaca(nombre: 'InjectionTest');

      // Insert a normal product and one with special characters
      await db.saludDao.insertEvento(
        EventosSanitariosCompanion(
          ganadoId: Value(vacaId),
          fecha: Value(DateTime(2026, 6, 1)),
          tipo: const Value('Vacuna'),
          producto: const Value('NormalProduct'),
          esLote: const Value(true),
        ),
      );

      await db.saludDao.insertEvento(
        EventosSanitariosCompanion(
          ganadoId: Value(vacaId),
          fecha: Value(DateTime(2026, 6, 2)),
          tipo: const Value('Vacuna'),
          producto: const Value('SpecialProduct'),
          esLote: const Value(true),
        ),
      );

      // Search with % — the DAO sanitizes it so the query does not crash.
      // The key assertion: no SQL error is thrown.
      final resultPercent =
          await db.saludDao.buscarProductosLote('%', 'Vacuna');
      expect(resultPercent, isA<List<String>>());

      // Search with _ — no SQL error.
      final resultUnderscore =
          await db.saludDao.buscarProductosLote('_', 'Vacuna');
      expect(resultUnderscore, isA<List<String>>());

      // Search with \ — no SQL error.
      final resultBackslash =
          await db.saludDao.buscarProductosLote('\\', 'Vacuna');
      expect(resultBackslash, isA<List<String>>());

      // Search with a string that should not match anything
      final resultNoMatch =
          await db.saludDao.buscarProductosLote('ZZZZZ', 'Vacuna');
      expect(resultNoMatch, isEmpty);

      // Ensure ' OR 1=1 -- does not break the query (no SQL error, no results)
      final resultSqlInjection =
          await db.saludDao.buscarProductosLote("' OR 1=1 --", 'Vacuna');
      expect(resultSqlInjection, isEmpty);

      // Normal substring search still works
      final resultNormal =
          await db.saludDao.buscarProductosLote('Normal', 'Vacuna');
      expect(resultNormal, contains('NormalProduct'));
    });

    test(
        '19 - getEventosSanitariosPorRango with inverted range (desde > hasta) returns empty',
        () async {
      final vacaId = await data.insertVaca(nombre: 'RangoInvertido');
      await db.saludDao.insertEvento(
        EventosSanitariosCompanion(
          ganadoId: Value(vacaId),
          fecha: Value(DateTime(2026, 6, 15)),
          tipo: const Value('Vacuna'),
          producto: const Value('Clostridial'),
        ),
      );

      // desde is after hasta (inverted range)
      final results = await db.saludDao.getEventosSanitariosPorRango(
        DateTime(2026, 12, 1), // desde
        DateTime(2026, 1, 1), // hasta (before desde)
      );

      expect(results, isEmpty);
    });
  });
}
