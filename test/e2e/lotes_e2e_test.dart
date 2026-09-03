import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/lotes/data/lotes_dao.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_db.dart';
import 'helpers/test_data.dart';

void main() {
  late AppDatabase db;
  late LotesDao dao;
  late TestData data;

  setUp(() {
    db = createTestDb();
    dao = db.lotesDao;
    data = TestData(db);
  });

  tearDown(() async => await db.close());

  // ── Potreros ──────────────────────────────────────────────────────────────

  group('Potreros', () {
    test('insert a potrero and verify it appears in watchAllPotreros',
        () async {
      final potreroId = await dao.insertPotrero(PotrerosCompanion(
        nombre: Value('Potrero Norte'),
        tipo: Value('potrero'),
        superficie: Value(5.0),
        capacidad: Value(20),
      ));

      expect(potreroId, greaterThan(0));

      final potreros = await dao.watchAllPotreros().first;
      expect(potreros, hasLength(1));
      expect(potreros.first.nombre, 'Potrero Norte');
      expect(potreros.first.tipo, 'potrero');
      expect(potreros.first.superficie, 5.0);
      expect(potreros.first.capacidad, 20);
    });

    test('get potrero by ID', () async {
      final potreroId = await dao.insertPotrero(PotrerosCompanion(
        nombre: Value('Potrero Sur'),
        tipo: Value('corral'),
        superficie: Value(3.5),
        capacidad: Value(15),
        notas: Value('Cerca del rio'),
      ));

      final potrero = await dao.getPotreroById(potreroId);

      expect(potrero, isNotNull);
      expect(potrero!.id, potreroId);
      expect(potrero.nombre, 'Potrero Sur');
      expect(potrero.tipo, 'corral');
      expect(potrero.superficie, 3.5);
      expect(potrero.capacidad, 15);
      expect(potrero.notas, 'Cerca del rio');
    });

    test('delete a potrero and verify removal', () async {
      final potreroId = await dao.insertPotrero(PotrerosCompanion(
        nombre: Value('Potrero Temporal'),
        tipo: Value('potrero'),
      ));

      final before = await dao.getAllPotreros();
      expect(before, hasLength(1));

      final deletedCount = await dao.deletePotrero(potreroId);
      expect(deletedCount, 1);

      final after = await dao.getAllPotreros();
      expect(after, isEmpty);

      final byId = await dao.getPotreroById(potreroId);
      expect(byId, isNull);
    });

    test('watchAllPotreros returns sorted by nombre', () async {
      await dao.insertPotrero(PotrerosCompanion(
        nombre: Value('Zacatal'),
        tipo: Value('potrero'),
      ));
      await dao.insertPotrero(PotrerosCompanion(
        nombre: Value('Arroyo'),
        tipo: Value('potrero'),
      ));
      await dao.insertPotrero(PotrerosCompanion(
        nombre: Value('Mirador'),
        tipo: Value('corral'),
      ));

      final potreros = await dao.watchAllPotreros().first;

      expect(potreros, hasLength(3));
      expect(potreros[0].nombre, 'Arroyo');
      expect(potreros[1].nombre, 'Mirador');
      expect(potreros[2].nombre, 'Zacatal');
    });
  });

  // ── Lotes ─────────────────────────────────────────────────────────────────

  group('Lotes', () {
    test('insert a lote linked to a potrero', () async {
      final potreroId = await dao.insertPotrero(PotrerosCompanion(
        nombre: Value('Potrero Principal'),
        tipo: Value('potrero'),
      ));

      final loteId = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote Engorda'),
        potreroId: Value(potreroId),
        proposito: Value('engorda'),
        color: Value('FF4CAF50'),
      ));

      expect(loteId, greaterThan(0));

      final lotes = await dao.getAllLotes();
      expect(lotes, hasLength(1));
      expect(lotes.first.nombre, 'Lote Engorda');
      expect(lotes.first.potreroId, potreroId);
      expect(lotes.first.proposito, 'engorda');
    });

    test('get lote by ID with correct fields', () async {
      final potreroId = await dao.insertPotrero(PotrerosCompanion(
        nombre: Value('Potrero Este'),
        tipo: Value('establo'),
      ));

      final loteId = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote Ordena'),
        potreroId: Value(potreroId),
        proposito: Value('ordena'),
        color: Value('FFFF9800'),
        notas: Value('Vacas en produccion'),
      ));

      final lote = await dao.getLoteById(loteId);

      expect(lote, isNotNull);
      expect(lote!.id, loteId);
      expect(lote.nombre, 'Lote Ordena');
      expect(lote.potreroId, potreroId);
      expect(lote.proposito, 'ordena');
      expect(lote.color, 'FFFF9800');
      expect(lote.notas, 'Vacas en produccion');
    });

    test('delete a lote and verify removal', () async {
      final loteId = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote Temporal'),
        proposito: Value('cuarentena'),
      ));

      final before = await dao.getAllLotes();
      expect(before, hasLength(1));

      final deletedCount = await dao.deleteLote(loteId);
      expect(deletedCount, 1);

      final after = await dao.getAllLotes();
      expect(after, isEmpty);

      final byId = await dao.getLoteById(loteId);
      expect(byId, isNull);
    });

    test('watchLotesByPotrero returns only lotes for that potrero', () async {
      final potreroA = await dao.insertPotrero(PotrerosCompanion(
        nombre: Value('Potrero A'),
        tipo: Value('potrero'),
      ));
      final potreroB = await dao.insertPotrero(PotrerosCompanion(
        nombre: Value('Potrero B'),
        tipo: Value('potrero'),
      ));

      await dao.insertLote(LotesCompanion(
        nombre: Value('Lote A1'),
        potreroId: Value(potreroA),
        proposito: Value('engorda'),
      ));
      await dao.insertLote(LotesCompanion(
        nombre: Value('Lote A2'),
        potreroId: Value(potreroA),
        proposito: Value('cria'),
      ));
      await dao.insertLote(LotesCompanion(
        nombre: Value('Lote B1'),
        potreroId: Value(potreroB),
        proposito: Value('ordena'),
      ));

      final lotesA = await dao.watchLotesByPotrero(potreroA).first;
      final lotesB = await dao.watchLotesByPotrero(potreroB).first;

      expect(lotesA, hasLength(2));
      expect(lotesB, hasLength(1));

      for (final lote in lotesA) {
        expect(lote.potreroId, potreroA);
      }
      expect(lotesB.first.potreroId, potreroB);
      expect(lotesB.first.nombre, 'Lote B1');
    });
  });

  // ── Animal assignments ────────────────────────────────────────────────────

  group('Animal assignments', () {
    test('assign an animal to a lote and verify with watchAnimalesByLote',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Luna');
      final loteId = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote Engorda'),
        proposito: Value('engorda'),
      ));

      await dao.assignAnimalToLote(vacaId, loteId);

      final animales = await dao.watchAnimalesByLote(loteId).first;
      expect(animales, hasLength(1));
      expect(animales.first.id, vacaId);
      expect(animales.first.nombre, 'Luna');
    });

    test('assign multiple animals to a lote and verify count', () async {
      final vaca1 = await data.insertVaca(nombre: 'Estrella');
      final vaca2 = await data.insertVaca(nombre: 'Paloma');
      final toro = await data.insertToro(nombre: 'Bravo');

      final loteId = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote Grande'),
        proposito: Value('engorda'),
      ));

      await dao.assignAnimalsToLote([vaca1, vaca2, toro], loteId);

      final animales = await dao.getAnimalesByLote(loteId);
      expect(animales, hasLength(3));

      final count = await dao.countAnimalesInLote(loteId);
      expect(count, 3);
    });

    test('remove an animal from a lote and verify it is no longer listed',
        () async {
      final vaca1 = await data.insertVaca(nombre: 'Canela');
      final vaca2 = await data.insertVaca(nombre: 'Mora');

      final loteId = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote Mixto'),
        proposito: Value('otro'),
      ));

      await dao.assignAnimalToLote(vaca1, loteId);
      await dao.assignAnimalToLote(vaca2, loteId);

      final before = await dao.getAnimalesByLote(loteId);
      expect(before, hasLength(2));

      final removed = await dao.removeAnimalFromLote(vaca1, loteId);
      expect(removed, 1);

      final after = await dao.getAnimalesByLote(loteId);
      expect(after, hasLength(1));
      expect(after.first.id, vaca2);
    });

    test('remove all animals from a lote', () async {
      final vaca1 = await data.insertVaca(nombre: 'Diamante');
      final vaca2 = await data.insertVaca(nombre: 'Perla');
      final vaca3 = await data.insertVaca(nombre: 'Rubi');

      final loteId = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote Limpieza'),
        proposito: Value('cuarentena'),
      ));

      await dao.assignAnimalsToLote([vaca1, vaca2, vaca3], loteId);

      final before = await dao.countAnimalesInLote(loteId);
      expect(before, 3);

      final removedCount = await dao.removeAllAnimalsFromLote(loteId);
      expect(removedCount, 3);

      final after = await dao.countAnimalesInLote(loteId);
      expect(after, 0);

      final animales = await dao.getAnimalesByLote(loteId);
      expect(animales, isEmpty);
    });

    test('isAnimalInLote returns true/false correctly', () async {
      final vacaId = await data.insertVaca(nombre: 'Fortuna');
      final loteId = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote Check'),
        proposito: Value('engorda'),
      ));

      final beforeAssign = await dao.isAnimalInLote(vacaId, loteId);
      expect(beforeAssign, isFalse);

      await dao.assignAnimalToLote(vacaId, loteId);

      final afterAssign = await dao.isAnimalInLote(vacaId, loteId);
      expect(afterAssign, isTrue);

      await dao.removeAnimalFromLote(vacaId, loteId);

      final afterRemove = await dao.isAnimalInLote(vacaId, loteId);
      expect(afterRemove, isFalse);
    });

    test('watchLotesByAnimal returns lotes the animal belongs to', () async {
      final vacaId = await data.insertVaca(nombre: 'Mariposa');

      final lote1 = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote Ordena'),
        proposito: Value('ordena'),
      ));
      final lote2 = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote Engorda'),
        proposito: Value('engorda'),
      ));

      await dao.assignAnimalToLote(vacaId, lote1);
      await dao.assignAnimalToLote(vacaId, lote2);

      final lotes = await dao.watchLotesByAnimal(vacaId).first;
      expect(lotes, hasLength(2));

      final loteIds = lotes.map((l) => l.id).toSet();
      expect(loteIds, containsAll([lote1, lote2]));
    });

    test('an animal can belong to multiple lotes', () async {
      final toroId = await data.insertToro(nombre: 'Trueno');

      final loteA = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote A'),
        proposito: Value('engorda'),
      ));
      final loteB = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote B'),
        proposito: Value('cria'),
      ));
      final loteC = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote C'),
        proposito: Value('cuarentena'),
      ));

      await dao.assignAnimalToLote(toroId, loteA);
      await dao.assignAnimalToLote(toroId, loteB);
      await dao.assignAnimalToLote(toroId, loteC);

      final lotes = await dao.watchLotesByAnimal(toroId).first;
      expect(lotes, hasLength(3));

      final loteIds = lotes.map((l) => l.id).toSet();
      expect(loteIds, containsAll([loteA, loteB, loteC]));

      // Each lote should see the animal
      for (final loteId in [loteA, loteB, loteC]) {
        final inLote = await dao.isAnimalInLote(toroId, loteId);
        expect(inLote, isTrue);
      }
    });

    test('countAnimalesInLote returns correct count', () async {
      final loteId = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote Conteo'),
        proposito: Value('engorda'),
      ));

      // Empty lote should return 0
      final emptyCount = await dao.countAnimalesInLote(loteId);
      expect(emptyCount, 0);

      final vaca1 = await data.insertVaca(nombre: 'A');
      final vaca2 = await data.insertVaca(nombre: 'B');

      await dao.assignAnimalToLote(vaca1, loteId);
      final oneCount = await dao.countAnimalesInLote(loteId);
      expect(oneCount, 1);

      await dao.assignAnimalToLote(vaca2, loteId);
      final twoCount = await dao.countAnimalesInLote(loteId);
      expect(twoCount, 2);
    });

    test('countAnimalesPerLote returns map of all lote counts', () async {
      final lote1 = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote Uno'),
        proposito: Value('engorda'),
      ));
      final lote2 = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote Dos'),
        proposito: Value('ordena'),
      ));
      final lote3 = await dao.insertLote(LotesCompanion(
        nombre: Value('Lote Vacio'),
        proposito: Value('otro'),
      ));

      final vaca1 = await data.insertVaca(nombre: 'V1');
      final vaca2 = await data.insertVaca(nombre: 'V2');
      final vaca3 = await data.insertVaca(nombre: 'V3');
      final toro1 = await data.insertToro(nombre: 'T1');

      // Lote 1: 3 animals
      await dao.assignAnimalsToLote([vaca1, vaca2, vaca3], lote1);
      // Lote 2: 1 animal
      await dao.assignAnimalToLote(toro1, lote2);
      // Lote 3: empty (no assignments)

      final counts = await dao.countAnimalesPerLote();

      expect(counts[lote1], 3);
      expect(counts[lote2], 1);
      // Empty lote won't appear in the map (no rows in GROUP BY)
      expect(counts[lote3], isNull);
    });
  });
}
