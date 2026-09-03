import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:bovara_multiplatform/features/produccion/data/produccion_repository.dart';
import 'package:bovara_multiplatform/features/produccion/domain/produccion_extensions.dart';
import 'package:bovara_multiplatform/features/produccion/presentation/providers/produccion_provider.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

ProduccionLecheData _orde({
  required int id,
  required DateTime fecha,
  required double litros,
  int? lactanciaId,
  int ganadoId = 10,
}) {
  return ProduccionLecheData(
    id: id,
    ganadoId: ganadoId,
    lactanciaId: lactanciaId,
    fecha: fecha,
    litros: litros,
  );
}

GanadoData _cria({
  required int id,
  required DateTime fechaNacimiento,
  String? nombre,
  String? arete,
}) {
  return GanadoData(
    id: id,
    numeroArete: arete ?? 'C$id',
    nombre: nombre,
    sexo: 'hembra',
    tipo: 'becerra',
    color: null,
    fechaNacimiento: fechaNacimiento,
    estado: 'activo',
    fechaRegistro: fechaNacimiento,
    imagenUrl: null,
    notas: null,
    madreId: 10,
    padreId: null,
    padreNombre: null,
    areteBoton: false,
    areteBandera: false,
    raza: null,
  );
}

EventosReproductivo _evento({
  required int id,
  required String tipo,
  required DateTime fecha,
}) {
  return EventosReproductivo(
    id: id,
    ganadoId: 10,
    tipoEvento: tipo,
    fechaEvento: fecha,
    resultado: null,
    fechaProbableParto: null,
    observaciones: null,
  );
}

