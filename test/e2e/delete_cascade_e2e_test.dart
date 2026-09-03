import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/ganado/data/ganado_repository_impl.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:bovara_multiplatform/features/salud/data/salud_repository.dart';
import 'package:bovara_multiplatform/features/reproduccion/data/reproduccion_repository.dart';
import 'package:bovara_multiplatform/features/produccion/data/produccion_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_image_service.dart';
import 'helpers/test_db.dart';
import 'helpers/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late GanadoRepository ganadoRepo;
  late SaludRepository saludRepo;
  late ReproduccionRepository reproRepo;
  late ProduccionRepository produccionRepo;
  late TestData data;

  setUp(() {
    db = createTestDb();
    // Enable foreign keys so CASCADE and SET NULL constraints work in tests.
    // The production _openConnection() sets this PRAGMA, but forTesting() does not.
    db.customStatement('PRAGMA foreign_keys = ON');
    ganadoRepo = GanadoRepository(db.ganadoDao, FakeImageService());
    saludRepo = SaludRepository(db.saludDao);
    reproRepo = ReproduccionRepository(db.reproduccionDao);
    produccionRepo = ProduccionRepository(db.produccionDao);
    data = TestData(db);
  });

  tearDown(() async => await db.close());

  group('Cascade delete - pesajes', () {
    test('deleting an animal removes all its pesajes', () async {
      final id = await data.insertVaca(nombre: 'ConPesajes');
      await data.insertPesaje(ganadoId: id, peso: 350.0, fecha: DateTime(2026, 1, 10));
      await data.insertPesaje(ganadoId: id, peso: 370.0, fecha: DateTime(2026, 2, 10));
      await data.insertPesaje(ganadoId: id, peso: 390.0, fecha: DateTime(2026, 3, 10));

      // Verify pesajes exist before deletion.
      final pesajesBefore = await db.ganadoDao.watchPesajesPorAnimal(id).first;
      expect(pesajesBefore, hasLength(3));

      // Delete via DAO to avoid NotificationService platform channel issues.
      await db.ganadoDao.deleteGanado(id);

      // Animal should be gone.
      final animal = await db.ganadoDao.getGanadoById(id).first;
      expect(animal, isNull);

      // All pesajes should be cascade-deleted.
      final pesajesAfter = await db.ganadoDao.watchPesajesPorAnimal(id).first;
      expect(pesajesAfter, isEmpty);
    });
  });

  group('Cascade delete - health events', () {
    test('deleting an animal removes all its health events', () async {
      final id = await data.insertVaca(nombre: 'ConSalud');
      await data.insertEventoSanitario(
        ganadoId: id,
        fecha: DateTime(2026, 2, 1),
        tipo: 'Vacuna',
        producto: 'Ivermectina',
        dosis: '5ml',
      );
      await data.insertEventoSanitario(
        ganadoId: id,
        fecha: DateTime(2026, 3, 1),
        tipo: 'Desparasitacion',
        producto: 'Albendazol',
      );

      // Verify health events exist before deletion.
      final saludBefore = await saludRepo.getHistorial(id).first;
      expect(saludBefore, hasLength(2));

      await db.ganadoDao.deleteGanado(id);

      // All health events should be cascade-deleted.
      final saludAfter = await saludRepo.getHistorial(id).first;
      expect(saludAfter, isEmpty);
    });
  });

  group('Cascade delete - reproductive events', () {
    test('deleting an animal removes all its reproductive events', () async {
      final id = await data.insertVaca(nombre: 'ConRepro');
      await data.insertEventoReproductivo(
        ganadoId: id,
        tipoEvento: 'monta',
        fechaEvento: DateTime(2026, 1, 15),
        resultado: 'pendiente',
        fechaProbableParto: DateTime(2026, 10, 25),
      );
      await data.insertEventoReproductivo(
        ganadoId: id,
        tipoEvento: 'palpacion',
        fechaEvento: DateTime(2026, 3, 1),
        resultado: 'prenada',
      );

      // Verify reproductive events exist before deletion.
      final reproBefore = await reproRepo.getHistorial(id).first;
      expect(reproBefore, hasLength(2));

      await db.ganadoDao.deleteGanado(id);

      // All reproductive events should be cascade-deleted.
      final reproAfter = await reproRepo.getHistorial(id).first;
      expect(reproAfter, isEmpty);
    });
  });

  group('Cascade delete - production records', () {
    test('deleting an animal removes all its milk production records', () async {
      final id = await data.insertVaca(nombre: 'ConProduccion');
      await data.insertProduccionLeche(
        ganadoId: id,
        litros: 8.5,
        fecha: DateTime(2026, 4, 1),
      );
      await data.insertProduccionLeche(
        ganadoId: id,
        litros: 9.0,
        fecha: DateTime(2026, 4, 2),
      );
      await data.insertProduccionLeche(
        ganadoId: id,
        litros: 7.5,
        fecha: DateTime(2026, 4, 3),
      );

      // Verify production records exist before deletion.
      final produccionBefore = await produccionRepo.getHistorial(id).first;
      expect(produccionBefore, hasLength(3));

      await db.ganadoDao.deleteGanado(id);

      // All production records should be cascade-deleted.
      final produccionAfter = await produccionRepo.getHistorial(id).first;
      expect(produccionAfter, isEmpty);
    });
  });

  group('SET NULL - parent references', () {
    test('deleting a madre sets madreId to null on children', () async {
      final madreId = await data.insertVaca(nombre: 'MadreBorrada');
      final hijo1Id = await data.insertCria(
        sexo: 'macho',
        nombre: 'Hijo1',
        madreId: madreId,
      );
      final hijo2Id = await data.insertCria(
        sexo: 'hembra',
        nombre: 'Hija2',
        madreId: madreId,
      );

      // Verify children have madreId set before deletion.
      final hijo1Before = await db.ganadoDao.getGanadoById(hijo1Id).first;
      expect(hijo1Before!.madreId, madreId);
      final hijo2Before = await db.ganadoDao.getGanadoById(hijo2Id).first;
      expect(hijo2Before!.madreId, madreId);

      await db.ganadoDao.deleteGanado(madreId);

      // Madre should be gone.
      final madre = await db.ganadoDao.getGanadoById(madreId).first;
      expect(madre, isNull);

      // Children should still exist but with madreId set to null.
      final hijo1After = await db.ganadoDao.getGanadoById(hijo1Id).first;
      expect(hijo1After, isNotNull, reason: 'Child should survive parent deletion');
      expect(hijo1After!.madreId, isNull, reason: 'madreId should be SET NULL');
      expect(hijo1After.nombre, 'Hijo1');

      final hijo2After = await db.ganadoDao.getGanadoById(hijo2Id).first;
      expect(hijo2After, isNotNull, reason: 'Child should survive parent deletion');
      expect(hijo2After!.madreId, isNull, reason: 'madreId should be SET NULL');
      expect(hijo2After.nombre, 'Hija2');
    });

    test('deleting a padre sets padreId to null on children', () async {
      final padreId = await data.insertToro(nombre: 'PadreBorrado');
      final criaId = await data.insertCria(
        sexo: 'macho',
        nombre: 'Becerro',
        padreId: padreId,
      );

      final criaBefore = await db.ganadoDao.getGanadoById(criaId).first;
      expect(criaBefore!.padreId, padreId);

      await db.ganadoDao.deleteGanado(padreId);

      final criaAfter = await db.ganadoDao.getGanadoById(criaId).first;
      expect(criaAfter, isNotNull, reason: 'Child should survive parent deletion');
      expect(criaAfter!.padreId, isNull, reason: 'padreId should be SET NULL');
    });
  });

  group('Full cascade - all record types', () {
    test('deleting an animal with all record types removes everything', () async {
      final id = await data.insertVaca(nombre: 'AnimalCompleto');

      // Insert pesajes.
      await data.insertPesaje(ganadoId: id, peso: 300.0, fecha: DateTime(2026, 1, 1));
      await data.insertPesaje(ganadoId: id, peso: 320.0, fecha: DateTime(2026, 2, 1));

      // Insert health events.
      await data.insertEventoSanitario(
        ganadoId: id,
        fecha: DateTime(2026, 1, 15),
        tipo: 'Vacuna',
        producto: 'Triple Bovina',
      );
      await data.insertEventoSanitario(
        ganadoId: id,
        fecha: DateTime(2026, 3, 15),
        tipo: 'Desparasitacion',
        producto: 'Ivermectina',
        dosis: '10ml',
      );

      // Insert reproductive events.
      await data.insertEventoReproductivo(
        ganadoId: id,
        tipoEvento: 'monta',
        fechaEvento: DateTime(2026, 2, 1),
        resultado: 'pendiente',
        fechaProbableParto: DateTime(2026, 11, 11),
      );

      // Insert milk production records.
      await data.insertProduccionLeche(
        ganadoId: id,
        litros: 10.0,
        fecha: DateTime(2026, 4, 1),
      );
      await data.insertProduccionLeche(
        ganadoId: id,
        litros: 11.5,
        fecha: DateTime(2026, 4, 2),
      );

      // Verify all records exist before deletion.
      final pesajesBefore = await db.ganadoDao.watchPesajesPorAnimal(id).first;
      expect(pesajesBefore, hasLength(2), reason: 'pesajes should exist before delete');

      final saludBefore = await saludRepo.getHistorial(id).first;
      expect(saludBefore, hasLength(2), reason: 'health events should exist before delete');

      final reproBefore = await reproRepo.getHistorial(id).first;
      expect(reproBefore, hasLength(1), reason: 'repro events should exist before delete');

      final produccionBefore = await produccionRepo.getHistorial(id).first;
      expect(produccionBefore, hasLength(2), reason: 'production records should exist before delete');

      // Delete the animal via DAO (bypassing NotificationService).
      await db.ganadoDao.deleteGanado(id);

      // Animal should be gone.
      final animal = await db.ganadoDao.getGanadoById(id).first;
      expect(animal, isNull, reason: 'animal should be deleted');

      // All related records should be cascade-deleted.
      final pesajesAfter = await db.ganadoDao.watchPesajesPorAnimal(id).first;
      expect(pesajesAfter, isEmpty, reason: 'pesajes should be cascade-deleted');

      final saludAfter = await saludRepo.getHistorial(id).first;
      expect(saludAfter, isEmpty, reason: 'health events should be cascade-deleted');

      final reproAfter = await reproRepo.getHistorial(id).first;
      expect(reproAfter, isEmpty, reason: 'repro events should be cascade-deleted');

      final produccionAfter = await produccionRepo.getHistorial(id).first;
      expect(produccionAfter, isEmpty, reason: 'production records should be cascade-deleted');
    });

    test('deleting one animal does not affect another animal records', () async {
      final idToDelete = await data.insertVaca(nombre: 'Borrar');
      final idToKeep = await data.insertVaca(nombre: 'Conservar');

      // Insert records for both animals.
      await data.insertPesaje(ganadoId: idToDelete, peso: 300.0, fecha: DateTime(2026, 1, 1));
      await data.insertPesaje(ganadoId: idToKeep, peso: 400.0, fecha: DateTime(2026, 1, 1));

      await data.insertEventoSanitario(
        ganadoId: idToDelete,
        fecha: DateTime(2026, 2, 1),
        tipo: 'Vacuna',
        producto: 'ProductoA',
      );
      await data.insertEventoSanitario(
        ganadoId: idToKeep,
        fecha: DateTime(2026, 2, 1),
        tipo: 'Vacuna',
        producto: 'ProductoB',
      );

      await data.insertEventoReproductivo(
        ganadoId: idToDelete,
        tipoEvento: 'celo',
        fechaEvento: DateTime(2026, 3, 1),
      );
      await data.insertEventoReproductivo(
        ganadoId: idToKeep,
        tipoEvento: 'celo',
        fechaEvento: DateTime(2026, 3, 1),
      );

      await data.insertProduccionLeche(
        ganadoId: idToDelete,
        litros: 5.0,
        fecha: DateTime(2026, 4, 1),
      );
      await data.insertProduccionLeche(
        ganadoId: idToKeep,
        litros: 8.0,
        fecha: DateTime(2026, 4, 1),
      );

      // Delete only the first animal.
      await db.ganadoDao.deleteGanado(idToDelete);

      // Deleted animal's records should be gone.
      final deletedAnimal = await db.ganadoDao.getGanadoById(idToDelete).first;
      expect(deletedAnimal, isNull);

      final deletedPesajes = await db.ganadoDao.watchPesajesPorAnimal(idToDelete).first;
      expect(deletedPesajes, isEmpty);

      final deletedSalud = await saludRepo.getHistorial(idToDelete).first;
      expect(deletedSalud, isEmpty);

      final deletedRepro = await reproRepo.getHistorial(idToDelete).first;
      expect(deletedRepro, isEmpty);

      final deletedProduccion = await produccionRepo.getHistorial(idToDelete).first;
      expect(deletedProduccion, isEmpty);

      // Kept animal's records should be intact.
      final keptAnimal = await db.ganadoDao.getGanadoById(idToKeep).first;
      expect(keptAnimal, isNotNull);
      expect(keptAnimal!.nombre, 'Conservar');

      final keptPesajes = await db.ganadoDao.watchPesajesPorAnimal(idToKeep).first;
      expect(keptPesajes, hasLength(1));
      expect(keptPesajes.first.peso, 400.0);

      final keptSalud = await saludRepo.getHistorial(idToKeep).first;
      expect(keptSalud, hasLength(1));
      expect(keptSalud.first.producto, 'ProductoB');

      final keptRepro = await reproRepo.getHistorial(idToKeep).first;
      expect(keptRepro, hasLength(1));

      final keptProduccion = await produccionRepo.getHistorial(idToKeep).first;
      expect(keptProduccion, hasLength(1));
      expect(keptProduccion.first.litros, 8.0);
    });
  });
}
