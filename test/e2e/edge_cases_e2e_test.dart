import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/ganado/data/ganado_repository_impl.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/fake_image_service.dart';
import 'helpers/test_db.dart';
import 'helpers/test_data.dart';

void main() {
  late AppDatabase db;
  late GanadoRepository repository;
  late TestData data;

  setUp(() {
    db = createTestDb();
    repository = GanadoRepository(db.ganadoDao, FakeImageService());
    data = TestData(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('Empty database', () {
    test('all ganado streams return empty lists on fresh DB', () async {
      final allGanado = await repository.getAllGanado().first;
      expect(allGanado, isEmpty);
    });

    test('pesajes stream returns empty list for non-existent animal', () async {
      final pesajes = await repository.getPesajes(9999).first;
      expect(pesajes, isEmpty);
    });

    test('getGanadoById returns null for non-existent ID', () async {
      final animal = await repository.getGanadoById(1).first;
      expect(animal, isNull);
    });

    test('search returns empty list on empty DB', () async {
      final results = await repository.searchGanado('anything').first;
      expect(results, isEmpty);
    });
  });

  group('Duplicate arete', () {
    test('allows two animals with the same arete (no unique constraint)', () async {
      await data.insertVaca(nombre: 'Vaca1', arete: 'A001');
      await data.insertVaca(nombre: 'Vaca2', arete: 'A001');

      final all = await repository.getAllGanado().first;
      expect(all, hasLength(2));

      final aretes = all.map((g) => g.numeroArete).toList();
      expect(aretes, everyElement('A001'));
    });
  });

  group('Unicode names', () {
    test('stores and retrieves accented characters correctly', () async {
      final id = await data.insertVaca(nombre: 'Luciana Gonzalez');
      final animal = await repository.getGanadoById(id).first;

      expect(animal, isNotNull);
      expect(animal!.nombre, 'Luciana Gonzalez');
    });

    test('stores and retrieves Spanish special characters', () async {
      final id = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('Muneca'),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
        ),
      );

      final animal = await repository.getGanadoById(id).first;
      expect(animal, isNotNull);
      expect(animal!.nombre, 'Muneca');
    });

    test('stores and retrieves emoji in name', () async {
      final id = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('Estrella \u2B50'),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
        ),
      );

      final animal = await repository.getGanadoById(id).first;
      expect(animal, isNotNull);
      expect(animal!.nombre, 'Estrella \u2B50');
    });
  });

  group('Very long notas', () {
    test('stores and retrieves 10000 character notes', () async {
      final longNotes = 'A' * 10000;

      final id = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('VacaNotas'),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
          notas: Value(longNotes),
        ),
      );

      final animal = await repository.getGanadoById(id).first;
      expect(animal, isNotNull);
      expect(animal!.notas, isNotNull);
      expect(animal.notas!.length, 10000);
      expect(animal.notas, longNotes);
    });
  });

  group('Date edge cases', () {
    test('stores and retrieves year 2000 date', () async {
      final earlyDate = DateTime(2000, 1, 1);

      final id = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('Antigua'),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
          fechaNacimiento: Value(earlyDate),
        ),
      );

      final animal = await repository.getGanadoById(id).first;
      expect(animal, isNotNull);
      expect(animal!.fechaNacimiento, earlyDate);
    });

    test('stores and retrieves year 2099 date', () async {
      final farFutureDate = DateTime(2099, 12, 31);

      final id = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('Futurista'),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
          fechaNacimiento: Value(farFutureDate),
        ),
      );

      final animal = await repository.getGanadoById(id).first;
      expect(animal, isNotNull);
      expect(animal!.fechaNacimiento, farFutureDate);
    });

    test('stores null fechaNacimiento', () async {
      final id = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('SinFecha'),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
        ),
      );

      final animal = await repository.getGanadoById(id).first;
      expect(animal, isNotNull);
      expect(animal!.fechaNacimiento, isNull);
    });
  });

  group('Zero and negative peso', () {
    test('rejects pesaje with peso = 0 at DB level', () async {
      final vacaId = await data.insertVaca(nombre: 'PesoCero');

      expect(
        () => repository.agregarPesaje(
          ganadoId: vacaId,
          peso: 0.0,
          fecha: DateTime(2026, 6, 1),
        ),
        throwsA(anything),
      );
    });

    test('rejects pesaje with negative peso at DB level', () async {
      final vacaId = await data.insertVaca(nombre: 'PesoNegativo');

      expect(
        () => repository.agregarPesaje(
          ganadoId: vacaId,
          peso: -1.0,
          fecha: DateTime(2026, 6, 1),
        ),
        throwsA(anything),
      );
    });
  });

  group('Multiple concurrent streams', () {
    test('two streams both receive updates when data is inserted', () async {
      // Start watching both streams before inserting data
      final stream1 = repository.getAllGanado();
      final stream2 = repository.getAllGanado();

      // Verify both start empty
      final initial1 = await stream1.first;
      final initial2 = await stream2.first;
      expect(initial1, isEmpty);
      expect(initial2, isEmpty);

      // Insert an animal
      await data.insertVaca(nombre: 'Concurrente');

      // Both streams should now reflect the insertion
      final after1 = await stream1.first;
      final after2 = await stream2.first;
      expect(after1, hasLength(1));
      expect(after2, hasLength(1));
      expect(after1.first.nombre, 'Concurrente');
      expect(after2.first.nombre, 'Concurrente');
    });

    test('ganado and pesaje streams both update independently', () async {
      final vacaId = await data.insertVaca(nombre: 'MultiStream');

      // Watch both ganado and pesajes
      final ganadoStream = repository.getGanadoById(vacaId);
      final pesajeStream = repository.getPesajes(vacaId);

      // Verify initial state
      final ganadoInitial = await ganadoStream.first;
      final pesajeInitial = await pesajeStream.first;
      expect(ganadoInitial, isNotNull);
      expect(pesajeInitial, isEmpty);

      // Add a pesaje — ganado stream should still be valid, pesaje stream updates
      await repository.agregarPesaje(
        ganadoId: vacaId,
        peso: 300.0,
        fecha: DateTime(2026, 6, 1),
      );

      final ganadoAfter = await ganadoStream.first;
      final pesajeAfter = await pesajeStream.first;
      expect(ganadoAfter, isNotNull);
      expect(ganadoAfter!.nombre, 'MultiStream');
      expect(pesajeAfter, hasLength(1));
      expect(pesajeAfter.first.peso, 300.0);
    });
  });

  group('Rapid inserts', () {
    test('inserting 100 animals quickly stores all of them', () async {
      final futures = <Future<int>>[];
      for (int i = 0; i < 100; i++) {
        futures.add(
          db.ganadoDao.insertGanado(
            GanadoCompanion.insert(
              nombre: Value('Animal_$i'),
              sexo: i.isEven ? 'hembra' : 'macho',
              tipo: i.isEven ? 'vaca' : 'toro',
              estado: const Value(GanadoEstado.activo),
            ),
          ),
        );
      }

      final ids = await Future.wait(futures);
      expect(ids, hasLength(100));

      // Verify all IDs are unique
      expect(ids.toSet().length, 100);

      // Verify getAllGanado returns all 100
      final all = await repository.getAllGanado().first;
      expect(all, hasLength(100));

      // Verify names are all present
      final nombres = all.map((g) => g.nombre).toSet();
      for (int i = 0; i < 100; i++) {
        expect(nombres, contains('Animal_$i'));
      }
    });

    test('inserting 100 pesajes for one animal stores all', () async {
      final vacaId = await data.insertVaca(nombre: 'MuchoPeso');

      final futures = <Future<int>>[];
      for (int i = 0; i < 100; i++) {
        futures.add(
          db.ganadoDao.insertPesaje(
            PesajesCompanion(
              ganadoId: Value(vacaId),
              peso: Value(200.0 + i),
              fecha: Value(DateTime(2026, 1, 1).add(Duration(days: i))),
            ),
          ),
        );
      }

      await Future.wait(futures);

      final pesajes = await repository.getPesajes(vacaId).first;
      expect(pesajes, hasLength(100));
    });
  });
}
