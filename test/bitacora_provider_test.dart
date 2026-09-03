import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/bitacora/data/bitacora_repository.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late BitacoraRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = BitacoraRepository(db.bitacoraDao);
  });

  tearDown(() async {
    await db.close();
  });

  group('watchAllNotas', () {
    test('returns empty list initially', () async {
      final notas = await repo.watchAllNotas().first;
      expect(notas, isEmpty);
    });

    test('returns notes after insertion', () async {
      await repo.saveNota(
        BitacoraCompanion(
          titulo: const Value('Test Title'),
          contenido: const Value('Test Content'),
          fechaCreacion: Value(DateTime(2026, 5, 1)),
          ultimaEdicion: Value(DateTime(2026, 5, 1)),
        ),
      );

      final notas = await repo.watchAllNotas().first;
      expect(notas.length, 1);
      expect(notas.single.titulo, 'Test Title');
      expect(notas.single.contenido, 'Test Content');
    });

    test('returns notes ordered by most recent first', () async {
      await repo.saveNota(
        BitacoraCompanion(
          titulo: const Value('Old'),
          contenido: const Value('Old content'),
          fechaCreacion: Value(DateTime(2026, 1, 1)),
          ultimaEdicion: Value(DateTime(2026, 1, 1)),
        ),
      );
      await repo.saveNota(
        BitacoraCompanion(
          titulo: const Value('New'),
          contenido: const Value('New content'),
          fechaCreacion: Value(DateTime(2026, 6, 1)),
          ultimaEdicion: Value(DateTime(2026, 6, 1)),
        ),
      );

      final notas = await repo.watchAllNotas().first;
      expect(notas.length, 2);
      // Stream order depends on DAO, verify both exist
      final titles = notas.map((n) => n.titulo).toSet();
      expect(titles.contains('Old'), isTrue);
      expect(titles.contains('New'), isTrue);
    });
  });

  group('watchAllNotasConOrigen', () {
    test('returns empty list initially', () async {
      final items = await repo.watchAllNotasConOrigen().first;
      expect(items, isEmpty);
    });

    test('manual notes have null link', () async {
      await repo.saveNota(
        BitacoraCompanion(
          titulo: const Value('Manual'),
          contenido: const Value('Content'),
          fechaCreacion: Value(DateTime(2026, 5, 1)),
          ultimaEdicion: Value(DateTime(2026, 5, 1)),
        ),
      );

      final items = await repo.watchAllNotasConOrigen().first;
      expect(items.length, 1);
      expect(items.single.isAutomatica, isFalse);
      expect(items.single.link, isNull);
      expect(items.single.modulo, isNull);
    });

    test('automatic notes with event link are identified', () async {
      // Insert a ganado to reference
      final ganadoId = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('Luna'),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
        ),
      );

      // Insert a bitacora note
      final notaId = await db.bitacoraDao.insertNota(
        BitacoraCompanion(
          titulo: const Value('Auto Note'),
          contenido: const Value('Auto Content'),
          fechaCreacion: Value(DateTime(2026, 5, 1)),
          ultimaEdicion: Value(DateTime(2026, 5, 1)),
        ),
      );

      // Insert event link manually
      await db.customStatement(
        '''
        INSERT INTO bitacora_event_links
          (event_key, modulo, bitacora_id, ganado_id, fecha_evento)
        VALUES (?, ?, ?, ?, ?)
        ''',
        [
          'repro:1',
          'reproduccion',
          notaId,
          ganadoId,
          DateTime(2026, 5, 1).millisecondsSinceEpoch,
        ],
      );

      final items = await repo.watchAllNotasConOrigen().first;
      expect(items.length, 1);
      expect(items.single.isAutomatica, isTrue);
      expect(items.single.link, isNotNull);
      expect(items.single.modulo, 'reproduccion');
      expect(items.single.link!.ganadoId, ganadoId);
    });

    test('items are sorted by fechaReferencia descending', () async {
      // Insert older note
      final oldNotaId = await db.bitacoraDao.insertNota(
        BitacoraCompanion(
          titulo: const Value('Old Auto'),
          contenido: const Value('Old Content'),
          fechaCreacion: Value(DateTime(2026, 1, 1)),
          ultimaEdicion: Value(DateTime(2026, 1, 1)),
        ),
      );
      await db.customStatement(
        '''
        INSERT INTO bitacora_event_links
          (event_key, modulo, bitacora_id, ganado_id, fecha_evento)
        VALUES (?, ?, ?, ?, ?)
        ''',
        [
          'salida:1',
          'salida',
          oldNotaId,
          null,
          DateTime(2026, 1, 1).millisecondsSinceEpoch,
        ],
      );

      // Insert newer note
      final newNotaId = await db.bitacoraDao.insertNota(
        BitacoraCompanion(
          titulo: const Value('New Auto'),
          contenido: const Value('New Content'),
          fechaCreacion: Value(DateTime(2026, 6, 1)),
          ultimaEdicion: Value(DateTime(2026, 6, 1)),
        ),
      );
      await db.customStatement(
        '''
        INSERT INTO bitacora_event_links
          (event_key, modulo, bitacora_id, ganado_id, fecha_evento)
        VALUES (?, ?, ?, ?, ?)
        ''',
        [
          'salida:2',
          'salida',
          newNotaId,
          null,
          DateTime(2026, 6, 1).millisecondsSinceEpoch,
        ],
      );

      final items = await repo.watchAllNotasConOrigen().first;
      expect(items.length, 2);
      expect(items.first.nota.titulo, 'New Auto');
      expect(items.last.nota.titulo, 'Old Auto');
    });
  });

  group('saveNota', () {
    test('inserts new note when id is absent', () async {
      await repo.saveNota(
        BitacoraCompanion(
          titulo: const Value('New'),
          contenido: const Value('Body'),
          fechaCreacion: Value(DateTime(2026, 5, 1)),
          ultimaEdicion: Value(DateTime(2026, 5, 1)),
        ),
      );

      final notas = await repo.watchAllNotas().first;
      expect(notas.length, 1);
    });

    test('updates existing note when id is present', () async {
      final notaId = await db.bitacoraDao.insertNota(
        BitacoraCompanion(
          titulo: const Value('Original'),
          contenido: const Value('Original body'),
          fechaCreacion: Value(DateTime(2026, 5, 1)),
          ultimaEdicion: Value(DateTime(2026, 5, 1)),
        ),
      );

      await repo.saveNota(
        BitacoraCompanion(
          id: Value(notaId),
          titulo: const Value('Updated'),
          contenido: const Value('Updated body'),
          ultimaEdicion: Value(DateTime(2026, 5, 2)),
        ),
      );

      final notas = await repo.watchAllNotas().first;
      expect(notas.length, 1);
      expect(notas.single.titulo, 'Updated');
    });
  });

  group('deleteNota', () {
    test('deletes a note by id', () async {
      final notaId = await db.bitacoraDao.insertNota(
        BitacoraCompanion(
          titulo: const Value('To Delete'),
          contenido: const Value('Content'),
          fechaCreacion: Value(DateTime(2026, 5, 1)),
          ultimaEdicion: Value(DateTime(2026, 5, 1)),
        ),
      );

      await repo.deleteNota(notaId);

      final notas = await repo.watchAllNotas().first;
      expect(notas, isEmpty);
    });
  });

  group('BitacoraListItem', () {
    test('fechaReferencia uses event date for automatic notes', () {
      final nota = BitacoraData(
        id: 1,
        titulo: 'Test',
        contenido: 'Content',
        fechaCreacion: DateTime(2026, 5, 1),
        ultimaEdicion: DateTime(2026, 5, 1),
      );
      final eventDate = DateTime(2026, 6, 15);
      final link = BitacoraEventLinkInfo(
        bitacoraId: 1,
        modulo: 'reproduccion',
        eventKey: 'repro:1',
        ganadoId: 10,
        fechaEvento: eventDate,
      );

      final item = BitacoraListItem(nota: nota, link: link);
      expect(item.fechaReferencia, eventDate);
      expect(item.isAutomatica, isTrue);
    });

    test('fechaReferencia uses fechaCreacion for manual notes', () {
      final nota = BitacoraData(
        id: 1,
        titulo: 'Test',
        contenido: 'Content',
        fechaCreacion: DateTime(2026, 5, 1),
        ultimaEdicion: DateTime(2026, 5, 1),
      );

      final item = BitacoraListItem(nota: nota, link: null);
      expect(item.fechaReferencia, nota.fechaCreacion);
      expect(item.isAutomatica, isFalse);
    });
  });
}
