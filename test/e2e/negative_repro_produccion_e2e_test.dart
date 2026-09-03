import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/produccion/data/produccion_repository.dart';
import 'package:bovara_multiplatform/features/produccion/domain/produccion_input_utils.dart';
import 'package:bovara_multiplatform/features/reproduccion/data/reproduccion_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/test_db.dart';
import 'helpers/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Silence the notification plugin's method channel used by
  // ReproduccionRepository._reprogramarNotificacionesParto.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('dexterous.com/flutter/local_notifications'),
    (MethodCall methodCall) async => null,
  );

  // ─────────────────────────────────────────────────────────────────────────
  //  REPRODUCCION — Negative / Invalid-data scenarios
  // ─────────────────────────────────────────────────────────────────────────
  group('Reproduccion — DB constraint violations', () {
    late AppDatabase db;
    late TestData data;

    setUp(() {
      db = createTestDb();
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test('1. Insert evento without ganadoId (NOT NULL) — throws', () async {
      expect(
        () => db.reproduccionDao.insertEvento(
          EventosReproductivosCompanion(
            // ganadoId omitted → Value.absent() → NOT NULL violation
            tipoEvento: const Value('celo'),
            fechaEvento: Value(DateTime(2026, 5, 1)),
          ),
        ),
        throwsA(anything),
      );
    });

    test('2. Insert evento without tipoEvento (NOT NULL) — throws', () async {
      final vacaId = await data.insertVaca(nombre: 'V-NotNull');
      expect(
        () => db.reproduccionDao.insertEvento(
          EventosReproductivosCompanion(
            ganadoId: Value(vacaId),
            fechaEvento: Value(DateTime(2026, 5, 1)),
            // tipoEvento omitted
          ),
        ),
        throwsA(anything),
      );
    });

    test('3. Insert evento without fechaEvento (NOT NULL) — throws', () async {
      final vacaId = await data.insertVaca(nombre: 'V-NotNull2');
      expect(
        () => db.reproduccionDao.insertEvento(
          EventosReproductivosCompanion(
            ganadoId: Value(vacaId),
            tipoEvento: const Value('celo'),
            // fechaEvento omitted
          ),
        ),
        throwsA(anything),
      );
    });

    test(
      '4. Insert evento for non-existent ganadoId (FK violation) — throws',
      () async {
        // Enable FK enforcement for this specific test.
        db.customStatement('PRAGMA foreign_keys = ON');

        expect(
          () => db.reproduccionDao.insertEvento(
            EventosReproductivosCompanion(
              ganadoId: const Value(99999),
              tipoEvento: const Value('celo'),
              fechaEvento: Value(DateTime(2026, 5, 1)),
            ),
          ),
          throwsA(anything),
        );
      },
    );
  });

  group('Reproduccion — Invalid business data', () {
    late AppDatabase db;
    late ReproduccionRepository repository;
    late TestData data;

    setUp(() {
      db = createTestDb();
      repository = ReproduccionRepository(db.reproduccionDao);
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test('5. Insert evento with empty string tipoEvento — stores it', () async {
      final vacaId = await data.insertVaca(nombre: 'V-Empty');
      final id = await db.reproduccionDao.insertEvento(
        EventosReproductivosCompanion(
          ganadoId: Value(vacaId),
          tipoEvento: const Value(''),
          fechaEvento: Value(DateTime(2026, 5, 1)),
        ),
      );
      expect(id, greaterThan(0));

      final evento = await db.reproduccionDao.getEventoById(id);
      expect(evento, isNotNull);
      expect(evento!.tipoEvento, '');
    });

    test(
      '6. Insert evento with arbitrary/invalid tipoEvento (no enum at DB) — stores it',
      () async {
        final vacaId = await data.insertVaca(nombre: 'V-Invalid');
        final id = await repository.saveEvento(
          ganadoId: vacaId,
          tipoEvento: 'xyz_nonsense',
          fechaEvento: DateTime(2026, 5, 1),
        );
        expect(id, greaterThan(0));

        final historial = await repository.getHistorial(vacaId).first;
        expect(historial, hasLength(1));
        expect(historial.first.tipoEvento, 'xyz_nonsense');
      },
    );

    test(
      '7. Insert evento with invalid resultado value — stores it',
      () async {
        final vacaId = await data.insertVaca(nombre: 'V-BadResult');
        final id = await repository.saveEvento(
          ganadoId: vacaId,
          tipoEvento: 'palpacion',
          fechaEvento: DateTime(2026, 5, 1),
          resultado: 'absolutely_invalid_resultado',
        );
        expect(id, greaterThan(0));

        final evento = await db.reproduccionDao.getEventoById(id);
        expect(evento!.resultado, 'absolutely_invalid_resultado');
      },
    );

    test('8. Delete non-existent evento — DAO returns 0', () async {
      final deleted = await db.reproduccionDao.deleteEvento(999999);
      expect(deleted, 0);
    });

    test(
      '9. getHistorialPorAnimalOnce for non-existent animal — returns empty',
      () async {
        final result =
            await db.reproduccionDao.getHistorialPorAnimalOnce(999999);
        expect(result, isEmpty);
      },
    );

    test(
      '10. watchHistorialPorAnimal for non-existent animal — emits empty list',
      () async {
        final historial =
            await db.reproduccionDao.watchHistorialPorAnimal(999999).first;
        expect(historial, isEmpty);
      },
    );

    test(
      '11. Insert duplicate eventos (same animal, same date, same tipo) — both stored',
      () async {
        final vacaId = await data.insertVaca(nombre: 'V-Dup');
        final fecha = DateTime(2026, 6, 1);

        final id1 = await repository.saveEvento(
          ganadoId: vacaId,
          tipoEvento: 'celo',
          fechaEvento: fecha,
        );
        final id2 = await repository.saveEvento(
          ganadoId: vacaId,
          tipoEvento: 'celo',
          fechaEvento: fecha,
        );

        expect(id1, isNot(id2));

        final historial = await repository.getHistorial(vacaId).first;
        expect(historial, hasLength(2));
        expect(historial.every((e) => e.tipoEvento == 'celo'), isTrue);
      },
    );

    test(
      '12. Register parto without prior monta — stores (no business rule at DB)',
      () async {
        final vacaId = await data.insertVaca(nombre: 'V-PartoSolo');
        // No prior monta/inseminacion event — just a direct parto.
        final id = await repository.saveEvento(
          ganadoId: vacaId,
          tipoEvento: 'parto',
          fechaEvento: DateTime(2026, 7, 1),
          resultado: 'exitoso',
        );
        expect(id, greaterThan(0));

        final historial = await repository.getHistorial(vacaId).first;
        expect(historial, hasLength(1));
        expect(historial.first.tipoEvento, 'parto');
      },
    );

    test(
      '13. fechaProbableParto in the past — stores it',
      () async {
        final vacaId = await data.insertVaca(nombre: 'V-PastParto');
        final pastDate = DateTime(2020, 1, 1);
        final id = await repository.saveEvento(
          ganadoId: vacaId,
          tipoEvento: 'monta',
          fechaEvento: DateTime(2019, 3, 1),
          fechaProbableParto: pastDate,
        );
        expect(id, greaterThan(0));

        final evento = await db.reproduccionDao.getEventoById(id);
        expect(evento!.fechaProbableParto, pastDate);
      },
    );

    test(
      '14. Insert many eventos for same animal and verify ordering (DESC by fechaEvento)',
      () async {
        final vacaId = await data.insertVaca(nombre: 'V-ManyEvents');
        final dates = List.generate(
          10,
          (i) => DateTime(2026, 1, 1 + i * 3),
        );

        for (final d in dates) {
          await repository.saveEvento(
            ganadoId: vacaId,
            tipoEvento: 'celo',
            fechaEvento: d,
          );
        }

        final historial = await repository.getHistorial(vacaId).first;
        expect(historial, hasLength(10));

        // DAO orders DESC — newest first
        for (int i = 0; i < historial.length - 1; i++) {
          expect(
            historial[i].fechaEvento.isAfter(historial[i + 1].fechaEvento) ||
                historial[i].fechaEvento == historial[i + 1].fechaEvento,
            isTrue,
            reason: 'Events should be ordered DESC by fechaEvento',
          );
        }
      },
    );
  });

  // ─────────────────────────────────────────────────────────────────────────
  //  PRODUCCION — Negative / Invalid-data scenarios
  // ─────────────────────────────────────────────────────────────────────────
  group('Produccion — DB constraint violations', () {
    late AppDatabase db;
    late TestData data;

    setUp(() {
      db = createTestDb();
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test('15. Insert produccion without ganadoId (NOT NULL) — throws', () async {
      expect(
        () => db.produccionDao.insertProduccion(
          ProduccionLecheCompanion(
            // ganadoId omitted
            litros: const Value(10.0),
            fecha: Value(DateTime(2026, 6, 1)),
          ),
        ),
        throwsA(anything),
      );
    });

    test('16. Insert produccion without litros (NOT NULL) — throws', () async {
      final vacaId = await data.insertVaca(nombre: 'V-NoLitros');
      expect(
        () => db.produccionDao.insertProduccion(
          ProduccionLecheCompanion(
            ganadoId: Value(vacaId),
            fecha: Value(DateTime(2026, 6, 1)),
            // litros omitted
          ),
        ),
        throwsA(anything),
      );
    });

    test('17. Insert produccion without fecha (NOT NULL) — throws', () async {
      final vacaId = await data.insertVaca(nombre: 'V-NoFecha');
      expect(
        () => db.produccionDao.insertProduccion(
          ProduccionLecheCompanion(
            ganadoId: Value(vacaId),
            litros: const Value(10.0),
            // fecha omitted
          ),
        ),
        throwsA(anything),
      );
    });

    test(
      '18. Insert produccion for non-existent ganadoId (FK violation) — throws',
      () async {
        db.customStatement('PRAGMA foreign_keys = ON');
        expect(
          () => db.produccionDao.insertProduccion(
            ProduccionLecheCompanion(
              ganadoId: const Value(99999),
              litros: const Value(10.0),
              fecha: Value(DateTime(2026, 6, 1)),
            ),
          ),
          throwsA(anything),
        );
      },
    );

    test(
      '19. Insert produccion with non-existent lactanciaId (FK violation) — throws',
      () async {
        db.customStatement('PRAGMA foreign_keys = ON');
        final vacaId = await data.insertVaca(nombre: 'V-BadLac');
        expect(
          () => db.produccionDao.insertProduccion(
            ProduccionLecheCompanion(
              ganadoId: Value(vacaId),
              litros: const Value(10.0),
              fecha: Value(DateTime(2026, 6, 1)),
              lactanciaId: const Value(88888),
            ),
          ),
          throwsA(anything),
        );
      },
    );
  });

  group('Produccion — Invalid / boundary business data', () {
    late AppDatabase db;
    late ProduccionRepository repository;
    late TestData data;

    setUp(() {
      db = createTestDb();
      repository = ProduccionRepository(db.produccionDao);
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test('20. Insert produccion with 0.0 litros — rejected by DB trigger',
        () async {
      final vacaId = await data.insertVaca(nombre: 'V-ZeroLitros');

      expect(
        () => db.produccionDao.insertProduccion(
          ProduccionLecheCompanion(
            ganadoId: Value(vacaId),
            litros: const Value(0.0),
            fecha: Value(DateTime(2026, 6, 1)),
          ),
        ),
        throwsA(anything),
      );

      // Domain helper also rejects it.
      expect(isLitrosValid(0.0), isFalse);
    });

    test(
      '21. Insert produccion with negative litros (-5.0) — rejected by DB trigger',
      () async {
        final vacaId = await data.insertVaca(nombre: 'V-NegLitros');

        expect(
          () => db.produccionDao.insertProduccion(
            ProduccionLecheCompanion(
              ganadoId: Value(vacaId),
              litros: const Value(-5.0),
              fecha: Value(DateTime(2026, 6, 1)),
            ),
          ),
          throwsA(anything),
        );

        // Domain helper also rejects it.
        expect(isLitrosValid(-5.0), isFalse);
      },
    );

    test(
      '22. Insert produccion with extremely large litros (999.0, beyond kLitrosMax=200) — stores at DB level',
      () async {
        final vacaId = await data.insertVaca(nombre: 'V-HugeLitros');
        final id = await db.produccionDao.insertProduccion(
          ProduccionLecheCompanion(
            ganadoId: Value(vacaId),
            litros: const Value(999.0),
            fecha: Value(DateTime(2026, 6, 1)),
          ),
        );
        expect(id, greaterThan(0));

        final records = await db.produccionDao.getProduccionOnce(vacaId);
        expect(records.first.litros, 999.0);

        // Input validation helper rejects it.
        expect(isLitrosValid(999.0), isFalse);
        expect(kLitrosMax, 200.0); // confirming the constant
      },
    );

    test(
      '23. Insert produccion with very small litros (0.001) — verify precision',
      () async {
        final vacaId = await data.insertVaca(nombre: 'V-TinyLitros');
        final id = await db.produccionDao.insertProduccion(
          ProduccionLecheCompanion(
            ganadoId: Value(vacaId),
            litros: const Value(0.001),
            fecha: Value(DateTime(2026, 6, 1)),
          ),
        );
        expect(id, greaterThan(0));

        final records = await db.produccionDao.getProduccionOnce(vacaId);
        expect(records.first.litros, closeTo(0.001, 0.0001));

        // Below kLitrosMin (0.1), so domain validation rejects it.
        expect(isLitrosValid(0.001), isFalse);
      },
    );

    test(
      '24. Delete non-existent produccion record — completes without error',
      () async {
        // deleteProduccion returns Future<void> and won't throw on 0 affected rows.
        await db.produccionDao.deleteProduccion(999999);
        // No exception means the test passes.
      },
    );

    test(
      '25. getProduccion for non-existent animal — returns empty stream',
      () async {
        final records = await db.produccionDao.getProduccion(999999).first;
        expect(records, isEmpty);
      },
    );

    test(
      '26. Close an already-closed lactancia — verify behavior (overwrites)',
      () async {
        final vacaId = await data.insertVaca(nombre: 'V-CloseTwice');
        final fechaInicio = DateTime(2026, 3, 1);
        final fechaFin1 = DateTime(2026, 6, 1);
        final fechaFin2 = DateTime(2026, 8, 1);

        final lactanciaId = await repository.iniciarLactanciaManual(
          ganadoId: vacaId,
          fechaInicio: fechaInicio,
          nombreReferencia: 'Ciclo doble-cierre',
        );

        // Close the first time.
        await repository.cerrarLactancia(
          lactanciaId: lactanciaId,
          fechaFin: fechaFin1,
        );
        var lactancias = await repository.getLactancias(vacaId).first;
        expect(lactancias.first.estado, 'cerrada');
        expect(lactancias.first.fechaFin, fechaFin1);

        // Close it again with a different date — succeeds, overwrites.
        await repository.cerrarLactancia(
          lactanciaId: lactanciaId,
          fechaFin: fechaFin2,
        );
        lactancias = await repository.getLactancias(vacaId).first;
        expect(lactancias.first.estado, 'cerrada');
        expect(lactancias.first.fechaFin, fechaFin2);
      },
    );

    test(
      '27. iniciarLactanciaManual closes existing active lactancias',
      () async {
        final vacaId = await data.insertVaca(nombre: 'V-AutoClose');
        final fecha1 = DateTime(2026, 1, 1);
        final fecha2 = DateTime(2026, 4, 1);

        // Start first lactancia.
        final lac1 = await repository.iniciarLactanciaManual(
          ganadoId: vacaId,
          fechaInicio: fecha1,
          nombreReferencia: 'Primera',
        );

        // Start second — should close the first.
        final lac2 = await repository.iniciarLactanciaManual(
          ganadoId: vacaId,
          fechaInicio: fecha2,
          nombreReferencia: 'Segunda',
        );

        expect(lac1, isNot(lac2));

        final lactancias = await repository.getLactanciasOnce(vacaId);
        expect(lactancias, hasLength(2));

        // Identify each lactancia by ID.
        final first = lactancias.firstWhere((l) => l.id == lac1);
        final second = lactancias.firstWhere((l) => l.id == lac2);

        expect(first.estado, 'cerrada');
        expect(first.fechaFin, isNotNull);
        expect(second.estado, 'activa');
        expect(second.fechaFin, isNull);
      },
    );

    test(
      '28. ensureLactanciaParaRegistro when no partos exist creates manual lactancia',
      () async {
        final vacaId = await data.insertVaca(nombre: 'V-EnsureManual');
        final fechaRegistro = DateTime(2026, 5, 10);

        // No partos exist for this animal at all.
        final lactanciaId = await db.produccionDao.ensureLactanciaParaRegistro(
          ganadoId: vacaId,
          fechaRegistro: fechaRegistro,
        );
        expect(lactanciaId, greaterThan(0));

        final lactancias = await db.produccionDao.getLactanciasByGanado(vacaId);
        expect(lactancias, hasLength(1));
        expect(lactancias.first.id, lactanciaId);
        expect(lactancias.first.estado, 'activa');
        expect(lactancias.first.nombreReferencia, 'Lactancia manual');

        // Calling again should return the same lactancia (not create a duplicate).
        final sameId = await db.produccionDao.ensureLactanciaParaRegistro(
          ganadoId: vacaId,
          fechaRegistro: fechaRegistro.add(const Duration(days: 5)),
        );
        expect(sameId, lactanciaId);
      },
    );

    test(
      '29. totalLitrosInRange with inverted range (desde > hasta) — returns 0.0',
      () async {
        final vacaId = await data.insertVaca(nombre: 'V-InvertedRange');
        await data.insertProduccionLeche(
          ganadoId: vacaId,
          litros: 10.0,
          fecha: DateTime(2026, 6, 15),
        );

        // Inverted: desde is after hasta.
        final total = await db.produccionDao.totalLitrosInRange(
          DateTime(2026, 12, 1),
          DateTime(2026, 1, 1),
        );
        expect(total, 0.0);
      },
    );

    test(
      '30. produccionPorAnimal with range that has no data — returns empty list',
      () async {
        // Insert data outside the query range.
        final vacaId = await data.insertVaca(nombre: 'V-NoDataRange');
        await data.insertProduccionLeche(
          ganadoId: vacaId,
          litros: 15.0,
          fecha: DateTime(2026, 6, 15),
        );

        // Query a range that has no production.
        final result = await db.produccionDao.produccionPorAnimal(
          DateTime(2025, 1, 1),
          DateTime(2025, 12, 31),
        );
        expect(result, isEmpty);
      },
    );
  });

  // ─────────────────────────────────────────────────────────────────────────
  //  PRODUCCION — Domain validation (produccion_input_utils)
  // ─────────────────────────────────────────────────────────────────────────
  group('Produccion — Domain validation helpers', () {
    test('isLitrosValid rejects null', () {
      expect(isLitrosValid(null), isFalse);
    });

    test('isLitrosValid rejects values below kLitrosMin', () {
      expect(isLitrosValid(0.0), isFalse);
      expect(isLitrosValid(0.09), isFalse);
      expect(isLitrosValid(-1.0), isFalse);
    });

    test('isLitrosValid accepts kLitrosMin boundary', () {
      expect(isLitrosValid(kLitrosMin), isTrue); // 0.1
    });

    test('isLitrosValid accepts kLitrosMax boundary', () {
      expect(isLitrosValid(kLitrosMax), isTrue); // 200.0
    });

    test('isLitrosValid rejects values above kLitrosMax', () {
      expect(isLitrosValid(200.1), isFalse);
      expect(isLitrosValid(999.0), isFalse);
    });

    test('parseLitrosInput handles comma decimal separator', () {
      expect(parseLitrosInput('12,5'), 12.5);
    });

    test('parseLitrosInput returns null for garbage input', () {
      expect(parseLitrosInput('abc'), isNull);
      expect(parseLitrosInput(''), isNull);
    });

    test('parseLitrosInput trims whitespace', () {
      expect(parseLitrosInput('  10.5  '), 10.5);
    });
  });
}
