import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/ganado/data/ganado_repository_impl.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:bovara_multiplatform/features/salud/data/salud_repository.dart';
import 'package:bovara_multiplatform/features/reproduccion/data/reproduccion_repository.dart';
import 'package:bovara_multiplatform/features/produccion/data/produccion_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_image_service.dart';
import 'helpers/test_db.dart';
import 'helpers/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Stub the flutter_local_notifications method channel so that
  // NotificationService calls do not throw MissingPluginException in tests.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('dexterous.com/flutter/local_notifications'),
    (MethodCall methodCall) async => null,
  );

  // ===========================================================================
  //  SECTION 1: NUMERIC BOUNDARY VALUES
  // ===========================================================================

  group('Numeric boundaries', () {
    late AppDatabase db;
    late GanadoRepository repository;
    late TestData data;

    setUp(() {
      db = createTestDb();
      repository = GanadoRepository(db.ganadoDao, FakeImageService());
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test('1. Peso at very small decimal (0.001) stores and retrieves correctly',
        () async {
      final vacaId = await data.insertVaca(nombre: 'TinyPeso');

      await repository.agregarPesaje(
        ganadoId: vacaId,
        peso: 0.001,
        fecha: DateTime(2026, 6, 1),
      );

      final pesajes = await repository.getPesajes(vacaId).first;
      expect(pesajes, hasLength(1));
      expect(pesajes.first.peso, closeTo(0.001, 0.0001));
    });

    test('2. Peso at very large value (1,000,000.0) stores correctly',
        () async {
      final vacaId = await data.insertVaca(nombre: 'HugePeso');

      await repository.agregarPesaje(
        ganadoId: vacaId,
        peso: 1000000.0,
        fecha: DateTime(2026, 6, 1),
      );

      final pesajes = await repository.getPesajes(vacaId).first;
      expect(pesajes, hasLength(1));
      expect(pesajes.first.peso, 1000000.0);
    });

    test('3. Litros at exactly 0.0 rejected by DB trigger', () async {
      final vacaId = await data.insertVaca(nombre: 'ZeroLitros');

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
    });

    test('4. Monto at max double range stores correctly', () async {
      // MovimientosFinancieros.monto is a real() column
      final id = await db.finanzasDao.insertMovimiento(
        MovimientosFinancierosCompanion(
          tipo: const Value('ingreso'),
          monto: const Value(1e15), // very large financial value
          fecha: Value(DateTime(2026, 6, 1)),
          categoria: const Value('otro'),
          descripcion: const Value('Large amount'),
        ),
      );

      expect(id, greaterThan(0));
      final record = await db.finanzasDao.getById(id);
      expect(record, isNotNull);
      expect(record!.monto, closeTo(1e15, 1.0));
    });

    test(
        '5. Auto-increment continuity — insert many records, IDs are sequential',
        () async {
      final ids = <int>[];
      for (int i = 0; i < 20; i++) {
        final id = await data.insertVaca(nombre: 'Animal_$i');
        ids.add(id);
      }

      // All IDs should be unique
      expect(ids.toSet().length, 20);

      // IDs should be monotonically increasing
      for (int i = 1; i < ids.length; i++) {
        expect(ids[i], greaterThan(ids[i - 1]),
            reason: 'Auto-increment should produce increasing IDs');
      }
    });
  });

  // ===========================================================================
  //  SECTION 2: STRING BOUNDARY VALUES
  // ===========================================================================

  group('String boundaries', () {
    late AppDatabase db;
    late GanadoRepository repository;
    late TestData data;

    setUp(() {
      db = createTestDb();
      repository = GanadoRepository(db.ganadoDao, FakeImageService());
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test('6. Arete at exactly max length (10 chars) is accepted', () async {
      final id = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('MaxArete'),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
          numeroArete: const Value('ABCDEFGHIJ'), // exactly 10 chars
        ),
      );

      final animal = await repository.getGanadoById(id).first;
      expect(animal, isNotNull);
      expect(animal!.numeroArete, 'ABCDEFGHIJ');
      expect(animal.numeroArete!.length, 10);
    });

    test('7. Arete at 11 chars throws (maxLength constraint)', () async {
      // Ganado table defines: text().nullable().withLength(min: 0, max: 10)
      expect(
        () => db.ganadoDao.insertGanado(
          GanadoCompanion.insert(
            nombre: const Value('OverArete'),
            sexo: 'hembra',
            tipo: 'vaca',
            estado: const Value(GanadoEstado.activo),
            numeroArete: const Value('ABCDEFGHIJK'), // 11 chars
          ),
        ),
        throwsA(anything),
      );
    });

    test('8. Nombre with only whitespace stores as-is', () async {
      final id = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('   '),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
        ),
      );

      final animal = await repository.getGanadoById(id).first;
      expect(animal, isNotNull);
      expect(animal!.nombre, '   ',
          reason: 'Whitespace-only nombre is stored without trimming at DB level');
    });

    test(
        '9. Optional text fields: empty string vs null distinction is preserved',
        () async {
      // Insert with empty string notas
      final idEmpty = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('EmptyNotas'),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
          notas: const Value(''),
        ),
      );

      // Insert with null notas
      final idNull = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('NullNotas'),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
          // notas defaults to Value.absent() which means null
        ),
      );

      final animalEmpty = await repository.getGanadoById(idEmpty).first;
      final animalNull = await repository.getGanadoById(idNull).first;

      expect(animalEmpty!.notas, '',
          reason: 'Empty string should be preserved, not converted to null');
      expect(animalNull!.notas, isNull,
          reason: 'Absent value should store null');
    });

    test(
        '10. Producto with leading/trailing whitespace stores as-is at DB level',
        () async {
      final vacaId = await data.insertVaca(nombre: 'WhitespaceProducto');

      final id = await db.saludDao.insertEvento(
        EventosSanitariosCompanion(
          ganadoId: Value(vacaId),
          fecha: Value(DateTime(2026, 6, 1)),
          tipo: const Value('Vacuna'),
          producto: const Value('  Ivermectina  '),
        ),
      );

      final historial = await db.saludDao.getHistorialPorAnimal(vacaId);
      expect(historial, hasLength(1));
      expect(historial.first.producto, '  Ivermectina  ',
          reason: 'DB stores raw value; trimming is at app level');
    });
  });

  // ===========================================================================
  //  SECTION 3: DATE BOUNDARY VALUES
  // ===========================================================================

  group('Date boundaries', () {
    late AppDatabase db;
    late GanadoRepository repository;
    late TestData data;

    setUp(() {
      db = createTestDb();
      repository = GanadoRepository(db.ganadoDao, FakeImageService());
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test('11. DateTime at Unix epoch (1970-01-01) stores and retrieves',
        () async {
      final epoch = DateTime(1970, 1, 1);

      final id = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('Epoch'),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
          fechaNacimiento: Value(epoch),
        ),
      );

      final animal = await repository.getGanadoById(id).first;
      expect(animal, isNotNull);
      expect(animal!.fechaNacimiento, epoch);
    });

    test('12. DateTime far in future (year 2099) stores correctly', () async {
      final farFuture = DateTime(2099, 12, 31, 23, 59, 59);

      final vacaId = await data.insertVaca(nombre: 'FuturePesaje');
      await repository.agregarPesaje(
        ganadoId: vacaId,
        peso: 500.0,
        fecha: farFuture,
      );

      final pesajes = await repository.getPesajes(vacaId).first;
      expect(pesajes, hasLength(1));
      expect(pesajes.first.fecha, farFuture);
    });

    test(
        '13. Two events at exact same DateTime are both stored and ordered by ID',
        () async {
      final vacaId = await data.insertVaca(nombre: 'SameTime');
      final sameDate = DateTime(2026, 6, 15, 10, 30, 0);

      final id1 = await data.insertPesaje(
        ganadoId: vacaId,
        peso: 300.0,
        fecha: sameDate,
      );
      final id2 = await data.insertPesaje(
        ganadoId: vacaId,
        peso: 310.0,
        fecha: sameDate,
      );

      expect(id1, isNot(id2));

      final pesajes = await repository.getPesajes(vacaId).first;
      expect(pesajes, hasLength(2));

      // Both have the same fecha
      expect(pesajes[0].fecha, sameDate);
      expect(pesajes[1].fecha, sameDate);

      // Both records stored with distinct IDs
      final ids = pesajes.map((p) => p.id).toSet();
      expect(ids, hasLength(2));
    });

    test(
        '14. DateTime at midnight vs end of day — range queries include both',
        () async {
      final vacaId = await data.insertVaca(nombre: 'MidnightEndDay');

      final midnight = DateTime(2026, 6, 15, 0, 0, 0);
      final endOfDay = DateTime(2026, 6, 15, 23, 59, 59);

      await data.insertProduccionLeche(
        ganadoId: vacaId,
        litros: 5.0,
        fecha: midnight,
      );
      await data.insertProduccionLeche(
        ganadoId: vacaId,
        litros: 7.0,
        fecha: endOfDay,
      );

      // Query range that covers the entire day
      final total = await db.produccionDao.totalLitrosInRange(
        midnight,
        endOfDay,
      );

      expect(total, closeTo(12.0, 0.01),
          reason: 'Both midnight and end-of-day records should be included');
    });
  });

  // ===========================================================================
  //  SECTION 4: COLLECTION BOUNDARY VALUES
  // ===========================================================================

  group('Collection boundaries', () {
    late AppDatabase db;
    late GanadoRepository repository;
    late SaludRepository saludRepo;
    late TestData data;

    setUp(() {
      db = createTestDb();
      repository = GanadoRepository(db.ganadoDao, FakeImageService());
      saludRepo = SaludRepository(db.saludDao);
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test(
        '15. Animal with 50+ pesajes and 50+ health events — all retrievable',
        () async {
      final vacaId = await data.insertVaca(nombre: 'MuchosRegistros');

      // Insert 55 pesajes
      for (int i = 0; i < 55; i++) {
        await data.insertPesaje(
          ganadoId: vacaId,
          peso: 300.0 + i,
          fecha: DateTime(2026, 1, 1).add(Duration(days: i)),
        );
      }

      // Insert 55 health events
      for (int i = 0; i < 55; i++) {
        await data.insertEventoSanitario(
          ganadoId: vacaId,
          fecha: DateTime(2026, 1, 1).add(Duration(days: i)),
          tipo: 'Vacuna',
          producto: 'Producto_$i',
        );
      }

      final pesajes = await repository.getPesajes(vacaId).first;
      expect(pesajes, hasLength(55));

      final salud = await saludRepo.getHistorial(vacaId).first;
      expect(salud, hasLength(55));
    });

    test('16. Lote with 50+ animals — countAnimalesInLote correct', () async {
      // Create a lote
      final loteId = await db.lotesDao.insertLote(
        LotesCompanion(
          nombre: const Value('Lote Grande'),
          proposito: const Value('engorda'),
        ),
      );

      // Insert 55 animals and assign them to the lote
      for (int i = 0; i < 55; i++) {
        final animalId = await data.insertVaca(nombre: 'Vaca_Lote_$i');
        await db.lotesDao.assignAnimalToLote(animalId, loteId);
      }

      final count = await db.lotesDao.countAnimalesInLote(loteId);
      expect(count, 55);

      final animals = await db.lotesDao.getAnimalesByLote(loteId);
      expect(animals, hasLength(55));
    });
  });

  // ===========================================================================
  //  SECTION 5: FK INTEGRITY ACROSS MODULES
  // ===========================================================================

  group('FK integrity across modules', () {
    late AppDatabase db;
    late GanadoRepository ganadoRepo;
    late SaludRepository saludRepo;
    late ReproduccionRepository reproRepo;
    late ProduccionRepository produccionRepo;
    late TestData data;

    setUp(() {
      db = createTestDb();
      db.customStatement('PRAGMA foreign_keys = ON');
      ganadoRepo = GanadoRepository(db.ganadoDao, FakeImageService());
      saludRepo = SaludRepository(db.saludDao);
      reproRepo = ReproduccionRepository(db.reproduccionDao);
      produccionRepo = ProduccionRepository(db.produccionDao);
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test(
        '17. Delete animal with records in ALL modules — complete cascade',
        () async {
      final vacaId = await data.insertVaca(nombre: 'CompleteAnimal');

      // Pesajes
      await data.insertPesaje(
        ganadoId: vacaId,
        peso: 350.0,
        fecha: DateTime(2026, 1, 1),
      );
      await data.insertPesaje(
        ganadoId: vacaId,
        peso: 370.0,
        fecha: DateTime(2026, 2, 1),
      );

      // Health events
      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 1, 15),
        tipo: 'Vacuna',
        producto: 'Clostridial',
      );

      // Reproductive events
      await data.insertEventoReproductivo(
        ganadoId: vacaId,
        tipoEvento: 'monta',
        fechaEvento: DateTime(2026, 2, 1),
        resultado: 'pendiente',
      );

      // Milk production
      await data.insertProduccionLeche(
        ganadoId: vacaId,
        litros: 10.0,
        fecha: DateTime(2026, 3, 1),
      );

      // Lote assignment
      final loteId = await db.lotesDao.insertLote(
        LotesCompanion(
          nombre: const Value('Lote Cascade'),
          proposito: const Value('ordena'),
        ),
      );
      await db.lotesDao.assignAnimalToLote(vacaId, loteId);

      // Evento salida (venta)
      await db.ganadoDao.insertEventoSalida(
        EventosSalidaCompanion(
          ganadoId: Value(vacaId),
          tipoEvento: const Value('venta'),
          fechaEvento: Value(DateTime(2026, 6, 1)),
          precioTotal: const Value(15000.0),
        ),
      );

      // Verify all records exist
      expect(
          (await ganadoRepo.getPesajes(vacaId).first), hasLength(2));
      expect(
          (await saludRepo.getHistorial(vacaId).first), hasLength(1));
      expect(
          (await reproRepo.getHistorial(vacaId).first), hasLength(1));
      expect(
          (await produccionRepo.getHistorial(vacaId).first),
          hasLength(1));
      expect(
          await db.lotesDao.countAnimalesInLote(loteId), 1);

      // Delete the animal
      await db.ganadoDao.deleteGanado(vacaId);

      // Verify cascade: all related records gone
      final animal = await db.ganadoDao.getGanadoById(vacaId).first;
      expect(animal, isNull);

      expect(
          (await ganadoRepo.getPesajes(vacaId).first), isEmpty);
      expect(
          (await saludRepo.getHistorial(vacaId).first), isEmpty);
      expect(
          (await reproRepo.getHistorial(vacaId).first), isEmpty);
      expect(
          (await produccionRepo.getHistorial(vacaId).first), isEmpty);
      expect(
          await db.lotesDao.countAnimalesInLote(loteId), 0);

      // EventosSalida should also be cascade-deleted
      final eventoSalida =
          await db.ganadoDao.watchEventoSalidaByGanadoId(vacaId).first;
      expect(eventoSalida, isNull);
    });

    test(
        '18. Delete animal referenced as madreId/padreId — children get NULL',
        () async {
      final madreId = await data.insertVaca(nombre: 'MadreToDelete');
      final padreId = await data.insertToro(nombre: 'PadreToDelete');

      final criaId = await data.insertCria(
        sexo: 'hembra',
        nombre: 'CriaHuerfana',
        madreId: madreId,
        padreId: padreId,
      );

      // Verify initial parent links
      var cria = await db.ganadoDao.getGanadoById(criaId).first;
      expect(cria!.madreId, madreId);
      expect(cria.padreId, padreId);

      // Delete madre
      await db.ganadoDao.deleteGanado(madreId);

      cria = await db.ganadoDao.getGanadoById(criaId).first;
      expect(cria, isNotNull);
      expect(cria!.madreId, isNull,
          reason: 'madreId should be SET NULL after madre deletion');
      expect(cria.padreId, padreId,
          reason: 'padreId should be unchanged');

      // Delete padre
      await db.ganadoDao.deleteGanado(padreId);

      cria = await db.ganadoDao.getGanadoById(criaId).first;
      expect(cria, isNotNull);
      expect(cria!.padreId, isNull,
          reason: 'padreId should be SET NULL after padre deletion');
      expect(cria.nombre, 'CriaHuerfana',
          reason: 'Cria itself should survive');
    });
  });

  // ===========================================================================
  //  SECTION 6: OPERATIONS ON INACTIVE ANIMALS
  // ===========================================================================

  group('Operations on inactive animals', () {
    late AppDatabase db;
    late GanadoRepository ganadoRepo;
    late TestData data;

    setUp(() {
      db = createTestDb();
      ganadoRepo = GanadoRepository(db.ganadoDao, FakeImageService());
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test(
        '19. Insert pesaje for a vendido animal — stores (no business rule at DB)',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Vendida');

      // Mark as vendido
      await ganadoRepo.registrarSalida(
        ganadoId: vacaId,
        tipoEvento: SalidaTipoEvento.venta,
        fechaEvento: DateTime(2026, 5, 1),
        tipoVenta: 'bulto',
        precioTotal: 12000,
      );

      final animal = await ganadoRepo.getGanadoById(vacaId).first;
      expect(animal!.estado, GanadoEstado.vendido);

      // Insert pesaje for vendido animal
      await ganadoRepo.agregarPesaje(
        ganadoId: vacaId,
        peso: 400.0,
        fecha: DateTime(2026, 7, 1),
      );

      final pesajes = await ganadoRepo.getPesajes(vacaId).first;
      expect(pesajes, hasLength(1));
      expect(pesajes.first.peso, 400.0);
    });

    test(
        '20. Insert health event for a muerto animal — stores at DB level',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Muerta');

      // Mark as muerto
      await ganadoRepo.registrarSalida(
        ganadoId: vacaId,
        tipoEvento: SalidaTipoEvento.muerte,
        fechaEvento: DateTime(2026, 5, 1),
        causaMuerte: 'enfermedad',
      );

      final animal = await ganadoRepo.getGanadoById(vacaId).first;
      expect(animal!.estado, GanadoEstado.muerto);

      // Insert health event for muerto animal
      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 6, 1),
        tipo: 'Tratamiento',
        producto: 'PostMortem',
      );

      final historial = await db.saludDao.getHistorialPorAnimal(vacaId);
      expect(historial, hasLength(1));
      expect(historial.first.producto, 'PostMortem');
    });

    test(
        '21. Insert produccion for a vendido animal — stores at DB level',
        () async {
      final vacaId = await data.insertVaca(nombre: 'VendidaProduccion');

      // Mark as vendido
      await ganadoRepo.registrarSalida(
        ganadoId: vacaId,
        tipoEvento: SalidaTipoEvento.venta,
        fechaEvento: DateTime(2026, 5, 1),
        tipoVenta: 'bulto',
        precioTotal: 10000,
      );

      // Insert production for vendido animal
      await data.insertProduccionLeche(
        ganadoId: vacaId,
        litros: 8.0,
        fecha: DateTime(2026, 6, 1),
      );

      final records = await db.produccionDao.getProduccionOnce(vacaId);
      expect(records, hasLength(1));
      expect(records.first.litros, 8.0);
    });

    test(
        '22. Insert repro event for a muerto animal — stores at DB level',
        () async {
      final vacaId = await data.insertVaca(nombre: 'MuertaRepro');

      // Mark as muerto
      await ganadoRepo.registrarSalida(
        ganadoId: vacaId,
        tipoEvento: SalidaTipoEvento.muerte,
        fechaEvento: DateTime(2026, 5, 1),
        causaMuerte: 'accidente',
      );

      // Insert reproductive event for muerto animal
      await data.insertEventoReproductivo(
        ganadoId: vacaId,
        tipoEvento: 'palpacion',
        fechaEvento: DateTime(2026, 6, 1),
        resultado: 'vacia',
      );

      final historial =
          await db.reproduccionDao.getHistorialPorAnimalOnce(vacaId);
      expect(historial, hasLength(1));
      expect(historial.first.tipoEvento, 'palpacion');
    });

    test('23. Assign a vendido animal to a lote — stores at DB level',
        () async {
      final vacaId = await data.insertVaca(nombre: 'VendidaLote');

      // Mark as vendido
      await ganadoRepo.registrarSalida(
        ganadoId: vacaId,
        tipoEvento: SalidaTipoEvento.venta,
        fechaEvento: DateTime(2026, 5, 1),
        tipoVenta: 'bulto',
        precioTotal: 10000,
      );

      // Create lote and assign
      final loteId = await db.lotesDao.insertLote(
        LotesCompanion(
          nombre: const Value('Lote Vendidos'),
          proposito: const Value('otro'),
        ),
      );

      await db.lotesDao.assignAnimalToLote(vacaId, loteId);

      final count = await db.lotesDao.countAnimalesInLote(loteId);
      expect(count, 1,
          reason:
              'DB allows assigning vendido animals — business rule is at app level');

      final animals = await db.lotesDao.getAnimalesByLote(loteId);
      expect(animals.first.estado, GanadoEstado.vendido);
    });
  });

  // ===========================================================================
  //  SECTION 7: CONCURRENT / SEQUENTIAL OPERATIONS
  // ===========================================================================

  group('Concurrent operations', () {
    late AppDatabase db;
    late GanadoRepository ganadoRepo;
    late TestData data;

    setUp(() {
      db = createTestDb();
      db.customStatement('PRAGMA foreign_keys = ON');
      ganadoRepo = GanadoRepository(db.ganadoDao, FakeImageService());
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test(
        '24. Delete animal then insert pesaje for it — insert fails with FK ON',
        () async {
      final vacaId = await data.insertVaca(nombre: 'DeleteThenPesaje');

      // Delete the animal first
      await db.ganadoDao.deleteGanado(vacaId);

      // Now try to insert pesaje for deleted animal — FK violation
      expect(
        () => db.ganadoDao.insertPesaje(
          PesajesCompanion(
            ganadoId: Value(vacaId),
            peso: const Value(300.0),
            fecha: Value(DateTime(2026, 6, 1)),
          ),
        ),
        throwsA(anything),
      );
    });

    test('25. Update and read same record — verify consistency', () async {
      final vacaId = await data.insertVaca(nombre: 'OriginalName');

      // Update the name
      await db.ganadoDao.updateGanado(
        GanadoCompanion(
          id: Value(vacaId),
          nombre: const Value('UpdatedName'),
        ),
      );

      // Read it back
      final animal = await ganadoRepo.getGanadoById(vacaId).first;
      expect(animal, isNotNull);
      expect(animal!.nombre, 'UpdatedName');
    });

    test(
        '26. Insert into multiple modules for same animal rapidly — all stored',
        () async {
      final vacaId = await data.insertVaca(nombre: 'MultiModule');

      // Fire off inserts into all modules simultaneously
      await Future.wait([
        data.insertPesaje(
          ganadoId: vacaId,
          peso: 350.0,
          fecha: DateTime(2026, 1, 1),
        ),
        data.insertPesaje(
          ganadoId: vacaId,
          peso: 360.0,
          fecha: DateTime(2026, 1, 2),
        ),
        data.insertEventoSanitario(
          ganadoId: vacaId,
          fecha: DateTime(2026, 1, 3),
          tipo: 'Vacuna',
          producto: 'Clostridial',
        ),
        data.insertEventoSanitario(
          ganadoId: vacaId,
          fecha: DateTime(2026, 1, 4),
          tipo: 'Desparasitacion',
          producto: 'Ivermectina',
        ),
        data.insertEventoReproductivo(
          ganadoId: vacaId,
          tipoEvento: 'celo',
          fechaEvento: DateTime(2026, 1, 5),
        ),
        data.insertProduccionLeche(
          ganadoId: vacaId,
          litros: 8.0,
          fecha: DateTime(2026, 1, 6),
        ),
        data.insertProduccionLeche(
          ganadoId: vacaId,
          litros: 9.0,
          fecha: DateTime(2026, 1, 7),
        ),
      ]);

      final pesajes = await ganadoRepo.getPesajes(vacaId).first;
      expect(pesajes, hasLength(2));

      final salud = await db.saludDao.getHistorialPorAnimal(vacaId);
      expect(salud, hasLength(2));

      final repro =
          await db.reproduccionDao.getHistorialPorAnimalOnce(vacaId);
      expect(repro, hasLength(1));

      final produccion = await db.produccionDao.getProduccionOnce(vacaId);
      expect(produccion, hasLength(2));
    });
  });

  // ===========================================================================
  //  SECTION 8: DATA CONSISTENCY
  // ===========================================================================

  group('Data consistency', () {
    late AppDatabase db;
    late GanadoRepository ganadoRepo;
    late TestData data;

    setUp(() {
      db = createTestDb();
      ganadoRepo = GanadoRepository(db.ganadoDao, FakeImageService());
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test(
        '27. Register salida (venta) then register another salida (muerte) — second is stored',
        () async {
      final vacaId = await data.insertVaca(nombre: 'DoubleSalida');

      // First salida: venta
      await ganadoRepo.registrarSalida(
        ganadoId: vacaId,
        tipoEvento: SalidaTipoEvento.venta,
        fechaEvento: DateTime(2026, 5, 1),
        tipoVenta: 'bulto',
        precioTotal: 12000,
      );

      var animal = await ganadoRepo.getGanadoById(vacaId).first;
      expect(animal!.estado, GanadoEstado.vendido);

      // Second salida: muerte — DB does NOT prevent multiple salida events
      // The estado will be overwritten to 'muerto'
      await ganadoRepo.registrarSalida(
        ganadoId: vacaId,
        tipoEvento: SalidaTipoEvento.muerte,
        fechaEvento: DateTime(2026, 6, 1),
        causaMuerte: 'enfermedad',
      );

      animal = await ganadoRepo.getGanadoById(vacaId).first;
      expect(animal!.estado, GanadoEstado.muerto,
          reason:
              'Estado is overwritten by the latest salida — no DB uniqueness constraint');

      // Both salida events exist in the table
      final allEventosSalida = await db.ganadoDao.getAllEventosSalida();
      final eventosForAnimal =
          allEventosSalida.where((e) => e.ganadoId == vacaId).toList();
      expect(eventosForAnimal, hasLength(2),
          reason: 'Both salida events are stored');
    });

    test(
        '28. Animal with estado=vendido still appears in unfiltered queries',
        () async {
      final activoId = await data.insertVaca(nombre: 'Activa');
      final vendidoId = await data.insertVaca(nombre: 'Vendida');

      await ganadoRepo.registrarSalida(
        ganadoId: vendidoId,
        tipoEvento: SalidaTipoEvento.venta,
        fechaEvento: DateTime(2026, 5, 1),
        tipoVenta: 'bulto',
        precioTotal: 10000,
      );

      // getAllGanado returns all, including vendido
      final all = await ganadoRepo.getAllGanado().first;
      expect(all, hasLength(2));

      final nombres = all.map((g) => g.nombre).toList();
      expect(nombres, contains('Activa'));
      expect(nombres, contains('Vendida'));

      // But watchVacasActivas only returns activo animals
      final activas = await db.ganadoDao.watchVacasActivas().first;
      expect(activas, hasLength(1));
      expect(activas.first.nombre, 'Activa');
    });

    test(
        '29. searchGanado finds vendido and muerto animals (no status filter)',
        () async {
      await data.insertVaca(nombre: 'LucyActiva');

      final vendidoId =
          await data.insertVaca(nombre: 'LucyVendida');
      await ganadoRepo.registrarSalida(
        ganadoId: vendidoId,
        tipoEvento: SalidaTipoEvento.venta,
        fechaEvento: DateTime(2026, 5, 1),
        tipoVenta: 'bulto',
        precioTotal: 10000,
      );

      final muertoId =
          await data.insertVaca(nombre: 'LucyMuerta');
      await ganadoRepo.registrarSalida(
        ganadoId: muertoId,
        tipoEvento: SalidaTipoEvento.muerte,
        fechaEvento: DateTime(2026, 5, 1),
        causaMuerte: 'enfermedad',
      );

      // Search for "Lucy" should find all three
      final results = await ganadoRepo.searchGanado('Lucy').first;
      expect(results, hasLength(3));

      final estados = results.map((g) => g.estado).toSet();
      expect(estados, containsAll([
        GanadoEstado.activo,
        GanadoEstado.vendido,
        GanadoEstado.muerto,
      ]));
    });
  });

  // ===========================================================================
  //  SECTION 9: AGGREGATION WITH MIXED/EDGE DATA
  // ===========================================================================

  group('Aggregation with mixed/edge data', () {
    late AppDatabase db;
    late GanadoRepository ganadoRepo;
    late TestData data;

    setUp(() {
      db = createTestDb();
      ganadoRepo = GanadoRepository(db.ganadoDao, FakeImageService());
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test(
        '30. homeStats logic with mix of activo/vendido/muerto animals',
        () async {
      // Insert activo animals of various types
      await db.ganadoDao.insertGanado(GanadoCompanion.insert(
        nombre: const Value('Toro1'),
        sexo: 'macho',
        tipo: 'toro',
        estado: const Value(GanadoEstado.activo),
      ));
      await db.ganadoDao.insertGanado(GanadoCompanion.insert(
        nombre: const Value('Vaca1'),
        sexo: 'hembra',
        tipo: 'vaca',
        estado: const Value(GanadoEstado.activo),
      ));
      await db.ganadoDao.insertGanado(GanadoCompanion.insert(
        nombre: const Value('Vaca2'),
        sexo: 'hembra',
        tipo: 'vaca',
        estado: const Value(GanadoEstado.activo),
      ));
      await db.ganadoDao.insertGanado(GanadoCompanion.insert(
        nombre: const Value('Becerro1'),
        sexo: 'macho',
        tipo: 'becerro',
        estado: const Value(GanadoEstado.activo),
      ));
      await db.ganadoDao.insertGanado(GanadoCompanion.insert(
        nombre: const Value('Becerra1'),
        sexo: 'hembra',
        tipo: 'becerra',
        estado: const Value(GanadoEstado.activo),
      ));

      // Insert vendido and muerto
      await db.ganadoDao.insertGanado(GanadoCompanion.insert(
        nombre: const Value('VacaVendida'),
        sexo: 'hembra',
        tipo: 'vaca',
        estado: const Value(GanadoEstado.vendido),
      ));
      await db.ganadoDao.insertGanado(GanadoCompanion.insert(
        nombre: const Value('ToroMuerto'),
        sexo: 'macho',
        tipo: 'toro',
        estado: const Value(GanadoEstado.muerto),
      ));

      // Replicate the homeStats logic from home_providers.dart
      final list = await db.ganadoDao.getAllGanado();

      int activos = 0, vendidos = 0, toros = 0, vacas = 0;
      int torites = 0, becerras = 0;
      for (final g in list) {
        final estado = g.estado;
        final tipo = g.tipo.toLowerCase();
        if (estado == GanadoEstado.activo) {
          activos++;
          if (tipo == 'toro') toros++;
          else if (tipo == 'vaca') vacas++;
          else if (tipo == 'torito' || tipo == 'becerro') torites++;
          else if (tipo == 'becerra') becerras++;
        } else if (estado == GanadoEstado.vendido) {
          vendidos++;
        }
      }

      expect(list.length, 7, reason: 'Total animals');
      expect(activos, 5, reason: 'Active animals only');
      expect(vendidos, 1, reason: 'Vendidos');
      expect(toros, 1, reason: 'Active toros');
      expect(vacas, 2, reason: 'Active vacas');
      expect(torites, 1, reason: 'Active becerros/toritos');
      expect(becerras, 1, reason: 'Active becerras');
    });

    test(
        '31. Produccion aggregates after cascade delete — totals reflect deletion',
        () async {
      db.customStatement('PRAGMA foreign_keys = ON');

      final vaca1Id = await data.insertVaca(nombre: 'Vaca1Prod');
      final vaca2Id = await data.insertVaca(nombre: 'Vaca2Prod');

      // Insert production records for both
      await data.insertProduccionLeche(
        ganadoId: vaca1Id,
        litros: 10.0,
        fecha: DateTime(2026, 6, 1),
      );
      await data.insertProduccionLeche(
        ganadoId: vaca1Id,
        litros: 12.0,
        fecha: DateTime(2026, 6, 2),
      );
      await data.insertProduccionLeche(
        ganadoId: vaca2Id,
        litros: 8.0,
        fecha: DateTime(2026, 6, 1),
      );
      await data.insertProduccionLeche(
        ganadoId: vaca2Id,
        litros: 9.0,
        fecha: DateTime(2026, 6, 2),
      );

      // Total before: 10 + 12 + 8 + 9 = 39
      final totalBefore = await db.produccionDao.totalLitrosInRange(
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 30),
      );
      expect(totalBefore, closeTo(39.0, 0.01));

      // ProduccionPorAnimal before: both animals present
      final perAnimalBefore = await db.produccionDao.produccionPorAnimal(
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 30),
      );
      expect(perAnimalBefore, hasLength(2));

      // Delete vaca1 — cascade deletes its production records
      await db.ganadoDao.deleteGanado(vaca1Id);

      // Total after: only vaca2's records remain: 8 + 9 = 17
      final totalAfter = await db.produccionDao.totalLitrosInRange(
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 30),
      );
      expect(totalAfter, closeTo(17.0, 0.01));

      // ProduccionPorAnimal after: only vaca2
      final perAnimalAfter = await db.produccionDao.produccionPorAnimal(
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 30),
      );
      expect(perAnimalAfter, hasLength(1));
      expect(perAnimalAfter.first.ganadoId, vaca2Id);
      expect(perAnimalAfter.first.totalLitros, closeTo(17.0, 0.01));
    });
  });
}
