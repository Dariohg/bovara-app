import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/bitacora/data/auto_bitacora_logger.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late AutoBitacoraLogger logger;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    logger = AutoBitacoraLogger(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> crearAnimal({String? nombre, String? arete}) {
    return db.ganadoDao.insertGanado(
      GanadoCompanion.insert(
        nombre: Value(nombre),
        numeroArete: Value(arete),
        sexo: 'hembra',
        tipo: 'vaca',
        estado: const Value(GanadoEstado.activo),
      ),
    );
  }

  group('logVacunacionLote _displayTipoSalud mapping', () {
    test('vacuna maps to Vacunacion', () async {
      final id1 = await crearAnimal(nombre: 'Luna');

      await logger.logVacunacionLote(
        eventoIds: [1],
        ganadoIds: [id1],
        fechaEvento: DateTime(2026, 5, 1),
        tipo: 'vacuna',
        producto: 'Clostridial',
        loteId: 'L-001',
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.length, 1);
      expect(notas.single.titulo, 'Vacunación por lote registrada');
    });

    test('desparasitacion maps to Desparasitacion', () async {
      final id1 = await crearAnimal(nombre: 'Luna');

      await logger.logVacunacionLote(
        eventoIds: [1],
        ganadoIds: [id1],
        fechaEvento: DateTime(2026, 5, 1),
        tipo: 'desparasitacion',
        producto: 'Ivermectina',
        loteId: 'L-002',
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.single.titulo, 'Desparasitación por lote registrada');
    });

    test('desparasitación (with accent) maps to Desparasitacion', () async {
      final id1 = await crearAnimal(nombre: 'Luna');

      await logger.logVacunacionLote(
        eventoIds: [1],
        ganadoIds: [id1],
        fechaEvento: DateTime(2026, 5, 1),
        tipo: 'desparasitación',
        producto: 'Ivermectina',
        loteId: 'L-003',
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.single.titulo, 'Desparasitación por lote registrada');
    });

    test('vitamina maps to Vitamina', () async {
      final id1 = await crearAnimal(nombre: 'Luna');

      await logger.logVacunacionLote(
        eventoIds: [1],
        ganadoIds: [id1],
        fechaEvento: DateTime(2026, 5, 1),
        tipo: 'vitamina',
        producto: 'AD3E',
        loteId: 'L-004',
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.single.titulo, 'Vitamina por lote registrada');
    });

    test('unknown tipo is capitalized', () async {
      final id1 = await crearAnimal(nombre: 'Luna');

      await logger.logVacunacionLote(
        eventoIds: [1],
        ganadoIds: [id1],
        fechaEvento: DateTime(2026, 5, 1),
        tipo: 'antibiotico',
        producto: 'Penicilina',
        loteId: 'L-005',
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.single.titulo, 'Antibiotico por lote registrada');
    });
  });

  group('logVacunacionLote content', () {
    test('includes animal count, product and date', () async {
      final id1 = await crearAnimal(nombre: 'Luna');
      final id2 = await crearAnimal(nombre: 'Brisa');

      await logger.logVacunacionLote(
        eventoIds: [1, 2],
        ganadoIds: [id1, id2],
        fechaEvento: DateTime(2026, 5, 11),
        tipo: 'vacuna',
        producto: 'Clostridial',
        loteId: 'L-010',
        dosis: '5 ml',
        observaciones: 'Test observacion',
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.single.contenido, contains('Aplicados: 2 animales'));
      expect(notas.single.contenido, contains('Clostridial'));
      expect(notas.single.contenido, contains('Dosis: 5 ml'));
      expect(notas.single.contenido, contains('Observaciones: Test observacion'));
    });

    test('shows added and pending animals from alerts', () async {
      final id1 = await crearAnimal(nombre: 'Luna');
      final id2 = await crearAnimal(nombre: 'Brisa');
      final id3 = await crearAnimal(nombre: 'Duna');

      await logger.logVacunacionLote(
        eventoIds: [1, 2],
        ganadoIds: [id1, id3],
        fechaEvento: DateTime(2026, 5, 12),
        tipo: 'vacuna',
        producto: 'Brucelosis',
        loteId: 'L-011',
        ganadoIdsPendientesOriginales: [id1, id2],
        registradoDesdeAlertaHome: true,
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.single.contenido, contains('Origen: Alerta de inicio'));
      expect(notas.single.contenido, contains('Agregados al lote'));
      expect(notas.single.contenido, contains('Pendientes no aplicados'));
    });

    test('does not log when eventoIds is empty', () async {
      await crearAnimal(nombre: 'Luna');

      await logger.logVacunacionLote(
        eventoIds: [],
        ganadoIds: [],
        fechaEvento: DateTime(2026, 5, 1),
        tipo: 'vacuna',
        producto: 'Clostridial',
        loteId: 'L-012',
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas, isEmpty);
    });
  });

  group('logSalida', () {
    test('venta generates correct title and includes sale details', () async {
      final id1 = await crearAnimal(nombre: 'Perla');

      await logger.logSalida(
        eventoSalidaId: 1,
        ganadoId: id1,
        tipoEvento: 'venta',
        fechaEvento: DateTime(2026, 5, 12),
        tipoVenta: 'bulto',
        precioTotal: 15000,
        comprador: 'Juan',
        observaciones: 'Salida de prueba',
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.length, 1);
      expect(notas.single.titulo, 'Salida por venta registrada');
      expect(notas.single.contenido, contains('Comprador: Juan'));
      expect(notas.single.contenido, contains('Monto: 15000.00'));
      expect(notas.single.contenido, contains('Tipo de venta: bulto'));
      expect(notas.single.contenido, contains('Observaciones: Salida de prueba'));
    });

    test('muerte generates correct title and includes cause', () async {
      final id1 = await crearAnimal(nombre: 'Luna');

      await logger.logSalida(
        eventoSalidaId: 2,
        ganadoId: id1,
        tipoEvento: 'muerte',
        fechaEvento: DateTime(2026, 5, 15),
        causaMuerte: 'Enfermedad respiratoria',
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.length, 1);
      expect(notas.single.titulo, 'Salida por muerte registrada');
      expect(
        notas.single.contenido,
        contains('Causa: Enfermedad respiratoria'),
      );
    });

    test('muerte without cause does not include Causa line', () async {
      final id1 = await crearAnimal(nombre: 'Luna');

      await logger.logSalida(
        eventoSalidaId: 3,
        ganadoId: id1,
        tipoEvento: 'muerte',
        fechaEvento: DateTime(2026, 5, 15),
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.single.contenido, isNot(contains('Causa:')));
    });

    test('venta without optional fields only shows required info', () async {
      final id1 = await crearAnimal(nombre: 'Brisa');

      await logger.logSalida(
        eventoSalidaId: 4,
        ganadoId: id1,
        tipoEvento: 'venta',
        fechaEvento: DateTime(2026, 5, 20),
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.single.titulo, 'Salida por venta registrada');
      expect(notas.single.contenido, isNot(contains('Comprador:')));
      expect(notas.single.contenido, isNot(contains('Monto:')));
    });
  });

  group('logReproduccionResultado', () {
    test('parto creates bitacora note', () async {
      final id1 = await crearAnimal(nombre: 'Luna');

      await logger.logReproduccionResultado(
        eventoId: 1,
        ganadoId: id1,
        tipoEvento: 'parto',
        fechaEvento: DateTime(2026, 5, 10),
        observaciones: 'Sin complicaciones',
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.length, 1);
      expect(notas.single.titulo, 'Parto registrado');
      expect(notas.single.contenido, contains('Sin complicaciones'));
    });

    test('aborto creates bitacora note', () async {
      final id1 = await crearAnimal(nombre: 'Luna');

      await logger.logReproduccionResultado(
        eventoId: 2,
        ganadoId: id1,
        tipoEvento: 'aborto',
        fechaEvento: DateTime(2026, 5, 10),
        observaciones: 'Aborto temprano',
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.length, 1);
      expect(notas.single.titulo, 'Aborto registrado');
    });

    test('non-parto/aborto events do not create notes', () async {
      final id1 = await crearAnimal(nombre: 'Luna');

      await logger.logReproduccionResultado(
        eventoId: 3,
        ganadoId: id1,
        tipoEvento: 'celo',
        fechaEvento: DateTime(2026, 5, 10),
      );

      await logger.logReproduccionResultado(
        eventoId: 4,
        ganadoId: id1,
        tipoEvento: 'monta',
        fechaEvento: DateTime(2026, 5, 11),
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas, isEmpty);
    });

    test('upsert updates existing note for same event', () async {
      final id1 = await crearAnimal(nombre: 'Luna');

      await logger.logReproduccionResultado(
        eventoId: 10,
        ganadoId: id1,
        tipoEvento: 'parto',
        fechaEvento: DateTime(2026, 5, 10),
        observaciones: 'Observacion original',
      );

      // Second call with same eventoId should update, not insert
      await logger.logReproduccionResultado(
        eventoId: 10,
        ganadoId: id1,
        tipoEvento: 'parto',
        fechaEvento: DateTime(2026, 5, 10),
        observaciones: 'Observacion actualizada',
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.length, 1);
      expect(notas.single.contenido, contains('Observacion actualizada'));
    });
  });

  group('_animalTag formatting', () {
    test('uses nombre when available', () async {
      final id = await crearAnimal(nombre: 'Luna');

      await logger.logSalida(
        eventoSalidaId: 100,
        ganadoId: id,
        tipoEvento: 'muerte',
        fechaEvento: DateTime(2026, 5, 1),
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.single.contenido, contains('@{$id|Luna}'));
    });

    test('uses arete when nombre is not available', () async {
      final id = await crearAnimal(arete: 'A-001');

      await logger.logSalida(
        eventoSalidaId: 101,
        ganadoId: id,
        tipoEvento: 'muerte',
        fechaEvento: DateTime(2026, 5, 1),
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.single.contenido, contains('@{$id|A-001}'));
    });

    test('falls back to Animal #id when no name or arete', () async {
      final id = await crearAnimal();

      await logger.logSalida(
        eventoSalidaId: 102,
        ganadoId: id,
        tipoEvento: 'muerte',
        fechaEvento: DateTime(2026, 5, 1),
      );

      final notas = await db.select(db.bitacora).get();
      expect(notas.single.contenido, contains('@{$id|Animal #$id}'));
    });
  });
}
