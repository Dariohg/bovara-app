import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/bitacora/data/bitacora_repository.dart';
import 'package:bovara_multiplatform/features/ganado/data/ganado_repository_impl.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_image_service.dart';
import 'helpers/test_db.dart';
import 'helpers/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Stub the flutter_local_notifications method channel so that
  // NotificationService.cancelarPorAnimal does not throw in tests.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('dexterous.com/flutter/local_notifications'),
    (MethodCall methodCall) async => null,
  );

  // ---------------------------------------------------------------------------
  // GANADO NEGATIVE SCENARIOS
  // ---------------------------------------------------------------------------
  group('Ganado — DB constraint violations', () {
    late AppDatabase db;
    late GanadoRepository repository;
    late TestData data;

    setUp(() {
      db = createTestDb();
      db.customStatement('PRAGMA foreign_keys = ON');
      repository = GanadoRepository(db.ganadoDao, FakeImageService());
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test('1. insert ganado without sexo (NOT NULL) throws', () async {
      expect(
        () => db.ganadoDao.insertGanado(
          const GanadoCompanion(
            nombre: Value('SinSexo'),
            tipo: Value('vaca'),
            estado: Value(GanadoEstado.activo),
            // sexo is Value.absent() — NOT NULL column
          ),
        ),
        throwsA(anything),
      );
    });

    test('2. insert ganado without tipo (NOT NULL) throws', () async {
      expect(
        () => db.ganadoDao.insertGanado(
          const GanadoCompanion(
            nombre: Value('SinTipo'),
            sexo: Value('hembra'),
            estado: Value(GanadoEstado.activo),
            // tipo is Value.absent() — NOT NULL column
          ),
        ),
        throwsA(anything),
      );
    });

    test('3. insert pesaje for non-existent ganadoId (FK violation) throws',
        () async {
      expect(
        () => db.ganadoDao.insertPesaje(
          PesajesCompanion(
            ganadoId: const Value(99999),
            peso: const Value(350.0),
            fecha: Value(DateTime(2026, 1, 1)),
          ),
        ),
        throwsA(anything),
      );
    });

    test('4. insert ganado_foto for non-existent ganadoId (FK violation) throws',
        () async {
      expect(
        () => db.ganadoDao.insertFoto(
          GanadoFotosCompanion(
            ganadoId: const Value(99999),
            fotoPath: const Value('/fake/photo.jpg'),
            fechaCaptura: Value(DateTime.now()),
          ),
        ),
        throwsA(anything),
      );
    });

    test('5. insert evento_salida for non-existent ganadoId (FK violation) throws',
        () async {
      expect(
        () => db.ganadoDao.insertEventoSalida(
          EventosSalidaCompanion(
            ganadoId: const Value(99999),
            tipoEvento: const Value('venta'),
            fechaEvento: Value(DateTime(2026, 6, 1)),
          ),
        ),
        throwsA(anything),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // GANADO INVALID BUSINESS DATA
  // ---------------------------------------------------------------------------
  group('Ganado — invalid business data', () {
    late AppDatabase db;
    late GanadoRepository repository;
    late TestData data;

    setUp(() {
      db = createTestDb();
      db.customStatement('PRAGMA foreign_keys = ON');
      repository = GanadoRepository(db.ganadoDao, FakeImageService());
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test('6. registrarSalida with invalid tipoEvento throws ArgumentError',
        () async {
      final id = await data.insertVaca(nombre: 'TestSalida');

      expect(
        () => repository.registrarSalida(
          ganadoId: id,
          tipoEvento: 'robo', // not 'venta' or 'muerte'
          fechaEvento: DateTime(2026, 6, 1),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('7. self-referencing parent: set madreId = own ID — rejected by DB',
        () async {
      final id = await data.insertVaca(nombre: 'AutoMadre');

      expect(
        () => repository.actualizarPadres(
          childId: id,
          madreId: id,
          padreId: null,
        ),
        throwsA(anything),
      );
    });

    test('8. circular parents: A is parent of B, B is parent of A', () async {
      final idA = await data.insertVaca(nombre: 'CircularA');
      final idB = await data.insertVaca(nombre: 'CircularB');

      // A is the madre of B
      await repository.actualizarPadres(
        childId: idB,
        madreId: idA,
        padreId: null,
      );
      // B is the madre of A
      await repository.actualizarPadres(
        childId: idA,
        madreId: idB,
        padreId: null,
      );

      final animalA = await repository.getGanadoById(idA).first;
      final animalB = await repository.getGanadoById(idB).first;
      expect(animalA!.madreId, idB,
          reason: 'DB allows circular FK — validation is at app level');
      expect(animalB!.madreId, idA);
    });

    test('9. wrong-sex parent: assign a macho animal as madreId — rejected by DB',
        () async {
      final toroId = await data.insertToro(nombre: 'ToroMadre');
      final criaId =
          await data.insertCria(sexo: 'hembra', nombre: 'CriaConfusa');

      expect(
        () => repository.actualizarPadres(
          childId: criaId,
          madreId: toroId,
          padreId: null,
        ),
        throwsA(anything),
      );
    });

    test('10. update a non-existent animal ID — no rows affected', () async {
      // updateGanado calls update...where(id.equals(value)).write(entry),
      // which silently affects 0 rows.
      await db.ganadoDao.updateGanado(
        const GanadoCompanion(
          id: Value(99999),
          nombre: Value('Fantasma'),
        ),
      );

      // Verify no animal was created
      final all = await repository.getAllGanado().first;
      expect(all, isEmpty);
    });

    test('11. delete a non-existent animal ID — returns 0', () async {
      final deletedCount = await db.ganadoDao.deleteGanado(99999);
      expect(deletedCount, 0);
    });

    test('12. insert pesaje with extremely large peso (999999.99)', () async {
      final vacaId = await data.insertVaca(nombre: 'Gigante');

      await data.insertPesaje(
        ganadoId: vacaId,
        peso: 999999.99,
        fecha: DateTime(2026, 6, 1),
      );

      final pesajes = await repository.getPesajes(vacaId).first;
      expect(pesajes, hasLength(1));
      expect(pesajes.first.peso, 999999.99);
    });

    test('13. insert ganado with arete exceeding max length (10 chars) throws',
        () async {
      // The Ganado table defines: text().nullable().withLength(min: 0, max: 10)
      // Drift enforces this at insert time.
      expect(
        () => db.ganadoDao.insertGanado(
          GanadoCompanion.insert(
            nombre: const Value('AreteLargo'),
            sexo: 'hembra',
            tipo: 'vaca',
            estado: const Value(GanadoEstado.activo),
            numeroArete: const Value('ABCDEFGHIJK'), // 11 chars
          ),
        ),
        throwsA(anything),
      );
    });

    test('14. getGanadoById for non-existent ID returns null', () async {
      final animal = await repository.getGanadoById(999999).first;
      expect(animal, isNull);
    });

    test(
        '15. operations after animal is marked vendido — insert pesaje for a sold animal',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Vendida');

      // Mark as sold via registrarSalida
      await repository.registrarSalida(
        ganadoId: vacaId,
        tipoEvento: SalidaTipoEvento.venta,
        fechaEvento: DateTime(2026, 6, 1),
        tipoVenta: 'bulto',
        precioTotal: 12000,
      );

      // Verify animal is vendido
      final animal = await repository.getGanadoById(vacaId).first;
      expect(animal!.estado, GanadoEstado.vendido);

      // DB does NOT prevent adding a pesaje to a sold animal
      await repository.agregarPesaje(
        ganadoId: vacaId,
        peso: 400.0,
        fecha: DateTime(2026, 7, 1),
      );

      final pesajes = await repository.getPesajes(vacaId).first;
      expect(pesajes, hasLength(1));
      expect(pesajes.first.peso, 400.0,
          reason:
              'DB allows pesaje on a sold animal — business rule is at app level');
    });
  });

  // ---------------------------------------------------------------------------
  // BITACORA NEGATIVE SCENARIOS
  // ---------------------------------------------------------------------------
  group('Bitacora — negative scenarios', () {
    late AppDatabase db;
    late BitacoraRepository bitacoraRepo;

    setUp(() {
      db = createTestDb();
      bitacoraRepo = BitacoraRepository(db.bitacoraDao);
    });

    tearDown(() async => await db.close());

    test('16. insert nota with empty titulo (min length 1) throws', () async {
      // Bitacora table defines: text().withLength(min: 1, max: 100)
      // An empty string violates min: 1.
      expect(
        () => db.bitacoraDao.insertNota(
          BitacoraCompanion(
            titulo: const Value(''), // 0 chars, min is 1
            contenido: const Value('Some content'),
            fechaCreacion: Value(DateTime.now()),
          ),
        ),
        throwsA(anything),
      );
    });

    test('17. insert nota with titulo exceeding 100 chars throws', () async {
      final longTitle = 'A' * 101; // 101 chars, max is 100

      expect(
        () => db.bitacoraDao.insertNota(
          BitacoraCompanion(
            titulo: Value(longTitle),
            contenido: const Value('Some content'),
            fechaCreacion: Value(DateTime.now()),
          ),
        ),
        throwsA(anything),
      );
    });

    test('18. update non-existent nota — no error but no effect', () async {
      // updateNota uses update..where(id.equals(value)).write(entry)
      // which silently affects 0 rows for a non-existent ID.
      await db.bitacoraDao.updateNota(
        BitacoraCompanion(
          id: const Value(99999),
          titulo: const Value('Fantasma'),
          contenido: const Value('No existe'),
          ultimaEdicion: Value(DateTime.now()),
        ),
      );

      // Verify nothing was created
      final notas = await bitacoraRepo.watchAllNotas().first;
      expect(notas, isEmpty);
    });

    test('19. delete non-existent nota — returns 0', () async {
      final deletedCount = await db.bitacoraDao.deleteNota(99999);
      expect(deletedCount, 0);
    });

    test('20. insert nota with empty contenido — verify behavior', () async {
      // contenido is text() with no min length, so empty string is valid
      final id = await db.bitacoraDao.insertNota(
        BitacoraCompanion(
          titulo: const Value('Titulo valido'),
          contenido: const Value(''),
          fechaCreacion: Value(DateTime.now()),
        ),
      );

      expect(id, isPositive);

      final notas = await bitacoraRepo.watchAllNotas().first;
      expect(notas, hasLength(1));
      expect(notas.first.titulo, 'Titulo valido');
      expect(notas.first.contenido, '',
          reason: 'Empty string is valid for contenido (no min length)');
    });
  });
}
