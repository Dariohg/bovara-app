import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/ganado/data/ganado_repository_impl.dart';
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

  tearDown(() async => await db.close());

  group('Pesaje E2E', () {
    test('add a single pesaje and verify it appears in getPesajes stream',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Luna');
      final fecha = DateTime(2026, 6, 15);

      await repository.agregarPesaje(
        ganadoId: vacaId,
        peso: 500.0,
        fecha: fecha,
      );

      final pesajes = await repository.getPesajes(vacaId).first;

      expect(pesajes, hasLength(1));
      expect(pesajes.first.ganadoId, vacaId);
      expect(pesajes.first.peso, 500.0);
      expect(pesajes.first.fecha, fecha);
    });

    test(
        'add multiple pesajes with different dates — verify ordering is most recent first',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Estrella');

      final fechaAntigua = DateTime(2026, 1, 10);
      final fechaMedia = DateTime(2026, 4, 20);
      final fechaReciente = DateTime(2026, 8, 5);

      await repository.agregarPesaje(
        ganadoId: vacaId,
        peso: 400.0,
        fecha: fechaAntigua,
      );
      await repository.agregarPesaje(
        ganadoId: vacaId,
        peso: 430.0,
        fecha: fechaReciente,
      );
      await repository.agregarPesaje(
        ganadoId: vacaId,
        peso: 420.0,
        fecha: fechaMedia,
      );

      final pesajes = await repository.getPesajes(vacaId).first;

      expect(pesajes, hasLength(3));
      // Most recent first (desc order by fecha)
      expect(pesajes[0].fecha, fechaReciente);
      expect(pesajes[0].peso, 430.0);
      expect(pesajes[1].fecha, fechaMedia);
      expect(pesajes[1].peso, 420.0);
      expect(pesajes[2].fecha, fechaAntigua);
      expect(pesajes[2].peso, 400.0);
    });

    test('delete a pesaje and verify it is removed from the stream', () async {
      final vacaId = await data.insertVaca(nombre: 'Paloma');

      await repository.agregarPesaje(
        ganadoId: vacaId,
        peso: 350.0,
        fecha: DateTime(2026, 3, 1),
      );
      await repository.agregarPesaje(
        ganadoId: vacaId,
        peso: 370.0,
        fecha: DateTime(2026, 5, 1),
      );

      var pesajes = await repository.getPesajes(vacaId).first;
      expect(pesajes, hasLength(2));

      final idToDelete = pesajes.first.id;
      await repository.eliminarPesaje(idToDelete);

      pesajes = await repository.getPesajes(vacaId).first;
      expect(pesajes, hasLength(1));
      expect(pesajes.first.peso, 350.0);
    });

    test(
        'pesajes for two different animals are properly separated',
        () async {
      final vaca1Id = await data.insertVaca(nombre: 'Mariposa');
      final vaca2Id = await data.insertVaca(nombre: 'Canela');

      await repository.agregarPesaje(
        ganadoId: vaca1Id,
        peso: 480.0,
        fecha: DateTime(2026, 2, 10),
      );
      await repository.agregarPesaje(
        ganadoId: vaca1Id,
        peso: 490.0,
        fecha: DateTime(2026, 5, 10),
      );
      await repository.agregarPesaje(
        ganadoId: vaca2Id,
        peso: 520.0,
        fecha: DateTime(2026, 3, 15),
      );

      final pesajesVaca1 = await repository.getPesajes(vaca1Id).first;
      final pesajesVaca2 = await repository.getPesajes(vaca2Id).first;

      expect(pesajesVaca1, hasLength(2));
      expect(pesajesVaca2, hasLength(1));

      // All pesajes for vaca1 belong to vaca1
      for (final p in pesajesVaca1) {
        expect(p.ganadoId, vaca1Id);
      }
      // The single pesaje for vaca2 belongs to vaca2
      expect(pesajesVaca2.first.ganadoId, vaca2Id);
      expect(pesajesVaca2.first.peso, 520.0);
    });

    test('peso stores decimal values correctly', () async {
      final vacaId = await data.insertVaca(nombre: 'Perla');

      await repository.agregarPesaje(
        ganadoId: vacaId,
        peso: 450.5,
        fecha: DateTime(2026, 7, 1),
      );

      final pesajes = await repository.getPesajes(vacaId).first;

      expect(pesajes, hasLength(1));
      expect(pesajes.first.peso, 450.5);
    });

    test('add pesaje with notas field', () async {
      final vacaId = await data.insertVaca(nombre: 'Diamante');

      await repository.agregarPesaje(
        ganadoId: vacaId,
        peso: 410.0,
        fecha: DateTime(2026, 4, 1),
        notas: 'Pesaje post-destete',
      );

      final pesajes = await repository.getPesajes(vacaId).first;

      expect(pesajes, hasLength(1));
      expect(pesajes.first.peso, 410.0);
      expect(pesajes.first.notas, 'Pesaje post-destete');
    });

    test('getPesajes for an animal with no pesajes returns empty list',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Solitaria');

      final pesajes = await repository.getPesajes(vacaId).first;

      expect(pesajes, isEmpty);
    });
  });
}
