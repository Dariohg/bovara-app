import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/finanzas/data/finanzas_dao.dart';
import 'package:bovara_multiplatform/features/lotes/data/lotes_dao.dart';
import 'package:drift/drift.dart' show Value, Variable;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_db.dart';
import 'helpers/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Stub the flutter_local_notifications platform channel so that
  // NotificationService does not throw MissingPluginException.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('dexterous.com/flutter/local_notifications'),
    (MethodCall call) async => null,
  );

  // ===========================================================================
  // FINANZAS — DB constraint violations (should throw)
  // ===========================================================================

  group('Finanzas DB constraint violations', () {
    late AppDatabase db;
    late FinanzasDao dao;

    setUp(() {
      db = createTestDb();
      dao = db.finanzasDao;
    });

    tearDown(() async => await db.close());

    test('1 - insert movimiento without tipo throws (NOT NULL)', () async {
      expect(
        () => dao.insertMovimiento(
          MovimientosFinancierosCompanion(
            // tipo intentionally omitted
            monto: const Value(100.0),
            fecha: Value(DateTime(2026, 6, 1)),
            categoria: const Value('alimentacion'),
            descripcion: const Value('Test'),
          ),
        ),
        throwsA(anything),
      );
    });

    test('2 - insert movimiento without monto throws (NOT NULL)', () async {
      expect(
        () => dao.insertMovimiento(
          MovimientosFinancierosCompanion(
            tipo: const Value('gasto'),
            // monto intentionally omitted
            fecha: Value(DateTime(2026, 6, 1)),
            categoria: const Value('alimentacion'),
            descripcion: const Value('Test'),
          ),
        ),
        throwsA(anything),
      );
    });

    test('3 - insert movimiento without fecha throws (NOT NULL)', () async {
      expect(
        () => dao.insertMovimiento(
          const MovimientosFinancierosCompanion(
            tipo: Value('gasto'),
            monto: Value(100.0),
            // fecha intentionally omitted
            categoria: Value('alimentacion'),
            descripcion: Value('Test'),
          ),
        ),
        throwsA(anything),
      );
    });

    test('4 - insert movimiento without categoria throws (NOT NULL)', () async {
      expect(
        () => dao.insertMovimiento(
          MovimientosFinancierosCompanion(
            tipo: const Value('gasto'),
            monto: const Value(100.0),
            fecha: Value(DateTime(2026, 6, 1)),
            // categoria intentionally omitted
            descripcion: const Value('Test'),
          ),
        ),
        throwsA(anything),
      );
    });

    test('5 - insert movimiento without descripcion throws (NOT NULL)',
        () async {
      expect(
        () => dao.insertMovimiento(
          MovimientosFinancierosCompanion(
            tipo: const Value('gasto'),
            monto: const Value(100.0),
            fecha: Value(DateTime(2026, 6, 1)),
            categoria: const Value('alimentacion'),
            // descripcion intentionally omitted
          ),
        ),
        throwsA(anything),
      );
    });

    test(
        '6 - insert movimiento with ganadoId referencing non-existent animal throws (FK)',
        () async {
      await db.customStatement('PRAGMA foreign_keys = ON');

      expect(
        () => dao.insertMovimiento(
          MovimientosFinancierosCompanion(
            tipo: const Value('gasto'),
            monto: const Value(500.0),
            fecha: Value(DateTime(2026, 6, 1)),
            categoria: const Value('medicamento'),
            descripcion: const Value('Vacuna fantasma'),
            ganadoId: const Value(99999),
          ),
        ),
        throwsA(anything),
      );
    });
  });

  // ===========================================================================
  // FINANZAS — Invalid business data
  // ===========================================================================

  group('Finanzas invalid business data', () {
    late AppDatabase db;
    late FinanzasDao dao;
    late TestData data;

    setUp(() {
      db = createTestDb();
      dao = db.finanzasDao;
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test('7 - insert movimiento with monto = 0.0 rejected by DB', () async {
      expect(
        () => dao.insertMovimiento(
          MovimientosFinancierosCompanion(
            tipo: const Value('gasto'),
            monto: const Value(0.0),
            fecha: Value(DateTime(2026, 6, 1)),
            categoria: const Value('otro'),
            descripcion: const Value('Monto cero'),
          ),
        ),
        throwsA(anything),
      );
    });

    test('8 - insert movimiento with negative monto rejected by DB', () async {
      expect(
        () => dao.insertMovimiento(
          MovimientosFinancierosCompanion(
            tipo: const Value('gasto'),
            monto: const Value(-500.0),
            fecha: Value(DateTime(2026, 6, 1)),
            categoria: const Value('otro'),
            descripcion: const Value('Monto negativo'),
          ),
        ),
        throwsA(anything),
      );
    });

    test('9 - insert movimiento with empty string tipo rejected by DB',
        () async {
      expect(
        () => dao.insertMovimiento(
          MovimientosFinancierosCompanion(
            tipo: const Value(''),
            monto: const Value(100.0),
            fecha: Value(DateTime(2026, 6, 1)),
            categoria: const Value('otro'),
            descripcion: const Value('Tipo vacio'),
          ),
        ),
        throwsA(anything),
      );
    });

    test(
        '10 - insert movimiento with invalid tipo (not ingreso/gasto) rejected by DB',
        () async {
      expect(
        () => dao.insertMovimiento(
          MovimientosFinancierosCompanion(
            tipo: const Value('transferencia'),
            monto: const Value(100.0),
            fecha: Value(DateTime(2026, 6, 1)),
            categoria: const Value('otro'),
            descripcion: const Value('Tipo invalido'),
          ),
        ),
        throwsA(anything),
      );
    });

    test('11 - insert movimiento with empty string categoria stores it',
        () async {
      final id = await dao.insertMovimiento(
        MovimientosFinancierosCompanion(
          tipo: const Value('gasto'),
          monto: const Value(100.0),
          fecha: Value(DateTime(2026, 6, 1)),
          categoria: const Value(''),
          descripcion: const Value('Categoria vacia'),
        ),
      );

      final mov = await dao.getById(id);
      expect(mov, isNotNull);
      expect(mov!.categoria, '');
    });

    test('12 - insert movimiento with empty string descripcion stores it',
        () async {
      final id = await dao.insertMovimiento(
        MovimientosFinancierosCompanion(
          tipo: const Value('gasto'),
          monto: const Value(100.0),
          fecha: Value(DateTime(2026, 6, 1)),
          categoria: const Value('otro'),
          descripcion: const Value(''),
        ),
      );

      final mov = await dao.getById(id);
      expect(mov, isNotNull);
      expect(mov!.descripcion, '');
    });

    test(
        '13 - updateMovimiento without id in companion throws AssertionError in debug',
        () async {
      // The DAO has: assert(entry.id.present, 'id is required for update')
      // In debug/test mode this throws an AssertionError.
      expect(
        () => dao.updateMovimiento(
          MovimientosFinancierosCompanion(
            // id intentionally omitted (Value.absent())
            tipo: const Value('gasto'),
            monto: const Value(999.0),
            fecha: Value(DateTime(2026, 6, 1)),
            categoria: const Value('otro'),
            descripcion: const Value('Sin id'),
          ),
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('14 - delete non-existent movimiento returns 0', () async {
      final deleted = await dao.deleteMovimiento(99999);
      expect(deleted, 0);
    });

    test('15 - sumVentasPorRango with no ventas in range returns 0.0',
        () async {
      final total = await dao.sumVentasPorRango(
        DateTime(2026, 1, 1),
        DateTime(2026, 1, 31),
      );
      expect(total, 0.0);
    });

    test('16 - sumMovimientosPorTipoYRango with no data returns 0.0',
        () async {
      final total = await dao.sumMovimientosPorTipoYRango(
        'gasto',
        DateTime(2026, 1, 1),
        DateTime(2026, 1, 31),
      );
      expect(total, 0.0);
    });

    test('17 - gastosPorCategoria with no gastos returns empty map', () async {
      final result = await dao.gastosPorCategoria(
        DateTime(2026, 1, 1),
        DateTime(2026, 1, 31),
      );
      expect(result, isEmpty);
    });

    test('18 - ventasPorMes with inverted range (desde > hasta) returns empty',
        () async {
      // Insert a venta event so it would appear in a valid range
      final vacaId = await data.insertVaca(nombre: 'InvertedRange');
      await db.ganadoDao.insertEventoSalida(
        EventosSalidaCompanion(
          ganadoId: Value(vacaId),
          tipoEvento: const Value('venta'),
          fechaEvento: Value(DateTime(2026, 6, 15)),
          precioTotal: const Value(10000.0),
          comprador: const Value('Buyer'),
        ),
      );

      // Inverted range: desde > hasta
      final result = await dao.ventasPorMes(
        DateTime(2026, 12, 31),
        DateTime(2026, 1, 1),
      );
      expect(result, isEmpty);
    });

    test('19 - movimientosPorMes with no data returns empty map', () async {
      final result = await dao.movimientosPorMes(
        DateTime(2026, 1, 1),
        DateTime(2026, 12, 31),
      );
      expect(result, isEmpty);
    });

    test('20 - costoDirectoPorAnimal for animal with no costs returns 0.0',
        () async {
      final vacaId = await data.insertVaca(nombre: 'SinCostos');
      final costo = await dao.costoDirectoPorAnimal(vacaId);
      expect(costo, 0.0);
    });
  });

  // ===========================================================================
  // LOTES — DB constraint violations (should throw)
  // ===========================================================================

  group('Lotes DB constraint violations', () {
    late AppDatabase db;
    late LotesDao dao;
    late TestData data;

    setUp(() {
      db = createTestDb();
      dao = db.lotesDao;
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test('21 - insert potrero without nombre throws (NOT NULL)', () async {
      expect(
        () => dao.insertPotrero(
          const PotrerosCompanion(
            // nombre intentionally omitted
            tipo: Value('potrero'),
          ),
        ),
        throwsA(anything),
      );
    });

    test('22 - insert lote without nombre throws (NOT NULL)', () async {
      expect(
        () => dao.insertLote(
          const LotesCompanion(
            // nombre intentionally omitted
            proposito: Value('engorda'),
          ),
        ),
        throwsA(anything),
      );
    });

    test('23 - assign animal to non-existent lote throws (FK violation)',
        () async {
      await db.customStatement('PRAGMA foreign_keys = ON');

      final vacaId = await data.insertVaca(nombre: 'FKTest');

      expect(
        () => dao.assignAnimalToLote(vacaId, 99999),
        throwsA(anything),
      );
    });

    test('24 - assign non-existent animal to lote throws (FK violation)',
        () async {
      await db.customStatement('PRAGMA foreign_keys = ON');

      final loteId = await dao.insertLote(
        const LotesCompanion(
          nombre: Value('Lote FK Test'),
          proposito: Value('engorda'),
        ),
      );

      expect(
        () => dao.assignAnimalToLote(99999, loteId),
        throwsA(anything),
      );
    });

    test(
        '25 - duplicate assignment (same animal, same lote) throws UNIQUE constraint',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Duplicada');
      final loteId = await dao.insertLote(
        const LotesCompanion(
          nombre: Value('Lote Unique'),
          proposito: Value('engorda'),
        ),
      );

      // First assignment succeeds
      await dao.assignAnimalToLote(vacaId, loteId);

      // Second identical assignment should fail due to UNIQUE index
      expect(
        () => dao.assignAnimalToLote(vacaId, loteId),
        throwsA(anything),
      );
    });
  });

  // ===========================================================================
  // LOTES — Invalid business data
  // ===========================================================================

  group('Lotes invalid business data', () {
    late AppDatabase db;
    late LotesDao dao;
    late TestData data;

    setUp(() {
      db = createTestDb();
      dao = db.lotesDao;
      data = TestData(db);
    });

    tearDown(() async => await db.close());

    test('26 - insert potrero with empty string nombre stores it', () async {
      final id = await dao.insertPotrero(
        const PotrerosCompanion(
          nombre: Value(''),
          tipo: Value('potrero'),
        ),
      );

      final potrero = await dao.getPotreroById(id);
      expect(potrero, isNotNull);
      expect(potrero!.nombre, '');
    });

    test('27 - insert lote with empty string nombre stores it', () async {
      final id = await dao.insertLote(
        const LotesCompanion(
          nombre: Value(''),
          proposito: Value('otro'),
        ),
      );

      final lote = await dao.getLoteById(id);
      expect(lote, isNotNull);
      expect(lote!.nombre, '');
    });

    test('28 - remove animal from lote it is not in returns 0 (no error)',
        () async {
      final vacaId = await data.insertVaca(nombre: 'NoEnLote');
      final loteId = await dao.insertLote(
        const LotesCompanion(
          nombre: Value('Lote Vacio'),
          proposito: Value('otro'),
        ),
      );

      final removed = await dao.removeAnimalFromLote(vacaId, loteId);
      expect(removed, 0);
    });

    test('29 - delete non-existent potrero returns 0', () async {
      final deleted = await dao.deletePotrero(99999);
      expect(deleted, 0);
    });

    test('30 - delete non-existent lote returns 0', () async {
      final deleted = await dao.deleteLote(99999);
      expect(deleted, 0);
    });

    test('31 - watchAnimalesByLote for non-existent lote emits empty list',
        () async {
      final animales = await dao.watchAnimalesByLote(99999).first;
      expect(animales, isEmpty);
    });

    test('32 - watchLotesByAnimal for non-existent animal emits empty list',
        () async {
      final lotes = await dao.watchLotesByAnimal(99999).first;
      expect(lotes, isEmpty);
    });

    test('33 - countAnimalesInLote for empty lote returns 0', () async {
      final loteId = await dao.insertLote(
        const LotesCompanion(
          nombre: Value('Lote Sin Animales'),
          proposito: Value('otro'),
        ),
      );

      final count = await dao.countAnimalesInLote(loteId);
      expect(count, 0);
    });

    test('34 - countAnimalesInLote for non-existent lote returns 0', () async {
      final count = await dao.countAnimalesInLote(99999);
      expect(count, 0);
    });

    test('35 - isAnimalInLote returns false for unassigned animal', () async {
      final vacaId = await data.insertVaca(nombre: 'NoAsignada');
      final loteId = await dao.insertLote(
        const LotesCompanion(
          nombre: Value('Lote Check'),
          proposito: Value('engorda'),
        ),
      );

      final result = await dao.isAnimalInLote(vacaId, loteId);
      expect(result, isFalse);
    });

    test(
        '36 - delete lote and verify ganado_lotes entries are cascade-deleted',
        () async {
      await db.customStatement('PRAGMA foreign_keys = ON');

      final vacaId = await data.insertVaca(nombre: 'CascadeLote');
      final loteId = await dao.insertLote(
        const LotesCompanion(
          nombre: Value('Lote Cascade'),
          proposito: Value('engorda'),
        ),
      );

      await dao.assignAnimalToLote(vacaId, loteId);

      // Verify assignment exists
      final before = await dao.isAnimalInLote(vacaId, loteId);
      expect(before, isTrue);

      // Delete the lote
      final deleted = await dao.deleteLote(loteId);
      expect(deleted, 1);

      // The ganado_lotes row should be cascade-deleted
      // Query the raw table to be sure
      final rows = await db.customSelect(
        'SELECT COUNT(*) AS cnt FROM ganado_lotes WHERE lote_id = ?',
        variables: [Variable.withInt(loteId)],
      ).getSingle();
      expect(rows.read<int>('cnt'), 0);
    });

    test(
        '37 - delete animal and verify ganado_lotes entries are cascade-deleted',
        () async {
      await db.customStatement('PRAGMA foreign_keys = ON');

      final vacaId = await data.insertVaca(nombre: 'CascadeAnimal');
      final loteId = await dao.insertLote(
        const LotesCompanion(
          nombre: Value('Lote Para Cascade'),
          proposito: Value('engorda'),
        ),
      );

      await dao.assignAnimalToLote(vacaId, loteId);

      // Verify assignment exists
      final before = await dao.countAnimalesInLote(loteId);
      expect(before, 1);

      // Delete the animal via ganadoDao
      await db.ganadoDao.deleteGanado(vacaId);

      // The ganado_lotes row should be cascade-deleted
      final rows = await db.customSelect(
        'SELECT COUNT(*) AS cnt FROM ganado_lotes WHERE ganado_id = ?',
        variables: [Variable.withInt(vacaId)],
      ).getSingle();
      expect(rows.read<int>('cnt'), 0);

      // The lote itself should still exist
      final lote = await dao.getLoteById(loteId);
      expect(lote, isNotNull);

      // Count should now be 0
      final after = await dao.countAnimalesInLote(loteId);
      expect(after, 0);
    });
  });
}
