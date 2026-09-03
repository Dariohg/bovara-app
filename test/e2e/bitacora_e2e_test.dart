import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/bitacora/data/bitacora_dao.dart';
import 'package:bovara_multiplatform/features/bitacora/data/bitacora_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/test_db.dart';

void main() {
  late AppDatabase db;
  late BitacoraRepository repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = BitacoraRepository(db.bitacoraDao);
  });

  tearDown(() async => await db.close());

  group('Bitacora E2E', () {
    test('insert a nota and verify it appears in watchAllNotas stream',
        () async {
      final now = DateTime.now();

      await db.bitacoraDao.insertNota(BitacoraCompanion(
        titulo: const Value('Primera nota'),
        contenido: const Value('Contenido de prueba'),
        fechaCreacion: Value(now),
      ));

      final notas = await repository.watchAllNotas().first;

      expect(notas, hasLength(1));
      expect(notas.first.titulo, 'Primera nota');
      expect(notas.first.contenido, 'Contenido de prueba');
    });

    test('insert multiple notas and verify count and ordering (most recent first)',
        () async {
      final oldest = DateTime(2026, 1, 1);
      final middle = DateTime(2026, 6, 15);
      final newest = DateTime(2026, 9, 1);

      await db.bitacoraDao.insertNota(BitacoraCompanion(
        titulo: const Value('Nota antigua'),
        contenido: const Value('Contenido antiguo'),
        fechaCreacion: Value(oldest),
      ));
      await db.bitacoraDao.insertNota(BitacoraCompanion(
        titulo: const Value('Nota intermedia'),
        contenido: const Value('Contenido intermedio'),
        fechaCreacion: Value(middle),
      ));
      await db.bitacoraDao.insertNota(BitacoraCompanion(
        titulo: const Value('Nota reciente'),
        contenido: const Value('Contenido reciente'),
        fechaCreacion: Value(newest),
      ));

      final notas = await repository.watchAllNotas().first;

      expect(notas, hasLength(3));
      expect(notas[0].titulo, 'Nota reciente');
      expect(notas[1].titulo, 'Nota intermedia');
      expect(notas[2].titulo, 'Nota antigua');
    });

    test('update a nota titulo and contenido and verify changes persist',
        () async {
      final now = DateTime.now();

      final id = await db.bitacoraDao.insertNota(BitacoraCompanion(
        titulo: const Value('Titulo original'),
        contenido: const Value('Contenido original'),
        fechaCreacion: Value(now),
      ));

      await db.bitacoraDao.updateNota(BitacoraCompanion(
        id: Value(id),
        titulo: const Value('Titulo actualizado'),
        contenido: const Value('Contenido actualizado'),
        ultimaEdicion: Value(DateTime.now()),
      ));

      final notas = await repository.watchAllNotas().first;

      expect(notas, hasLength(1));
      expect(notas.first.titulo, 'Titulo actualizado');
      expect(notas.first.contenido, 'Contenido actualizado');
    });

    test('delete a nota and verify it is removed from stream', () async {
      final now = DateTime.now();

      final id = await db.bitacoraDao.insertNota(BitacoraCompanion(
        titulo: const Value('Nota a eliminar'),
        contenido: const Value('Se eliminara'),
        fechaCreacion: Value(now),
      ));

      // Verify the nota exists first.
      var notas = await repository.watchAllNotas().first;
      expect(notas, hasLength(1));

      final deletedCount = await db.bitacoraDao.deleteNota(id);
      expect(deletedCount, 1);

      // Verify the nota is gone.
      notas = await repository.watchAllNotas().first;
      expect(notas, isEmpty);
    });

    test('empty database returns empty list from watchAllNotas', () async {
      final notas = await repository.watchAllNotas().first;
      expect(notas, isEmpty);
    });

    test('nota fields are stored correctly (titulo, contenido, fechaCreacion)',
        () async {
      final fechaCreacion = DateTime(2026, 3, 15, 10, 30, 0);

      await db.bitacoraDao.insertNota(BitacoraCompanion(
        titulo: const Value('Registro de vacunacion'),
        contenido: const Value('Se aplico vacuna contra brucella al lote 5'),
        fechaCreacion: Value(fechaCreacion),
      ));

      final notas = await repository.watchAllNotas().first;

      expect(notas, hasLength(1));
      final nota = notas.first;
      expect(nota.titulo, 'Registro de vacunacion');
      expect(nota.contenido, 'Se aplico vacuna contra brucella al lote 5');
      expect(nota.fechaCreacion, fechaCreacion);
      expect(nota.id, isPositive);
      expect(nota.ultimaEdicion, isNotNull);
    });
  });
}
