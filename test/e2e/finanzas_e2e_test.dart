import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/finanzas/data/finanzas_dao.dart';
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

  // Stub the flutter_local_notifications platform channel so that
  // NotificationService does not throw MissingPluginException.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('dexterous.com/flutter/local_notifications'),
    (MethodCall call) async => null,
  );

  late AppDatabase db;
  late FinanzasDao dao;
  late TestData data;

  setUp(() {
    db = createTestDb();
    dao = db.finanzasDao;
    data = TestData(db);
  });

  tearDown(() async => await db.close());

  group('Finanzas E2E', () {
    // ── 1. Insert a gasto and verify it appears in watchAll stream ──────

    test('insert a gasto and verify it appears in watchAll stream', () async {
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(5000.0),
        fecha: Value(DateTime(2026, 6, 15)),
        categoria: const Value('alimentacion'),
        descripcion: const Value('Compra de alimento'),
        proveedorComprador: const Value('Proveedor X'),
        notas: const Value('Nota test'),
      ));

      final items = await dao.watchAll().first;

      expect(items, hasLength(1));
      expect(items.first.tipo, 'gasto');
      expect(items.first.monto, 5000.0);
      expect(items.first.categoria, 'alimentacion');
      expect(items.first.descripcion, 'Compra de alimento');
    });

    // ── 2. Insert an ingreso and verify fields are stored correctly ─────

    test('insert an ingreso and verify fields are stored correctly', () async {
      final fecha = DateTime(2026, 7, 1);

      final id = await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('ingreso'),
        monto: const Value(12000.0),
        fecha: Value(fecha),
        categoria: const Value('leche'),
        descripcion: const Value('Venta de leche semanal'),
        proveedorComprador: const Value('Lecheria ABC'),
        notas: const Value('Semana 27'),
      ));

      final movimiento = await dao.getById(id);

      expect(movimiento, isNotNull);
      expect(movimiento!.tipo, 'ingreso');
      expect(movimiento.monto, 12000.0);
      expect(movimiento.fecha, fecha);
      expect(movimiento.categoria, 'leche');
      expect(movimiento.descripcion, 'Venta de leche semanal');
      expect(movimiento.proveedorComprador, 'Lecheria ABC');
      expect(movimiento.notas, 'Semana 27');
    });

    // ── 3. Update a movimiento and verify changes persist ───────────────

    test('update a movimiento and verify changes persist', () async {
      final id = await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(3000.0),
        fecha: Value(DateTime(2026, 6, 10)),
        categoria: const Value('medicamento'),
        descripcion: const Value('Antibiotico'),
      ));

      await dao.updateMovimiento(MovimientosFinancierosCompanion(
        id: Value(id),
        tipo: const Value('gasto'),
        monto: const Value(3500.0),
        fecha: Value(DateTime(2026, 6, 10)),
        categoria: const Value('medicamento'),
        descripcion: const Value('Antibiotico + jeringa'),
      ));

      final updated = await dao.getById(id);

      expect(updated, isNotNull);
      expect(updated!.monto, 3500.0);
      expect(updated.descripcion, 'Antibiotico + jeringa');
    });

    // ── 4. Delete a movimiento and verify it's removed ──────────────────

    test('delete a movimiento and verify it is removed', () async {
      final id = await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(1000.0),
        fecha: Value(DateTime(2026, 6, 5)),
        categoria: const Value('combustible'),
        descripcion: const Value('Diesel para tractor'),
      ));

      final deleted = await dao.deleteMovimiento(id);
      expect(deleted, 1);

      final movimiento = await dao.getById(id);
      expect(movimiento, isNull);
    });

    // ── 5. watchPorRango filters by date range correctly ────────────────

    test('watchPorRango filters by date range correctly', () async {
      // Insert three movimientos across different dates
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(1000.0),
        fecha: Value(DateTime(2026, 5, 1)),
        categoria: const Value('alimentacion'),
        descripcion: const Value('Mayo'),
      ));
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(2000.0),
        fecha: Value(DateTime(2026, 6, 15)),
        categoria: const Value('alimentacion'),
        descripcion: const Value('Junio'),
      ));
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(3000.0),
        fecha: Value(DateTime(2026, 7, 20)),
        categoria: const Value('alimentacion'),
        descripcion: const Value('Julio'),
      ));

      // Query only June
      final junio = await dao
          .watchPorRango(DateTime(2026, 6, 1), DateTime(2026, 6, 30))
          .first;

      expect(junio, hasLength(1));
      expect(junio.first.descripcion, 'Junio');
      expect(junio.first.monto, 2000.0);
    });

    // ── 6. sumMovimientosPorTipoYRango sums only the specified tipo ─────

    test('sumMovimientosPorTipoYRango sums only the specified tipo in range',
        () async {
      final desde = DateTime(2026, 6, 1);
      final hasta = DateTime(2026, 6, 30);

      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(5000.0),
        fecha: Value(DateTime(2026, 6, 10)),
        categoria: const Value('alimentacion'),
        descripcion: const Value('Alimento'),
      ));
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(2000.0),
        fecha: Value(DateTime(2026, 6, 20)),
        categoria: const Value('medicamento'),
        descripcion: const Value('Medicina'),
      ));
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('ingreso'),
        monto: const Value(10000.0),
        fecha: Value(DateTime(2026, 6, 15)),
        categoria: const Value('leche'),
        descripcion: const Value('Venta leche'),
      ));

      final totalGastos =
          await dao.sumMovimientosPorTipoYRango('gasto', desde, hasta);
      final totalIngresos =
          await dao.sumMovimientosPorTipoYRango('ingreso', desde, hasta);

      expect(totalGastos, 7000.0);
      expect(totalIngresos, 10000.0);
    });

    // ── 7. gastosPorCategoria groups expenses by category correctly ──────

    test('gastosPorCategoria groups expenses by category correctly', () async {
      final desde = DateTime(2026, 6, 1);
      final hasta = DateTime(2026, 6, 30);

      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(3000.0),
        fecha: Value(DateTime(2026, 6, 5)),
        categoria: const Value('alimentacion'),
        descripcion: const Value('Alimento 1'),
      ));
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(2000.0),
        fecha: Value(DateTime(2026, 6, 10)),
        categoria: const Value('alimentacion'),
        descripcion: const Value('Alimento 2'),
      ));
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(1500.0),
        fecha: Value(DateTime(2026, 6, 15)),
        categoria: const Value('medicamento'),
        descripcion: const Value('Medicinas'),
      ));

      final result = await dao.gastosPorCategoria(desde, hasta);

      expect(result.length, 2);
      expect(result['alimentacion'], 5000.0);
      expect(result['medicamento'], 1500.0);
    });

    // ── 8. costoDirectoPorAnimal returns costs linked to a specific animal

    test('costoDirectoPorAnimal returns costs linked to a specific animal',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Luna');
      final vaca2Id = await data.insertVaca(nombre: 'Estrella');

      // Gastos for Luna
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(800.0),
        fecha: Value(DateTime(2026, 6, 1)),
        categoria: const Value('medicamento'),
        ganadoId: Value(vacaId),
        descripcion: const Value('Vacuna Luna'),
      ));
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(1200.0),
        fecha: Value(DateTime(2026, 6, 15)),
        categoria: const Value('alimentacion'),
        ganadoId: Value(vacaId),
        descripcion: const Value('Suplemento Luna'),
      ));

      // Gasto for Estrella (should not count)
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(500.0),
        fecha: Value(DateTime(2026, 6, 10)),
        categoria: const Value('medicamento'),
        ganadoId: Value(vaca2Id),
        descripcion: const Value('Vacuna Estrella'),
      ));

      // Ingreso for Luna (should not count — only gastos)
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('ingreso'),
        monto: const Value(9000.0),
        fecha: Value(DateTime(2026, 6, 20)),
        categoria: const Value('leche'),
        ganadoId: Value(vacaId),
        descripcion: const Value('Leche Luna'),
      ));

      final costoLuna = await dao.costoDirectoPorAnimal(vacaId);
      final costoEstrella = await dao.costoDirectoPorAnimal(vaca2Id);

      expect(costoLuna, 2000.0);
      expect(costoEstrella, 500.0);
    });

    // ── 9. sumVentasPorRango picks up ventas from eventos_salida ────────

    test(
        'insert a venta via registrarSalida and verify sumVentasPorRango picks it up',
        () async {
      final ganadoRepo = GanadoRepository(db.ganadoDao, FakeImageService());
      final vacaId = await data.insertVaca(nombre: 'Luna');

      await ganadoRepo.registrarSalida(
        ganadoId: vacaId,
        tipoEvento: 'venta',
        fechaEvento: DateTime(2026, 6, 20),
        precioTotal: 15000.0,
        comprador: 'Don Jose',
      );

      final total = await dao.sumVentasPorRango(
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 30),
      );

      expect(total, 15000.0);
    });

    // ── 10. ventasPorMes groups sales by month ──────────────────────────

    test('ventasPorMes groups sales by month', () async {
      final ganadoRepo = GanadoRepository(db.ganadoDao, FakeImageService());

      final vaca1Id = await data.insertVaca(nombre: 'Paloma');
      final vaca2Id = await data.insertVaca(nombre: 'Canela');
      final vaca3Id = await data.insertVaca(nombre: 'Brisa');

      await ganadoRepo.registrarSalida(
        ganadoId: vaca1Id,
        tipoEvento: 'venta',
        fechaEvento: DateTime(2026, 6, 10),
        precioTotal: 10000.0,
        comprador: 'Comprador A',
      );
      await ganadoRepo.registrarSalida(
        ganadoId: vaca2Id,
        tipoEvento: 'venta',
        fechaEvento: DateTime(2026, 6, 25),
        precioTotal: 8000.0,
        comprador: 'Comprador B',
      );
      await ganadoRepo.registrarSalida(
        ganadoId: vaca3Id,
        tipoEvento: 'venta',
        fechaEvento: DateTime(2026, 7, 5),
        precioTotal: 12000.0,
        comprador: 'Comprador C',
      );

      final result = await dao.ventasPorMes(
        DateTime(2026, 6, 1),
        DateTime(2026, 7, 31),
      );

      expect(result.length, 2);
      expect(result['2026-06'], 18000.0);
      expect(result['2026-07'], 12000.0);
    });

    // ── 11. movimientosPorMes groups movimientos by month and tipo ───────

    test('movimientosPorMes groups movimientos by month and tipo', () async {
      // June gastos
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(4000.0),
        fecha: Value(DateTime(2026, 6, 5)),
        categoria: const Value('alimentacion'),
        descripcion: const Value('Alimento junio'),
      ));
      // June ingresos
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('ingreso'),
        monto: const Value(8000.0),
        fecha: Value(DateTime(2026, 6, 20)),
        categoria: const Value('leche'),
        descripcion: const Value('Leche junio'),
      ));
      // July gastos
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(3000.0),
        fecha: Value(DateTime(2026, 7, 10)),
        categoria: const Value('combustible'),
        descripcion: const Value('Diesel julio'),
      ));

      final result = await dao.movimientosPorMes(
        DateTime(2026, 6, 1),
        DateTime(2026, 7, 31),
      );

      expect(result.length, 2);

      // June
      expect(result['2026-06'], isNotNull);
      expect(result['2026-06']!['gasto'], 4000.0);
      expect(result['2026-06']!['ingreso'], 8000.0);

      // July
      expect(result['2026-07'], isNotNull);
      expect(result['2026-07']!['gasto'], 3000.0);
      expect(result['2026-07']!['ingreso'], 0);
    });

    // ── 12. Multiple gastos in different categories ─────────────────────

    test(
        'multiple gastos in different categories — gastosPorCategoria returns all',
        () async {
      final desde = DateTime(2026, 1, 1);
      final hasta = DateTime(2026, 12, 31);

      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(2000.0),
        fecha: Value(DateTime(2026, 3, 1)),
        categoria: const Value('alimentacion'),
        descripcion: const Value('Alimento'),
      ));
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(1500.0),
        fecha: Value(DateTime(2026, 4, 1)),
        categoria: const Value('medicamento'),
        descripcion: const Value('Medicinas'),
      ));
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(800.0),
        fecha: Value(DateTime(2026, 5, 1)),
        categoria: const Value('combustible'),
        descripcion: const Value('Diesel'),
      ));
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(3000.0),
        fecha: Value(DateTime(2026, 6, 1)),
        categoria: const Value('mano_obra'),
        descripcion: const Value('Jornaleros'),
      ));
      await dao.insertMovimiento(MovimientosFinancierosCompanion(
        tipo: const Value('gasto'),
        monto: const Value(600.0),
        fecha: Value(DateTime(2026, 7, 1)),
        categoria: const Value('mantenimiento'),
        descripcion: const Value('Reparacion cerca'),
      ));

      final result = await dao.gastosPorCategoria(desde, hasta);

      expect(result.length, 5);
      expect(result['alimentacion'], 2000.0);
      expect(result['medicamento'], 1500.0);
      expect(result['combustible'], 800.0);
      expect(result['mano_obra'], 3000.0);
      expect(result['mantenimiento'], 600.0);
    });

    // ── 13. Empty range returns 0.0 for sums and empty maps ─────────────

    test('empty range returns 0.0 for sums and empty maps', () async {
      final desde = DateTime(2026, 1, 1);
      final hasta = DateTime(2026, 1, 31);

      final sumGastos =
          await dao.sumMovimientosPorTipoYRango('gasto', desde, hasta);
      final sumIngresos =
          await dao.sumMovimientosPorTipoYRango('ingreso', desde, hasta);
      final sumVentas = await dao.sumVentasPorRango(desde, hasta);
      final gastosCat = await dao.gastosPorCategoria(desde, hasta);
      final ventasMes = await dao.ventasPorMes(desde, hasta);
      final movMes = await dao.movimientosPorMes(desde, hasta);

      expect(sumGastos, 0.0);
      expect(sumIngresos, 0.0);
      expect(sumVentas, 0.0);
      expect(gastosCat, isEmpty);
      expect(ventasMes, isEmpty);
      expect(movMes, isEmpty);
    });
  });
}
