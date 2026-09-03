import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/core/services/image_service.dart';
import 'package:bovara_multiplatform/features/ganado/data/ganado_repository_impl.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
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

  group('Create', () {
    test('creates a new animal and stores all fields', () async {
      final fechaNac = DateTime(2022, 3, 15);

      await repository.saveGanado(
        sexo: 'hembra',
        tipo: 'vaca',
        nombre: 'Luna',
        numeroArete: 'A001',
        color: 'pinto',
        raza: 'Holstein',
        fechaNacimiento: fechaNac,
        notas: 'Primera vaca registrada',
        areteBoton: true,
        areteBandera: false,
      );

      final all = await repository.getAllGanado().first;
      expect(all, hasLength(1));

      final animal = all.first;
      expect(animal.nombre, 'Luna');
      expect(animal.numeroArete, 'A001');
      expect(animal.sexo, 'hembra');
      expect(animal.tipo, 'vaca');
      expect(animal.color, 'pinto');
      expect(animal.raza, 'Holstein');
      expect(animal.fechaNacimiento, fechaNac);
      expect(animal.estado, GanadoEstado.activo);
      expect(animal.notas, 'Primera vaca registrada');
      expect(animal.areteBoton, true);
      expect(animal.areteBandera, false);
    });
  });

  group('Read', () {
    test('reads an animal by ID', () async {
      final id = await data.insertVaca(nombre: 'Estrella', arete: 'B002');

      final animal = await repository.getGanadoById(id).first;

      expect(animal, isNotNull);
      expect(animal!.id, id);
      expect(animal.nombre, 'Estrella');
      expect(animal.numeroArete, 'B002');
    });

    test('reads an animal by arete', () async {
      await data.insertVaca(nombre: 'Paloma', arete: 'C003');

      final animal = await repository.getGanadoByArete('C003');

      expect(animal, isNotNull);
      expect(animal!.nombre, 'Paloma');
      expect(animal.numeroArete, 'C003');
    });

    test('returns null for non-existent ID', () async {
      final animal = await repository.getGanadoById(9999).first;
      expect(animal, isNull);
    });

    test('returns null for non-existent arete', () async {
      final animal = await repository.getGanadoByArete('ZZZZ');
      expect(animal, isNull);
    });
  });

  group('Update', () {
    test('updates an animal name and persists the change', () async {
      final id = await data.insertVaca(nombre: 'Nube', arete: 'D004');

      await repository.saveGanado(
        id: id,
        sexo: 'hembra',
        tipo: 'vaca',
        nombre: 'Nube Dorada',
        numeroArete: 'D004',
      );

      final updated = await repository.getGanadoById(id).first;
      expect(updated, isNotNull);
      expect(updated!.nombre, 'Nube Dorada');
    });

    test('updates notas', () async {
      final id = await data.insertVaca(nombre: 'Rocio');

      await repository.updateNotas(id, 'Necesita revision veterinaria');

      final updated = await repository.getGanadoById(id).first;
      expect(updated, isNotNull);
      expect(updated!.notas, 'Necesita revision veterinaria');
    });
  });

  group('Delete', () {
    test('deletes an animal and it no longer appears in the stream', () async {
      final id = await data.insertVaca(nombre: 'Borrar');

      final beforeDelete = await repository.getAllGanado().first;
      expect(beforeDelete, hasLength(1));

      await repository.deleteGanado(id);

      final afterDelete = await repository.getAllGanado().first;
      expect(afterDelete, isEmpty);

      final byId = await repository.getGanadoById(id).first;
      expect(byId, isNull);
    });
  });

  group('Photos', () {
    test('adds a photo and it appears in getFotos stream', () async {
      final id = await data.insertVaca(nombre: 'Fotogenica');

      await repository.addFoto(id, '/fake/path/photo1.jpg');

      final fotos = await repository.getFotos(id).first;
      expect(fotos, hasLength(1));
      expect(fotos.first.fotoPath, '/fake/path/photo1.jpg');
      expect(fotos.first.ganadoId, id);
    });

    test('deletes a photo from gallery', () async {
      final id = await data.insertVaca(nombre: 'SinFoto');

      await repository.addFoto(id, '/fake/path/photo_a.jpg');
      await repository.addFoto(id, '/fake/path/photo_b.jpg');

      final before = await repository.getFotos(id).first;
      expect(before, hasLength(2));

      final fotoToDelete = before.last;
      await repository.deleteFotoGaleria(fotoToDelete.id);

      final after = await repository.getFotos(id).first;
      expect(after, hasLength(1));
    });
  });

  group('Exit events (Salida)', () {
    test('registers a venta and estado changes to vendido', () async {
      final id = await data.insertVaca(nombre: 'Vendida');

      await repository.registrarSalida(
        ganadoId: id,
        tipoEvento: SalidaTipoEvento.venta,
        fechaEvento: DateTime(2026, 6, 1),
        tipoVenta: 'bulto',
        precioTotal: 15000,
        comprador: 'Juan Perez',
      );

      final animal = await repository.getGanadoById(id).first;
      expect(animal, isNotNull);
      expect(animal!.estado, GanadoEstado.vendido);

      final evento = await repository.getEventoSalida(id).first;
      expect(evento, isNotNull);
      expect(evento!.tipoEvento, SalidaTipoEvento.venta);
      expect(evento.precioTotal, 15000);
      expect(evento.comprador, 'Juan Perez');
    });

    test('registers a muerte and estado changes to muerto with causaMuerte stored', () async {
      final id = await data.insertVaca(nombre: 'Fallecida');

      await repository.registrarSalida(
        ganadoId: id,
        tipoEvento: SalidaTipoEvento.muerte,
        fechaEvento: DateTime(2026, 7, 10),
        causaMuerte: 'enfermedad',
        observaciones: 'Causa respiratoria',
      );

      final animal = await repository.getGanadoById(id).first;
      expect(animal, isNotNull);
      expect(animal!.estado, GanadoEstado.muerto);

      final evento = await repository.getEventoSalida(id).first;
      expect(evento, isNotNull);
      expect(evento!.tipoEvento, SalidaTipoEvento.muerte);
      expect(evento.causaMuerte, 'enfermedad');
      expect(evento.observaciones, 'Causa respiratoria');
    });
  });

  group('Promote becerra', () {
    test('promoverSiBecerra does not change tipo when madre is already vaca', () async {
      final madreId = await data.insertVaca(nombre: 'MadreVaca');
      await data.insertCria(sexo: 'hembra', nombre: 'Cria1', madreId: madreId);

      await repository.promoverSiBecerra(madreId);

      final madre = await repository.getGanadoById(madreId).first;
      expect(madre, isNotNull);
      expect(madre!.tipo, 'vaca');
    });

    test('promoverSiBecerra promotes becerra madre to vaca', () async {
      final becerraMadreId = await data.insertCria(
        sexo: 'hembra',
        nombre: 'MadreBecerra',
      );

      final madre = await repository.getGanadoById(becerraMadreId).first;
      expect(madre!.tipo, 'becerra');

      await repository.promoverSiBecerra(becerraMadreId);

      final promoted = await repository.getGanadoById(becerraMadreId).first;
      expect(promoted, isNotNull);
      expect(promoted!.tipo, 'vaca');
    });
  });

  group('Search', () {
    test('searchGanado finds animals by name or arete', () async {
      await data.insertVaca(nombre: 'Luna Azul', arete: 'X100');
      await data.insertVaca(nombre: 'Estrella', arete: 'X200');
      await data.insertToro(nombre: 'Trueno', arete: 'X300');

      final byName = await repository.searchGanado('Luna').first;
      expect(byName, hasLength(1));
      expect(byName.first.nombre, 'Luna Azul');

      final byArete = await repository.searchGanado('X200').first;
      expect(byArete, hasLength(1));
      expect(byArete.first.nombre, 'Estrella');

      final byPartial = await repository.searchGanado('X').first;
      expect(byPartial, hasLength(3));

      final noResults = await repository.searchGanado('NoExiste').first;
      expect(noResults, isEmpty);
    });
  });

  group('List all', () {
    test('getAllGanado returns all created animals', () async {
      await data.insertVaca(nombre: 'Vaca1');
      await data.insertVaca(nombre: 'Vaca2');
      await data.insertToro(nombre: 'Toro1');
      await data.insertCria(sexo: 'macho', nombre: 'Becerro1');

      final all = await repository.getAllGanado().first;
      expect(all, hasLength(4));

      final nombres = all.map((g) => g.nombre).toSet();
      expect(nombres, containsAll(['Vaca1', 'Vaca2', 'Toro1', 'Becerro1']));
    });
  });

  group('Parent assignment', () {
    test('actualizarPadres updates madreId and padreId', () async {
      final madreId = await data.insertVaca(nombre: 'Madre');
      final padreId = await data.insertToro(nombre: 'Padre');
      final criaId = await data.insertCria(sexo: 'hembra', nombre: 'Cria');

      final before = await repository.getGanadoById(criaId).first;
      expect(before!.madreId, isNull);
      expect(before.padreId, isNull);

      await repository.actualizarPadres(
        childId: criaId,
        madreId: madreId,
        padreId: padreId,
      );

      final after = await repository.getGanadoById(criaId).first;
      expect(after, isNotNull);
      expect(after!.madreId, madreId);
      expect(after.padreId, padreId);
    });
  });
}
