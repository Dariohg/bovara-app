import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:bovara_multiplatform/features/home/presentation/providers/home_providers.dart';
import 'package:bovara_multiplatform/features/salud/data/salud_repository.dart';
import 'package:bovara_multiplatform/features/salud/presentation/providers/salud_provider.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> crearAnimal({
    String nombre = 'Animal',
    String tipo = 'vaca',
    String sexo = 'hembra',
  }) {
    return db.ganadoDao.insertGanado(
      GanadoCompanion.insert(
        nombre: Value(nombre),
        sexo: sexo,
        tipo: tipo,
        estado: const Value(GanadoEstado.activo),
      ),
    );
  }

  group('saludHistorialProvider', () {
    test('returns events filtered by animal ID', () async {
      final id1 = await crearAnimal(nombre: 'Luna');
      final id2 = await crearAnimal(nombre: 'Brisa');
      final repo = SaludRepository(db.saludDao);

      await repo.registrarEvento(
        ganadoId: id1,
        fecha: DateTime(2026, 5, 1),
        tipo: 'Vacuna',
        producto: 'Clostridial',
      );
      await repo.registrarEvento(
        ganadoId: id2,
        fecha: DateTime(2026, 5, 2),
        tipo: 'Vacuna',
        producto: 'Brucelosis',
      );
      await repo.registrarEvento(
        ganadoId: id1,
        fecha: DateTime(2026, 5, 3),
        tipo: 'Vitamina',
        producto: 'AD3E',
      );

      final historial1 = await repo.getHistorial(id1).first;
      expect(historial1.length, 2);
      expect(historial1.every((e) => e.ganadoId == id1), isTrue);

      final historial2 = await repo.getHistorial(id2).first;
      expect(historial2.length, 1);
      expect(historial2.single.producto, 'Brucelosis');
    });
  });

  group('saludHistorialLoteProvider', () {
    test('returns only batch events for an animal', () async {
      final id1 = await crearAnimal(nombre: 'Luna');
      final repo = SaludRepository(db.saludDao);

      // Individual event
      await repo.registrarEvento(
        ganadoId: id1,
        fecha: DateTime(2026, 5, 1),
        tipo: 'Vacuna',
        producto: 'Individual',
      );

      // Batch event
      await repo.registrarEventoLote(
        ganadoIds: [id1],
        fecha: DateTime(2026, 5, 2),
        tipo: 'Vacuna',
        producto: 'Lote',
      );

      final loteHistorial = await repo.getHistorialLote(id1).first;
      expect(loteHistorial.length, 1);
      expect(loteHistorial.single.producto, 'Lote');
      expect(loteHistorial.single.esLote, isTrue);
    });
  });

  group('obtenerAlertasPendientes (alert-related logic)', () {
    test('generates alerts for upcoming vaccines with proximaDosis', () async {
      final id1 = await crearAnimal(nombre: 'Luna');
      final repo = SaludRepository(db.saludDao);

      final proxima = DateTime.now().add(const Duration(days: 10));
      await repo.registrarEvento(
        ganadoId: id1,
        fecha: DateTime(2026, 5, 1),
        tipo: 'Vacuna',
        producto: 'Clostridial',
        proximaDosis: proxima,
      );

      final alertas = await repo.obtenerAlertasPendientes();
      expect(alertas.isNotEmpty, isTrue);
      expect(
        alertas.any((a) => a.producto == 'Clostridial'),
        isTrue,
      );
      expect(
        alertas.any((a) => a.tipo == SaludAlertTipo.vacunaPendiente),
        isTrue,
      );
    });

    test('generates vencida alert for overdue vaccine', () async {
      final id1 = await crearAnimal(nombre: 'Luna');
      final repo = SaludRepository(db.saludDao);

      final proxima = DateTime.now().subtract(const Duration(days: 5));
      await repo.registrarEvento(
        ganadoId: id1,
        fecha: DateTime.now().subtract(const Duration(days: 35)),
        tipo: 'Vacuna',
        producto: 'Rabies',
        proximaDosis: proxima,
      );

      final alertas = await repo.obtenerAlertasPendientes();
      expect(alertas.isNotEmpty, isTrue);
      final rabiesAlert = alertas.firstWhere(
        (a) => a.producto == 'Rabies',
      );
      expect(rabiesAlert.tipo, SaludAlertTipo.vacunaVencida);
    });

    test('batch alerts group multiple animals together', () async {
      final id1 = await crearAnimal(nombre: 'Luna');
      final id2 = await crearAnimal(nombre: 'Brisa');
      final repo = SaludRepository(db.saludDao);

      final proxima = DateTime.now().add(const Duration(days: 7));
      await repo.registrarEventoLote(
        ganadoIds: [id1, id2],
        fecha: DateTime(2026, 5, 1),
        tipo: 'Vacuna',
        producto: 'Clostridial',
        proximaDosis: proxima,
      );

      final alertas = await repo.obtenerAlertasPendientes();
      expect(alertas.isNotEmpty, isTrue);
      final loteAlert = alertas.firstWhere(
        (a) => a.producto == 'Clostridial',
      );
      expect(loteAlert.esLote, isTrue);
      expect(loteAlert.ganadoIds.length, 2);
      expect(loteAlert.ganadoIds.contains(id1), isTrue);
      expect(loteAlert.ganadoIds.contains(id2), isTrue);
    });

    test('no alerts when no proximaDosis is set', () async {
      final id1 = await crearAnimal(nombre: 'Luna');
      final repo = SaludRepository(db.saludDao);

      await repo.registrarEvento(
        ganadoId: id1,
        fecha: DateTime(2026, 5, 1),
        tipo: 'Vacuna',
        producto: 'Clostridial',
        // no proximaDosis
      );

      final alertas = await repo.obtenerAlertasPendientes();
      expect(alertas.isEmpty, isTrue);
    });

    test('urgent alerts when proximaDosis is within 3 days', () async {
      final id1 = await crearAnimal(nombre: 'Luna');
      final repo = SaludRepository(db.saludDao);

      final proxima = DateTime.now().add(const Duration(days: 2));
      await repo.registrarEvento(
        ganadoId: id1,
        fecha: DateTime.now().subtract(const Duration(days: 30)),
        tipo: 'Vacuna',
        producto: 'Urgent',
        proximaDosis: proxima,
      );

      final alertas = await repo.obtenerAlertasPendientes();
      expect(alertas.isNotEmpty, isTrue);
      final alert = alertas.firstWhere((a) => a.producto == 'Urgent');
      expect(alert.esUrgente, isTrue);
    });
  });

  group('ganadoAgrupadoBatchProvider', () {
    test('groups active animals by type for batch operations', () async {
      final data = [
        _ganado(id: 1, tipo: 'toro', estado: 'activo'),
        _ganado(id: 2, tipo: 'vaca', estado: 'activo'),
        _ganado(id: 3, tipo: 'vaca', estado: 'activo'),
        _ganado(id: 4, tipo: 'becerra', estado: 'activo'),
        _ganado(id: 5, tipo: 'vaca', estado: 'vendido'),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      final grouped = container.read(ganadoAgrupadoBatchProvider);
      expect(grouped['Toros']?.length, 1);
      expect(grouped['Vacas']?.length, 2);
      expect(grouped['Becerras']?.length, 1);
      // vendido animal should not appear
      final allGrouped = grouped.values.expand((list) => list).toList();
      expect(allGrouped.length, 4);
    });

    test('returns empty groups when no active animals', () async {
      final data = [
        _ganado(id: 1, tipo: 'vaca', estado: 'vendido'),
      ];

      final container = ProviderContainer(
        overrides: [
          allGanadoProvider.overrideWith((ref) => Stream.value(data)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allGanadoProvider.future);
      final grouped = container.read(ganadoAgrupadoBatchProvider);
      final total = grouped.values.expand((list) => list).toList();
      expect(total.isEmpty, isTrue);
    });
  });

  group('eventoTipoToTitulo', () {
    test('maps tipo strings correctly', () {
      final repo = SaludRepository(db.saludDao);
      expect(repo.eventoTipoToTitulo('vacuna'), 'Vacuna');
      expect(repo.eventoTipoToTitulo('Vacuna'), 'Vacuna');
      expect(repo.eventoTipoToTitulo('desparasitacion'), 'Desparasitación');
      expect(repo.eventoTipoToTitulo('desparasitación'), 'Desparasitación');
      expect(repo.eventoTipoToTitulo('vitamina'), 'Vitamina');
      expect(repo.eventoTipoToTitulo('tratamiento'), 'Tratamiento');
      expect(repo.eventoTipoToTitulo('otro'), 'otro');
      expect(repo.eventoTipoToTitulo(''), 'Vacuna');
    });
  });

  group('SaludAlert model', () {
    test('alert properties are set correctly', () {
      final alert = SaludAlert(
        titulo: 'Test',
        descripcion: 'Desc',
        fecha: DateTime(2026, 5, 1),
        tipo: SaludAlertTipo.vacunaPendiente,
        alertKey: 'test:1',
        esUrgente: true,
        ganadoIds: [1, 2, 3],
        ganadoId: null,
        esLote: true,
        dismissible: true,
        producto: 'Clostridial',
      );

      expect(alert.titulo, 'Test');
      expect(alert.esUrgente, isTrue);
      expect(alert.esLote, isTrue);
      expect(alert.dismissible, isTrue);
      expect(alert.ganadoIds.length, 3);
      expect(alert.ganadoId, isNull);
      expect(alert.producto, 'Clostridial');
    });

    test('default values are correct', () {
      final alert = SaludAlert(
        titulo: 'Test',
        descripcion: 'Desc',
        fecha: DateTime(2026, 5, 1),
        tipo: SaludAlertTipo.vacunaPendiente,
        alertKey: 'test:1',
        esUrgente: false,
      );

      expect(alert.dismissible, isFalse);
      expect(alert.ganadoIds, isEmpty);
      expect(alert.notificationIds, isEmpty);
      expect(alert.esLote, isFalse);
      expect(alert.tipoSanitario, isNull);
      expect(alert.producto, isNull);
    });
  });
}

GanadoData _ganado({
  required int id,
  required String tipo,
  String estado = 'activo',
}) {
  return GanadoData(
    id: id,
    numeroArete: null,
    nombre: null,
    sexo: tipo == 'vaca' || tipo == 'becerra' ? 'hembra' : 'macho',
    tipo: tipo,
    color: null,
    fechaNacimiento: null,
    estado: estado,
    fechaRegistro: DateTime(2026, 1, 1),
    imagenUrl: null,
    notas: null,
    madreId: null,
    padreId: null,
    padreNombre: null,
    areteBoton: false,
    areteBandera: false,
    raza: null,
  );
}