void main() {
  group('LactanciaCalculo (calcularLactancia)', () {
    test('uses parto date as primary cycle cutoff', () {
      final parto = DateTime(2026, 3, 10);
      final registros = [
        _orde(id: 1, fecha: DateTime(2026, 3, 8), litros: 6),
        _orde(id: 2, fecha: DateTime(2026, 3, 11), litros: 7),
        _orde(id: 3, fecha: DateTime(2026, 3, 12), litros: 8),
      ];

      final data = registros.calcularLactancia(
        crias: const [],
        eventosReproductivos: [_evento(id: 1, tipo: 'parto', fecha: parto)],
      );

      expect(data.fechaInicioCiclo, parto);
      expect(data.registrosCiclo.length, 2);
      expect(data.registrosCiclo.first.id, 2);
      expect(data.nombreCria, 'Ultimo parto');
    });

    test('associates closest cria to parto by birth date', () {
      final parto = DateTime(2026, 3, 10);
      final registros = [
        _orde(id: 1, fecha: DateTime(2026, 3, 11), litros: 7),
      ];
      final crias = [
        _cria(
          id: 50,
          fechaNacimiento: DateTime(2026, 3, 9),
          nombre: 'Luna',
        ),
        _cria(
          id: 51,
          fechaNacimiento: DateTime(2026, 2, 1),
          nombre: 'Brisa',
        ),
      ];

      final data = registros.calcularLactancia(
        crias: crias,
        eventosReproductivos: [_evento(id: 1, tipo: 'parto', fecha: parto)],
      );

      expect(data.nombreCria, 'Luna');
    });

    test('uses most recent cria when no parto event exists', () {
      final registros = [
        _orde(id: 1, fecha: DateTime(2026, 1, 20), litros: 5),
        _orde(id: 2, fecha: DateTime(2026, 2, 5), litros: 7),
        _orde(id: 3, fecha: DateTime(2026, 2, 15), litros: 8),
      ];

      final cria = _cria(
        id: 50,
        fechaNacimiento: DateTime(2026, 2, 1),
        nombre: 'Luna',
      );
      final data = registros.calcularLactancia(
        crias: [cria],
        eventosReproductivos: const [],
      );

      expect(data.fechaInicioCiclo, cria.fechaNacimiento);
      expect(data.registrosCiclo.length, 2);
      expect(data.nombreCria, 'Luna');
    });

    test('returns all records when no crias and no parto', () {
      final registros = [
        _orde(id: 1, fecha: DateTime(2026, 1, 1), litros: 5),
        _orde(id: 2, fecha: DateTime(2026, 2, 1), litros: 7),
      ];

      final data = registros.calcularLactancia(
        crias: const [],
        eventosReproductivos: const [],
      );

      expect(data.fechaInicioCiclo, isNull);
      expect(data.registrosCiclo.length, 2);
      expect(data.registrosHistoricos.length, 2);
    });

    test('empty records return empty LactanciaData', () {
      final registros = <ProduccionLecheData>[];

      final data = registros.calcularLactancia(
        crias: const [],
        eventosReproductivos: const [],
      );

      expect(data.registrosCiclo, isEmpty);
      expect(data.registrosHistoricos, isEmpty);
      expect(data.fechaInicioCiclo, isNull);
    });

    test('uses arete when cria has no nombre', () {
      final registros = [
        _orde(id: 1, fecha: DateTime(2026, 2, 5), litros: 5),
      ];
      final cria = _cria(
        id: 50,
        fechaNacimiento: DateTime(2026, 2, 1),
        nombre: null,
        arete: 'A123',
      );

      final data = registros.calcularLactancia(
        crias: [cria],
        eventosReproductivos: const [],
      );

      expect(data.nombreCria, 'A123');
    });

    test('picks latest parto when multiple exist', () {
      final parto1 = DateTime(2026, 1, 10);
      final parto2 = DateTime(2026, 6, 10);
      final registros = [
        _orde(id: 1, fecha: DateTime(2026, 1, 15), litros: 5),
        _orde(id: 2, fecha: DateTime(2026, 6, 15), litros: 8),
      ];

      final data = registros.calcularLactancia(
        crias: const [],
        eventosReproductivos: [
          _evento(id: 1, tipo: 'parto', fecha: parto1),
          _evento(id: 2, tipo: 'parto', fecha: parto2),
        ],
      );

      // Should use the later parto
      expect(data.fechaInicioCiclo, parto2);
      expect(data.registrosCiclo.length, 1);
      expect(data.registrosCiclo.single.id, 2);
    });
  });

  group('LactanciaData model', () {
    test('holds all required fields', () {
      final data = LactanciaData(
        registrosCiclo: [],
        registrosHistoricos: [],
        fechaInicioCiclo: DateTime(2026, 3, 1),
        nombreCria: 'Luna',
        lactanciaId: 42,
      );

      expect(data.fechaInicioCiclo, DateTime(2026, 3, 1));
      expect(data.nombreCria, 'Luna');
      expect(data.lactanciaId, 42);
    });

    test('default values', () {
      final data = LactanciaData(
        registrosCiclo: [],
        registrosHistoricos: [],
      );

      expect(data.fechaInicioCiclo, isNull);
      expect(data.nombreCria, '');
      expect(data.lactanciaId, isNull);
    });
  });

  group('ProduccionRepository via database', () {
    late AppDatabase db;
    late ProduccionRepository prodRepo;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      prodRepo = ProduccionRepository(db.produccionDao);
    });

    tearDown(() async {
      await db.close();
    });

    Future<int> crearVaca({String? nombre}) {
      return db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: Value(nombre),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value(GanadoEstado.activo),
        ),
      );
    }

    test('registrarOrde inserts production record', () async {
      final ganadoId = await crearVaca(nombre: 'Luna');

      await prodRepo.registrarOrde(ganadoId, 5.5, DateTime(2026, 5, 1));

      final historial = await prodRepo.getHistorial(ganadoId).first;
      expect(historial.length, 1);
      expect(historial.single.litros, 5.5);
      expect(historial.single.ganadoId, ganadoId);
    });

    test('getHistorial returns records for specific animal', () async {
      final id1 = await crearVaca(nombre: 'Luna');
      final id2 = await crearVaca(nombre: 'Brisa');

      await prodRepo.registrarOrde(id1, 5.0, DateTime(2026, 5, 1));
      await prodRepo.registrarOrde(id1, 6.0, DateTime(2026, 5, 2));
      await prodRepo.registrarOrde(id2, 4.0, DateTime(2026, 5, 1));

      final historial1 = await prodRepo.getHistorial(id1).first;
      expect(historial1.length, 2);

      final historial2 = await prodRepo.getHistorial(id2).first;
      expect(historial2.length, 1);
    });

    test('eliminarRegistro removes a production record', () async {
      final ganadoId = await crearVaca(nombre: 'Luna');

      await prodRepo.registrarOrde(ganadoId, 5.0, DateTime(2026, 5, 1));
      var historial = await prodRepo.getHistorial(ganadoId).first;
      expect(historial.length, 1);

      await prodRepo.eliminarRegistro(historial.single.id);
      historial = await prodRepo.getHistorial(ganadoId).first;
      expect(historial, isEmpty);
    });

    test('actualizarRegistro updates litros and fecha', () async {
      final ganadoId = await crearVaca(nombre: 'Luna');

      await prodRepo.registrarOrde(ganadoId, 5.0, DateTime(2026, 5, 1));
      var historial = await prodRepo.getHistorial(ganadoId).first;
      final recordId = historial.single.id;

      await prodRepo.actualizarRegistro(
        id: recordId,
        litros: 8.0,
        fecha: DateTime(2026, 5, 2),
      );

      historial = await prodRepo.getHistorial(ganadoId).first;
      expect(historial.single.litros, 8.0);
      expect(historial.single.fecha, DateTime(2026, 5, 2));
    });

    test('lactancia is auto-created when registering production', () async {
      final ganadoId = await crearVaca(nombre: 'Luna');

      await prodRepo.registrarOrde(ganadoId, 5.0, DateTime(2026, 5, 1));

      final lactancias = await prodRepo.getLactanciasOnce(ganadoId);
      expect(lactancias.isNotEmpty, isTrue);
    });

    test('cerrarLactancia sets fechaFin on lactancia', () async {
      final ganadoId = await crearVaca(nombre: 'Luna');

      await prodRepo.registrarOrde(ganadoId, 5.0, DateTime(2026, 5, 1));
      final lactancias = await prodRepo.getLactanciasOnce(ganadoId);
      final lactanciaId = lactancias.first.id;

      await prodRepo.cerrarLactancia(
        lactanciaId: lactanciaId,
        fechaFin: DateTime(2026, 8, 1),
      );

      final updated = await prodRepo.getLactanciasOnce(ganadoId);
      expect(updated.first.fechaFin, isNotNull);
    });
  });
}
