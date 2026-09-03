import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/comparador/presentation/providers/comparador_providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/test_db.dart';
import 'helpers/test_data.dart';

void main() {
  late AppDatabase db;
  late TestData data;

  setUp(() {
    db = createTestDb();
    data = TestData(db);
  });

  tearDown(() async => await db.close());

  /// Helper: build an AnimalComparison from DB queries, mirroring what
  /// comparadorDataProvider does.
  Future<AnimalComparison> buildComparison(int vacaId) async {
    final ganado = await db.ganadoDao.getGanadoByIdOnce(vacaId);
    final pesajes = await db.ganadoDao.getPesajesPorAnimal(vacaId);
    final produccion = await db.produccionDao.getProduccionOnce(vacaId);
    final reproEventos =
        await db.reproduccionDao.getHistorialPorAnimalOnce(vacaId);
    final saludEventos = await db.saludDao.getHistorialPorAnimal(vacaId);

    return AnimalComparison(
      ganado: ganado!,
      pesajes: pesajes,
      produccion: produccion,
      reproEventos: reproEventos,
      saludEventos: saludEventos,
    );
  }

  group('Comparador E2E -', () {
    test(
        'basic comparison data - two vacas with different pesajes yield different pesoActual and pesoPromedio',
        () async {
      final vaca1 = await data.insertVaca(nombre: 'Vaca A');
      final vaca2 = await data.insertVaca(nombre: 'Vaca B');

      await data.insertPesaje(
          ganadoId: vaca1, peso: 400, fecha: DateTime(2026, 6, 1));
      await data.insertPesaje(
          ganadoId: vaca1, peso: 450, fecha: DateTime(2026, 7, 1));

      await data.insertPesaje(
          ganadoId: vaca2, peso: 300, fecha: DateTime(2026, 6, 1));
      await data.insertPesaje(
          ganadoId: vaca2, peso: 350, fecha: DateTime(2026, 7, 1));

      final comp1 = await buildComparison(vaca1);
      final comp2 = await buildComparison(vaca2);

      expect(comp1.pesoActual, isNotNull);
      expect(comp2.pesoActual, isNotNull);
      expect(comp1.pesoActual, isNot(equals(comp2.pesoActual)));

      expect(comp1.pesoPromedio, isNotNull);
      expect(comp2.pesoPromedio, isNotNull);
      expect(comp1.pesoPromedio, isNot(equals(comp2.pesoPromedio)));
    });

    test(
        'pesoActual uses first pesaje - the most recent date since DAO orders desc by fecha',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Vaca Peso');

      // Insert three pesajes with different dates
      await data.insertPesaje(
          ganadoId: vacaId, peso: 380, fecha: DateTime(2026, 3, 1));
      await data.insertPesaje(
          ganadoId: vacaId, peso: 420, fecha: DateTime(2026, 5, 1));
      await data.insertPesaje(
          ganadoId: vacaId, peso: 460, fecha: DateTime(2026, 7, 1));

      final comp = await buildComparison(vacaId);

      // DAO orders by fecha DESC, so the first element is the most recent (460)
      expect(comp.pesoActual, 460.0);
    });

    test('pesoPromedio calculation - average of 400, 450, 500 equals 450',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Vaca Promedio');

      await data.insertPesaje(
          ganadoId: vacaId, peso: 400, fecha: DateTime(2026, 1, 1));
      await data.insertPesaje(
          ganadoId: vacaId, peso: 450, fecha: DateTime(2026, 3, 1));
      await data.insertPesaje(
          ganadoId: vacaId, peso: 500, fecha: DateTime(2026, 5, 1));

      final comp = await buildComparison(vacaId);

      expect(comp.pesoPromedio, 450.0);
    });

    test(
        'litrosTotales - sum of 8, 7.5, and 9 liters equals 24.5',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Lechera Total');

      await data.insertProduccionLeche(
          ganadoId: vacaId, litros: 8.0, fecha: DateTime(2026, 6, 1));
      await data.insertProduccionLeche(
          ganadoId: vacaId, litros: 7.5, fecha: DateTime(2026, 6, 2));
      await data.insertProduccionLeche(
          ganadoId: vacaId, litros: 9.0, fecha: DateTime(2026, 6, 3));

      final comp = await buildComparison(vacaId);

      expect(comp.litrosTotales, 24.5);
    });

    test('totalPartos - counts only parto events, ignores celo', () async {
      final vacaId = await data.insertVaca(nombre: 'Vaca Partos');

      await data.insertEventoReproductivo(
        ganadoId: vacaId,
        tipoEvento: 'parto',
        fechaEvento: DateTime(2024, 3, 10),
      );
      await data.insertEventoReproductivo(
        ganadoId: vacaId,
        tipoEvento: 'parto',
        fechaEvento: DateTime(2025, 5, 20),
      );
      await data.insertEventoReproductivo(
        ganadoId: vacaId,
        tipoEvento: 'celo',
        fechaEvento: DateTime(2026, 1, 5),
      );

      final comp = await buildComparison(vacaId);

      expect(comp.totalPartos, 2);
    });

    test(
        'totalServicios - counts monta and inseminacion, ignores celo',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Vaca Servicios');

      await data.insertEventoReproductivo(
        ganadoId: vacaId,
        tipoEvento: 'monta',
        fechaEvento: DateTime(2025, 8, 1),
      );
      await data.insertEventoReproductivo(
        ganadoId: vacaId,
        tipoEvento: 'inseminacion',
        fechaEvento: DateTime(2025, 10, 15),
      );
      await data.insertEventoReproductivo(
        ganadoId: vacaId,
        tipoEvento: 'celo',
        fechaEvento: DateTime(2026, 2, 1),
      );

      final comp = await buildComparison(vacaId);

      expect(comp.totalServicios, 2);
    });

    test(
        'totalVacunas vs totalTratamientos - 2 vacuna events + 1 desparasitacion',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Vaca Salud');

      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 1, 10),
        tipo: 'Vacuna',
        producto: 'Brucelosis',
      );
      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 3, 15),
        tipo: 'Vacuna',
        producto: 'Aftosa',
      );
      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 5, 20),
        tipo: 'Desparasitacion',
        producto: 'Ivermectina',
      );

      final comp = await buildComparison(vacaId);

      expect(comp.totalVacunas, 2);
      expect(comp.totalTratamientos, 1);
    });

    test(
        'animal with no data - all computed values are null or zero',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Vaca Vacia');

      final comp = await buildComparison(vacaId);

      expect(comp.pesoActual, isNull);
      expect(comp.pesoPromedio, isNull);
      expect(comp.litrosTotales, 0.0);
      expect(comp.totalPartos, 0);
      expect(comp.totalServicios, 0);
      expect(comp.totalVacunas, 0);
      expect(comp.totalTratamientos, 0);
    });

    test(
        'compare two animals side by side - distinct data profiles yield distinct comparisons',
        () async {
      final vaca1 = await data.insertVaca(nombre: 'Lechera Pro');
      final vaca2 = await data.insertVaca(nombre: 'Novilla Joven');

      // Vaca 1: heavy producer, several pesajes
      await data.insertPesaje(
          ganadoId: vaca1, peso: 500, fecha: DateTime(2026, 6, 1));
      await data.insertPesaje(
          ganadoId: vaca1, peso: 520, fecha: DateTime(2026, 7, 1));
      await data.insertProduccionLeche(
          ganadoId: vaca1, litros: 12.0, fecha: DateTime(2026, 6, 1));
      await data.insertProduccionLeche(
          ganadoId: vaca1, litros: 14.0, fecha: DateTime(2026, 6, 2));
      await data.insertEventoReproductivo(
        ganadoId: vaca1,
        tipoEvento: 'parto',
        fechaEvento: DateTime(2025, 1, 1),
      );
      await data.insertEventoSanitario(
        ganadoId: vaca1,
        fecha: DateTime(2026, 2, 1),
        tipo: 'Vacuna',
        producto: 'Brucelosis',
      );

      // Vaca 2: lighter, no production, different health profile
      await data.insertPesaje(
          ganadoId: vaca2, peso: 280, fecha: DateTime(2026, 6, 1));
      await data.insertEventoSanitario(
        ganadoId: vaca2,
        fecha: DateTime(2026, 4, 1),
        tipo: 'Desparasitacion',
        producto: 'Albendazol',
      );

      final comp1 = await buildComparison(vaca1);
      final comp2 = await buildComparison(vaca2);

      // Peso
      expect(comp1.pesoActual, 520.0);
      expect(comp2.pesoActual, 280.0);
      expect(comp1.pesoPromedio, 510.0);
      expect(comp2.pesoPromedio, 280.0);

      // Production
      expect(comp1.litrosTotales, 26.0);
      expect(comp2.litrosTotales, 0.0);

      // Reproduction
      expect(comp1.totalPartos, 1);
      expect(comp2.totalPartos, 0);

      // Health
      expect(comp1.totalVacunas, 1);
      expect(comp1.totalTratamientos, 0);
      expect(comp2.totalVacunas, 0);
      expect(comp2.totalTratamientos, 1);
    });

    test(
        'ComparadorData.hasProduccion - true when at least one animal has production, false when none do',
        () async {
      final vaca1 = await data.insertVaca(nombre: 'Con Leche');
      final vaca2 = await data.insertVaca(nombre: 'Sin Leche');

      // Only vaca1 has production records
      await data.insertProduccionLeche(
          ganadoId: vaca1, litros: 10.0, fecha: DateTime(2026, 6, 1));

      final comp1 = await buildComparison(vaca1);
      final comp2 = await buildComparison(vaca2);

      // At least one animal has production -> hasProduccion is true
      final dataWithProd = ComparadorData(animals: [comp1, comp2]);
      expect(dataWithProd.hasProduccion, isTrue);

      // Neither animal has production -> hasProduccion is false
      final vaca3 = await data.insertVaca(nombre: 'Seca 1');
      final vaca4 = await data.insertVaca(nombre: 'Seca 2');
      final comp3 = await buildComparison(vaca3);
      final comp4 = await buildComparison(vaca4);

      final dataWithoutProd = ComparadorData(animals: [comp3, comp4]);
      expect(dataWithoutProd.hasProduccion, isFalse);
    });
  });
}
