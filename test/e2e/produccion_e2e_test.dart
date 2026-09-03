import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/produccion/data/produccion_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/test_db.dart';
import 'helpers/test_data.dart';

void main() {
  late AppDatabase db;
  late ProduccionRepository repository;
  late TestData data;

  setUp(() {
    db = createTestDb();
    repository = ProduccionRepository(db.produccionDao);
    data = TestData(db);
  });

  tearDown(() async => await db.close());

  group('Produccion E2E -', () {
    test('register a milk production record and verify it appears in historial',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Lechera 1');
      final fecha = DateTime(2026, 6, 15, 8, 0);

      await repository.registrarOrde(vacaId, 12.5, fecha);

      final historial = await repository.getHistorial(vacaId).first;
      expect(historial, hasLength(1));
      expect(historial.first.ganadoId, vacaId);
      expect(historial.first.litros, 12.5);
      expect(historial.first.fecha, fecha);
    });

    test(
        'register multiple production records with different dates - verify count and ordering',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Lechera 2');
      final fecha1 = DateTime(2026, 6, 10, 7, 0);
      final fecha2 = DateTime(2026, 6, 12, 7, 0);
      final fecha3 = DateTime(2026, 6, 14, 7, 0);

      await repository.registrarOrde(vacaId, 10.0, fecha1);
      await repository.registrarOrde(vacaId, 11.5, fecha2);
      await repository.registrarOrde(vacaId, 13.0, fecha3);

      final historial = await repository.getHistorial(vacaId).first;
      expect(historial, hasLength(3));
      // DAO orders by fecha DESC
      expect(historial[0].fecha, fecha3);
      expect(historial[0].litros, 13.0);
      expect(historial[1].fecha, fecha2);
      expect(historial[1].litros, 11.5);
      expect(historial[2].fecha, fecha1);
      expect(historial[2].litros, 10.0);
    });

    test('production records for different animals are separated', () async {
      final vaca1 = await data.insertVaca(nombre: 'Vaca A');
      final vaca2 = await data.insertVaca(nombre: 'Vaca B');
      final fecha = DateTime(2026, 7, 1, 6, 0);

      await repository.registrarOrde(vaca1, 8.0, fecha);
      await repository.registrarOrde(vaca1, 9.0, fecha.add(const Duration(days: 1)));
      await repository.registrarOrde(vaca2, 15.0, fecha);

      final historial1 = await repository.getHistorial(vaca1).first;
      final historial2 = await repository.getHistorial(vaca2).first;

      expect(historial1, hasLength(2));
      expect(historial2, hasLength(1));
      expect(historial1.every((r) => r.ganadoId == vaca1), isTrue);
      expect(historial2.first.ganadoId, vaca2);
      expect(historial2.first.litros, 15.0);
    });

    test(
        'start a lactancia manually and verify it appears in getLactancias stream',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Lechera Manual');
      final fechaInicio = DateTime(2026, 5, 1);

      final lactanciaId = await repository.iniciarLactanciaManual(
        ganadoId: vacaId,
        fechaInicio: fechaInicio,
        nombreReferencia: 'Ciclo primavera',
        notas: 'Primera lactancia registrada',
      );

      expect(lactanciaId, isPositive);

      final lactancias = await repository.getLactancias(vacaId).first;
      expect(lactancias, hasLength(1));
      expect(lactancias.first.id, lactanciaId);
      expect(lactancias.first.ganadoId, vacaId);
      expect(lactancias.first.fechaInicio, fechaInicio);
      expect(lactancias.first.fechaFin, isNull);
      expect(lactancias.first.nombreReferencia, 'Ciclo primavera');
      expect(lactancias.first.notas, 'Primera lactancia registrada');
      expect(lactancias.first.estado, 'activa');
    });

    test('close a lactancia and verify fechaFin is set', () async {
      final vacaId = await data.insertVaca(nombre: 'Lechera Cierre');
      final fechaInicio = DateTime(2026, 3, 1);
      final fechaFin = DateTime(2026, 8, 15);

      final lactanciaId = await repository.iniciarLactanciaManual(
        ganadoId: vacaId,
        fechaInicio: fechaInicio,
        nombreReferencia: 'Ciclo a cerrar',
      );

      await repository.cerrarLactancia(
        lactanciaId: lactanciaId,
        fechaFin: fechaFin,
      );

      final lactancias = await repository.getLactancias(vacaId).first;
      expect(lactancias, hasLength(1));
      expect(lactancias.first.fechaFin, fechaFin);
      expect(lactancias.first.estado, 'cerrada');
    });

    test('getLactanciaActiva returns the active (unclosed) lactancia', () async {
      final vacaId = await data.insertVaca(nombre: 'Lechera Activa');
      final fechaInicio = DateTime(2026, 4, 10);

      final lactanciaId = await repository.iniciarLactanciaManual(
        ganadoId: vacaId,
        fechaInicio: fechaInicio,
        nombreReferencia: 'Lactancia activa',
      );

      final activa = await repository.getLactanciaActiva(vacaId).first;
      expect(activa, isNotNull);
      expect(activa!.id, lactanciaId);
      expect(activa.estado, 'activa');
      expect(activa.fechaFin, isNull);
    });

    test('getLactanciaActiva returns null when no active lactancia', () async {
      final vacaId = await data.insertVaca(nombre: 'Lechera Sin Activa');
      final fechaInicio = DateTime(2026, 2, 1);
      final fechaFin = DateTime(2026, 7, 1);

      final lactanciaId = await repository.iniciarLactanciaManual(
        ganadoId: vacaId,
        fechaInicio: fechaInicio,
        nombreReferencia: 'Cerrada',
      );

      await repository.cerrarLactancia(
        lactanciaId: lactanciaId,
        fechaFin: fechaFin,
      );

      final activa = await repository.getLactanciaActiva(vacaId).first;
      expect(activa, isNull);
    });

    test(
        'register production linked to a lactancia via registrarOrde auto-links to active lactancia',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Lechera Vinculada');
      final fechaInicio = DateTime(2026, 5, 1);

      final lactanciaId = await repository.iniciarLactanciaManual(
        ganadoId: vacaId,
        fechaInicio: fechaInicio,
        nombreReferencia: 'Ciclo vinculado',
      );

      final fechaOrde = DateTime(2026, 5, 10, 7, 30);
      await repository.registrarOrde(vacaId, 14.0, fechaOrde);

      final historial = await repository.getHistorial(vacaId).first;
      expect(historial, hasLength(1));
      expect(historial.first.lactanciaId, lactanciaId);
      expect(historial.first.litros, 14.0);
      expect(historial.first.fecha, fechaOrde);
    });

    test(
        'historial for animal with no production records returns empty list',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Lechera Vacia');

      final historial = await repository.getHistorial(vacaId).first;
      expect(historial, isEmpty);
    });
  });
}
