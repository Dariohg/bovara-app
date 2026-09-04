import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/ganado/data/ganado_repository_impl.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:bovara_multiplatform/features/salud/data/salud_repository.dart';
import 'package:bovara_multiplatform/features/reproduccion/data/reproduccion_repository.dart';
import 'package:bovara_multiplatform/features/produccion/data/produccion_repository.dart';
import 'package:bovara_multiplatform/features/bitacora/data/bitacora_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_image_service.dart';
import 'helpers/test_db.dart';
import 'helpers/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late TestData data;

  setUp(() {
    db = createTestDb();
    data = TestData(db);
  });

  tearDown(() async => await db.close());

  group('Backup data integrity', () {
    // ── 1. Complete data export roundtrip ──────────────────────────────────

    test('all tables populated and readable via DAOs', () async {
      // Populate ganado
      final vaca1 = await data.insertVaca(nombre: 'Vaca1');
      final vaca2 = await data.insertVaca(nombre: 'Vaca2');
      final toro1 = await data.insertToro(nombre: 'Toro1');

      // Pesajes
      await data.insertPesaje(ganadoId: vaca1, peso: 350.0, fecha: DateTime(2026, 1, 10));
      await data.insertPesaje(ganadoId: vaca1, peso: 370.0, fecha: DateTime(2026, 2, 10));
      await data.insertPesaje(ganadoId: vaca2, peso: 400.0, fecha: DateTime(2026, 1, 15));

      // Eventos sanitarios
      await data.insertEventoSanitario(
        ganadoId: vaca1,
        fecha: DateTime(2026, 2, 1),
        tipo: 'Vacuna',
        producto: 'Ivermectina',
      );
      await data.insertEventoSanitario(
        ganadoId: vaca2,
        fecha: DateTime(2026, 3, 1),
        tipo: 'Desparasitacion',
        producto: 'Albendazol',
      );

      // Eventos reproductivos
      await data.insertEventoReproductivo(
        ganadoId: vaca1,
        tipoEvento: 'monta',
        fechaEvento: DateTime(2026, 1, 15),
        resultado: 'pendiente',
        fechaProbableParto: DateTime(2026, 10, 25),
      );

      // Produccion leche
      await data.insertProduccionLeche(ganadoId: vaca1, litros: 8.0, fecha: DateTime(2026, 4, 1));
      await data.insertProduccionLeche(ganadoId: vaca2, litros: 9.5, fecha: DateTime(2026, 4, 1));

      // Bitacora
      await data.insertBitacora(titulo: 'Nota 1', contenido: 'Contenido 1');
      await data.insertBitacora(titulo: 'Nota 2', contenido: 'Contenido 2');

      // Movimientos financieros
      await db.finanzasDao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(5000.0),
        fecha: Value(DateTime(2026, 6, 15)),
        categoria: const Value('alimentacion'),
        descripcion: const Value('Compra de alimento'),
      ));

      // Potreros
      final potreroId = await db.lotesDao.insertPotrero(PotrerosCompanion(
        nombre: const Value('Potrero Norte'),
        tipo: const Value('potrero'),
      ));

      // Lotes
      final loteId = await db.lotesDao.insertLote(LotesCompanion(
        nombre: const Value('Lote Engorda'),
        potreroId: Value(potreroId),
        proposito: const Value('engorda'),
      ));

      // GanadoLotes
      await db.lotesDao.assignAnimalToLote(vaca1, loteId);
      await db.lotesDao.assignAnimalToLote(toro1, loteId);

      // Read all data back via DAOs
      final allGanado = await db.ganadoDao.getAllGanado();
      expect(allGanado, hasLength(3));

      final allPesajes = await db.ganadoDao.getAllPesajes();
      expect(allPesajes, hasLength(3));

      final allSanitarios = await db.saludDao.getAll();
      expect(allSanitarios, hasLength(2));

      final allReproductivos = await db.reproduccionDao.getAll();
      expect(allReproductivos, hasLength(1));

      final produccionVaca1 = await db.produccionDao.getProduccionOnce(vaca1);
      final produccionVaca2 = await db.produccionDao.getProduccionOnce(vaca2);
      expect(produccionVaca1.length + produccionVaca2.length, 2);

      final allBitacora = await db.bitacoraDao.getAllNotas();
      expect(allBitacora, hasLength(2));

      final allPotreros = await db.lotesDao.getAllPotreros();
      expect(allPotreros, hasLength(1));

      final allLotes = await db.lotesDao.getAllLotes();
      expect(allLotes, hasLength(1));

      final animalesEnLote = await db.lotesDao.getAnimalesByLote(loteId);
      expect(animalesEnLote, hasLength(2));

      final finanzas = await db.finanzasDao.watchAll().first;
      expect(finanzas, hasLength(1));
    });

    // ── 2. Two databases contain same data after manual copy ──────────────

    test('two separate databases contain same data after manual copy', () async {
      // Populate db1
      final vaca1 = await data.insertVaca(nombre: 'VacaCopy', arete: 'AR001');
      await data.insertPesaje(ganadoId: vaca1, peso: 450.0, fecha: DateTime(2026, 3, 1));
      await data.insertEventoSanitario(
        ganadoId: vaca1,
        fecha: DateTime(2026, 3, 10),
        tipo: 'Vacuna',
        producto: 'Triple Bovina',
      );
      await data.insertEventoReproductivo(
        ganadoId: vaca1,
        tipoEvento: 'celo',
        fechaEvento: DateTime(2026, 4, 1),
      );
      await data.insertProduccionLeche(ganadoId: vaca1, litros: 12.0, fecha: DateTime(2026, 5, 1));
      await data.insertBitacora(titulo: 'Registro', contenido: 'Contenido copiado');

      // Read from db1
      final db1Ganado = await db.ganadoDao.getAllGanado();
      final db1Pesajes = await db.ganadoDao.getAllPesajes();
      final db1Sanitarios = await db.saludDao.getAll();
      final db1Reproductivos = await db.reproduccionDao.getAll();
      final db1Bitacora = await db.bitacoraDao.getAllNotas();

      // Create db2 and insert the same data
      final db2 = createTestDb();
      final data2 = TestData(db2);

      final vaca1InDb2 = await data2.insertVaca(nombre: 'VacaCopy', arete: 'AR001');
      await data2.insertPesaje(ganadoId: vaca1InDb2, peso: 450.0, fecha: DateTime(2026, 3, 1));
      await data2.insertEventoSanitario(
        ganadoId: vaca1InDb2,
        fecha: DateTime(2026, 3, 10),
        tipo: 'Vacuna',
        producto: 'Triple Bovina',
      );
      await data2.insertEventoReproductivo(
        ganadoId: vaca1InDb2,
        tipoEvento: 'celo',
        fechaEvento: DateTime(2026, 4, 1),
      );
      await data2.insertProduccionLeche(ganadoId: vaca1InDb2, litros: 12.0, fecha: DateTime(2026, 5, 1));
      await data2.insertBitacora(titulo: 'Registro', contenido: 'Contenido copiado');

      // Read from db2
      final db2Ganado = await db2.ganadoDao.getAllGanado();
      final db2Pesajes = await db2.ganadoDao.getAllPesajes();
      final db2Sanitarios = await db2.saludDao.getAll();
      final db2Reproductivos = await db2.reproduccionDao.getAll();
      final db2Bitacora = await db2.bitacoraDao.getAllNotas();

      // Verify both have identical counts
      expect(db2Ganado.length, db1Ganado.length);
      expect(db2Pesajes.length, db1Pesajes.length);
      expect(db2Sanitarios.length, db1Sanitarios.length);
      expect(db2Reproductivos.length, db1Reproductivos.length);
      expect(db2Bitacora.length, db1Bitacora.length);

      // Verify field-level match on ganado
      expect(db2Ganado.first.nombre, db1Ganado.first.nombre);
      expect(db2Ganado.first.numeroArete, db1Ganado.first.numeroArete);

      await db2.close();
    });

    // ── 3. All ganado fields survive roundtrip ────────────────────────────

    test('all ganado fields survive roundtrip', () async {
      final madreId = await data.insertVaca(nombre: 'Madre');
      final padreId = await data.insertToro(nombre: 'Padre');

      final animalId = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('Lupita'),
          numeroArete: const Value('MX-12345'),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
          color: const Value('pinto'),
          raza: const Value('Angus'),
          fechaNacimiento: Value(DateTime(2020, 6, 15)),
          imagenUrl: const Value('/path/to/image.jpg'),
          notas: const Value('Excelente productora'),
          madreId: Value(madreId),
          padreId: Value(padreId),
          padreNombre: const Value('El Patron'),
          areteBoton: const Value(true),
          areteBandera: const Value(true),
        ),
      );

      final animal = await db.ganadoDao.getGanadoByIdOnce(animalId);
      expect(animal, isNotNull, reason: 'Animal should exist after insert');
      expect(animal!.nombre, 'Lupita');
      expect(animal.numeroArete, 'MX-12345');
      expect(animal.sexo, 'hembra');
      expect(animal.tipo, 'vaca');
      expect(animal.estado, GanadoEstado.activo);
      expect(animal.color, 'pinto');
      expect(animal.raza, 'Angus');
      expect(animal.fechaNacimiento, DateTime(2020, 6, 15));
      expect(animal.imagenUrl, '/path/to/image.jpg');
      expect(animal.notas, 'Excelente productora');
      expect(animal.madreId, madreId);
      expect(animal.padreId, padreId);
      expect(animal.padreNombre, 'El Patron');
      expect(animal.areteBoton, true);
      expect(animal.areteBandera, true);
    });

    // ── 4. All salud fields survive roundtrip ─────────────────────────────

    test('all salud fields survive roundtrip', () async {
      final animalId = await data.insertVaca(nombre: 'VacaSalud');

      final eventoId = await db.saludDao.insertEvento(
        EventosSanitariosCompanion(
          ganadoId: Value(animalId),
          fecha: Value(DateTime(2026, 5, 10)),
          tipo: const Value('Vacuna'),
          producto: const Value('Ivermectina Plus'),
          medicamentoId: const Value(null),
          dosis: const Value('10ml'),
          observaciones: const Value('Aplicacion subcutanea'),
          proximaDosis: Value(DateTime(2026, 11, 10)),
          esLote: const Value(true),
          loteId: const Value('lote_202605'),
        ),
      );

      final eventos = await db.saludDao.getHistorialPorAnimal(animalId);
      expect(eventos, hasLength(1));
      final e = eventos.first;
      expect(e.id, eventoId);
      expect(e.ganadoId, animalId);
      expect(e.fecha, DateTime(2026, 5, 10));
      expect(e.tipo, 'Vacuna');
      expect(e.producto, 'Ivermectina Plus');
      expect(e.dosis, '10ml');
      expect(e.observaciones, 'Aplicacion subcutanea');
      expect(e.proximaDosis, DateTime(2026, 11, 10));
      expect(e.esLote, true);
      expect(e.loteId, 'lote_202605');
    });

    // ── 5. All repro fields survive roundtrip ─────────────────────────────

    test('all repro fields survive roundtrip', () async {
      final animalId = await data.insertVaca(nombre: 'VacaRepro');

      final eventoId = await db.reproduccionDao.insertEvento(
        EventosReproductivosCompanion(
          ganadoId: Value(animalId),
          tipoEvento: const Value('inseminacion'),
          fechaEvento: Value(DateTime(2026, 3, 20)),
          resultado: const Value('pendiente'),
          fechaProbableParto: Value(DateTime(2026, 12, 28)),
          observaciones: const Value('Semen importado de EUA'),
        ),
      );

      final eventos = await db.reproduccionDao.getHistorialPorAnimalOnce(animalId);
      expect(eventos, hasLength(1));
      final e = eventos.first;
      expect(e.id, eventoId);
      expect(e.ganadoId, animalId);
      expect(e.tipoEvento, 'inseminacion');
      expect(e.fechaEvento, DateTime(2026, 3, 20));
      expect(e.resultado, 'pendiente');
      expect(e.fechaProbableParto, DateTime(2026, 12, 28));
      expect(e.observaciones, 'Semen importado de EUA');
    });

    // ── 6. DateTime precision ─────────────────────────────────────────────

    test('DateTime precision is preserved at second level', () async {
      // Drift stores dateTime as Unix epoch seconds (not milliseconds),
      // so sub-second precision is truncated. We verify second-level fidelity.
      final preciseDate = DateTime(2026, 7, 15, 14, 30, 45);
      final animalId = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('VacaPrecision'),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
          fechaNacimiento: Value(preciseDate),
        ),
      );

      final animal = await db.ganadoDao.getGanadoByIdOnce(animalId);
      expect(animal, isNotNull);
      expect(
        animal!.fechaNacimiento,
        preciseDate,
        reason: 'DateTime should be preserved at second precision',
      );
      expect(animal.fechaNacimiento!.hour, 14);
      expect(animal.fechaNacimiento!.minute, 30);
      expect(animal.fechaNacimiento!.second, 45);

      // Also test on pesaje
      final precisePesajeDate = DateTime(2026, 8, 20, 9, 15, 30);
      await data.insertPesaje(ganadoId: animalId, peso: 500.0, fecha: precisePesajeDate);

      final pesajes = await db.ganadoDao.getPesajesPorAnimal(animalId);
      expect(pesajes, hasLength(1));
      expect(
        pesajes.first.fecha,
        precisePesajeDate,
        reason: 'Pesaje DateTime should be preserved at second precision',
      );

      // Also test on evento sanitario
      final preciseEventDate = DateTime(2026, 9, 1, 16, 45, 0);
      final preciseProximaDosis = DateTime(2027, 3, 1, 8, 0, 0);
      await db.saludDao.insertEvento(EventosSanitariosCompanion(
        ganadoId: Value(animalId),
        fecha: Value(preciseEventDate),
        tipo: const Value('Vacuna'),
        producto: const Value('Test'),
        proximaDosis: Value(preciseProximaDosis),
      ));

      final eventos = await db.saludDao.getHistorialPorAnimal(animalId);
      expect(eventos, hasLength(1));
      expect(
        eventos.first.fecha,
        preciseEventDate,
        reason: 'Evento fecha should be preserved at second precision',
      );
      expect(
        eventos.first.proximaDosis,
        preciseProximaDosis,
        reason: 'ProximaDosis should be preserved at second precision',
      );
    });

    // ── 7. Large dataset ──────────────────────────────────────────────────

    test('large dataset is stored and retrieved completely', () async {
      // Insert 50 animals
      final animalIds = <int>[];
      for (var i = 0; i < 50; i++) {
        final id = await data.insertVaca(nombre: 'Vaca_$i', arete: 'A${i.toString().padLeft(3, '0')}');
        animalIds.add(id);
      }

      // Insert 200 pesajes (4 per animal for the first 50)
      for (var i = 0; i < 200; i++) {
        await data.insertPesaje(
          ganadoId: animalIds[i % 50],
          peso: 300.0 + i,
          fecha: DateTime(2026, 1, 1).add(Duration(days: i)),
        );
      }

      // Insert 100 health events (2 per animal for the first 50)
      for (var i = 0; i < 100; i++) {
        await data.insertEventoSanitario(
          ganadoId: animalIds[i % 50],
          fecha: DateTime(2026, 2, 1).add(Duration(days: i)),
          tipo: 'Vacuna',
          producto: 'Producto_${i % 10}',
        );
      }

      // Insert 50 reproductive events (1 per animal)
      for (var i = 0; i < 50; i++) {
        await data.insertEventoReproductivo(
          ganadoId: animalIds[i],
          tipoEvento: 'monta',
          fechaEvento: DateTime(2026, 3, 1).add(Duration(days: i)),
          resultado: 'pendiente',
        );
      }

      // Insert 100 production records (2 per animal for the first 50)
      for (var i = 0; i < 100; i++) {
        await data.insertProduccionLeche(
          ganadoId: animalIds[i % 50],
          litros: 5.0 + (i % 20),
          fecha: DateTime(2026, 4, 1).add(Duration(days: i)),
        );
      }

      // Insert 20 bitacora notes
      for (var i = 0; i < 20; i++) {
        await data.insertBitacora(
          titulo: 'Nota_$i',
          contenido: 'Contenido de la nota $i',
        );
      }

      // Read ALL back and verify counts
      final allGanado = await db.ganadoDao.getAllGanado();
      expect(allGanado, hasLength(50), reason: '50 animals should be stored');

      final allPesajes = await db.ganadoDao.getAllPesajes();
      expect(allPesajes, hasLength(200), reason: '200 pesajes should be stored');

      final allSanitarios = await db.saludDao.getAll();
      expect(allSanitarios, hasLength(100), reason: '100 health events should be stored');

      final allReproductivos = await db.reproduccionDao.getAll();
      expect(allReproductivos, hasLength(50), reason: '50 repro events should be stored');

      // Count production records across all animals
      var totalProduccion = 0;
      for (final id in animalIds) {
        final prod = await db.produccionDao.getProduccionOnce(id);
        totalProduccion += prod.length;
      }
      expect(totalProduccion, 100, reason: '100 production records should be stored');

      final allBitacora = await db.bitacoraDao.getAllNotas();
      expect(allBitacora, hasLength(20), reason: '20 bitacora notes should be stored');
    });

    // ── 8. Orphan-free after delete (cascade) ─────────────────────────────

    test('orphan-free after delete - cascade removes all related records', () async {
      final animalId = await data.insertVaca(nombre: 'AnimalParaBorrar');

      // Insert pesajes
      await data.insertPesaje(ganadoId: animalId, peso: 350.0, fecha: DateTime(2026, 1, 10));
      await data.insertPesaje(ganadoId: animalId, peso: 370.0, fecha: DateTime(2026, 2, 10));

      // Insert health events
      await data.insertEventoSanitario(
        ganadoId: animalId,
        fecha: DateTime(2026, 2, 1),
        tipo: 'Vacuna',
        producto: 'Ivermectina',
        dosis: '5ml',
      );

      // Insert reproductive events
      await data.insertEventoReproductivo(
        ganadoId: animalId,
        tipoEvento: 'monta',
        fechaEvento: DateTime(2026, 3, 1),
        resultado: 'pendiente',
        fechaProbableParto: DateTime(2026, 12, 10),
      );

      // Insert production records
      await data.insertProduccionLeche(ganadoId: animalId, litros: 10.0, fecha: DateTime(2026, 4, 1));

      // Verify everything exists before delete
      expect(await db.ganadoDao.getAllPesajes(), hasLength(2));
      expect(await db.saludDao.getAll(), hasLength(1));
      expect(await db.reproduccionDao.getAll(), hasLength(1));
      expect(await db.produccionDao.getProduccionOnce(animalId), hasLength(1));

      // Enable foreign keys and delete
      db.customStatement('PRAGMA foreign_keys = ON');
      await db.ganadoDao.deleteGanado(animalId);

      // Animal should be gone
      final animal = await db.ganadoDao.getGanadoByIdOnce(animalId);
      expect(animal, isNull, reason: 'Animal should be deleted');

      // All related records should be cascade-deleted
      final pesajesAfter = await db.ganadoDao.getAllPesajes();
      expect(pesajesAfter, isEmpty, reason: 'Pesajes should be cascade-deleted');

      final sanitariosAfter = await db.saludDao.getAll();
      expect(sanitariosAfter, isEmpty, reason: 'Health events should be cascade-deleted');

      final reproAfter = await db.reproduccionDao.getAll();
      expect(reproAfter, isEmpty, reason: 'Repro events should be cascade-deleted');

      final produccionAfter = await db.produccionDao.getProduccionOnce(animalId);
      expect(produccionAfter, isEmpty, reason: 'Production records should be cascade-deleted');
    });

    // ── 9. Schema version check ───────────────────────────────────────────

    test('schema version matches expected version 28', () {
      expect(db.schemaVersion, 28, reason: 'Schema version should be 28');
    });

    // ── 10. Fresh database has all tables ─────────────────────────────────

    test('fresh database has all tables accessible without errors', () async {
      final freshDb = createTestDb();

      // All table queries should return empty lists without errors
      final ganado = await freshDb.ganadoDao.getAllGanado();
      expect(ganado, isEmpty, reason: 'Ganado table should exist and be empty');

      final pesajes = await freshDb.ganadoDao.getAllPesajes();
      expect(pesajes, isEmpty, reason: 'Pesajes table should exist and be empty');

      final sanitarios = await freshDb.saludDao.getAll();
      expect(sanitarios, isEmpty, reason: 'EventosSanitarios table should exist and be empty');

      final reproductivos = await freshDb.reproduccionDao.getAll();
      expect(reproductivos, isEmpty, reason: 'EventosReproductivos table should exist and be empty');

      final produccion = await freshDb.produccionDao.getProduccionOnce(0);
      expect(produccion, isEmpty, reason: 'ProduccionLeche table should exist and return empty for non-existent ID');

      final bitacora = await freshDb.bitacoraDao.getAllNotas();
      expect(bitacora, isEmpty, reason: 'Bitacora table should exist and be empty');

      final potreros = await freshDb.lotesDao.getAllPotreros();
      expect(potreros, isEmpty, reason: 'Potreros table should exist and be empty');

      final lotes = await freshDb.lotesDao.getAllLotes();
      expect(lotes, isEmpty, reason: 'Lotes table should exist and be empty');

      // Finanzas via stream
      final finanzas = await freshDb.finanzasDao.watchAll().first;
      expect(finanzas, isEmpty, reason: 'MovimientosFinancieros table should exist and be empty');

      // EventosSalida
      final eventosSalida = await freshDb.ganadoDao.getAllEventosSalida();
      expect(eventosSalida, isEmpty, reason: 'EventosSalida table should exist and be empty');

      await freshDb.close();
    });
  });
}
