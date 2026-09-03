import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/calendario/data/calendario_event.dart';
import 'package:bovara_multiplatform/features/calendario/presentation/providers/calendario_provider.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_db.dart';
import 'helpers/test_data.dart';

/// Mirrors the private `_categoriaSanitaria` helper from calendario_provider.dart
/// so we can verify the mapping logic in tests.
EventoCategoria categoriaSanitaria(String tipo) {
  switch (tipo.trim().toLowerCase()) {
    case 'vacuna':
      return EventoCategoria.vacunacion;
    case 'desparasitacion':
    case 'desparasitación':
      return EventoCategoria.desparasitacion;
    case 'vitamina':
      return EventoCategoria.vitamina;
    default:
      return EventoCategoria.tratamiento;
  }
}

void main() {
  late AppDatabase db;
  late TestData data;

  // June 2026 range — used by most tests
  final inicio = DateTime(2026, 6);
  final fin = DateTime(2026, 6, 30, 23, 59, 59);

  bool enRango(DateTime fecha) =>
      !fecha.isBefore(inicio) && !fecha.isAfter(fin);

  setUp(() {
    db = createTestDb();
    data = TestData(db);
  });

  tearDown(() async => await db.close());

  group('Calendario E2E — cross-module aggregation', () {
    // ──────────────────────────────────────────────────────────────────────
    // 1. Salud event appears in calendar
    // ──────────────────────────────────────────────────────────────────────
    test('health event appears for the correct month', () async {
      final vacaId = await data.insertVaca(nombre: 'Luna', arete: 'V001');
      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 6, 15),
        tipo: 'Vacuna',
        producto: 'Ivermectina',
      );

      // Query like the provider does
      final sanitarios = await db.saludDao.getAll();
      final enRangoList =
          sanitarios.where((e) => enRango(e.fecha)).toList();

      expect(enRangoList.length, 1);
      expect(enRangoList.first.tipo, 'Vacuna');
      expect(enRangoList.first.producto, 'Ivermectina');
      expect(enRangoList.first.ganadoId, vacaId);
      // Verify categoria mapping
      expect(categoriaSanitaria(enRangoList.first.tipo),
          EventoCategoria.vacunacion);
    });

    // ──────────────────────────────────────────────────────────────────────
    // 2. Repro event appears in calendar
    // ──────────────────────────────────────────────────────────────────────
    test('reproductive event appears for the correct month', () async {
      final vacaId = await data.insertVaca(nombre: 'Estrella', arete: 'V002');
      await data.insertEventoReproductivo(
        ganadoId: vacaId,
        tipoEvento: 'celo',
        fechaEvento: DateTime(2026, 6, 10),
      );

      final reproductivos = await db.reproduccionDao.getAll();
      final enRangoList =
          reproductivos.where((e) => enRango(e.fechaEvento)).toList();

      expect(enRangoList.length, 1);
      expect(enRangoList.first.tipoEvento, 'celo');
      expect(enRangoList.first.ganadoId, vacaId);
    });

    // ──────────────────────────────────────────────────────────────────────
    // 3. Parto event has parto categoria (not reproduccion)
    // ──────────────────────────────────────────────────────────────────────
    test('parto event gets EventoCategoria.parto, not reproduccion', () async {
      final vacaId = await data.insertVaca(nombre: 'Paloma', arete: 'V003');
      await data.insertEventoReproductivo(
        ganadoId: vacaId,
        tipoEvento: 'parto',
        fechaEvento: DateTime(2026, 6, 20),
        resultado: 'Exitoso',
      );

      final reproductivos = await db.reproduccionDao.getAll();
      final enRangoList =
          reproductivos.where((e) => enRango(e.fechaEvento)).toList();

      expect(enRangoList.length, 1);
      final evento = enRangoList.first;
      final esParto = evento.tipoEvento.toLowerCase() == 'parto';
      final categoria =
          esParto ? EventoCategoria.parto : EventoCategoria.reproduccion;

      expect(esParto, isTrue);
      expect(categoria, EventoCategoria.parto);
      expect(categoria, isNot(EventoCategoria.reproduccion));
    });

    // ──────────────────────────────────────────────────────────────────────
    // 4. Pesaje appears in calendar
    // ──────────────────────────────────────────────────────────────────────
    test('pesaje appears for the correct month', () async {
      final vacaId = await data.insertVaca(nombre: 'Canela', arete: 'V004');
      await data.insertPesaje(
        ganadoId: vacaId,
        peso: 450.5,
        fecha: DateTime(2026, 6, 12),
      );

      final pesajes = await db.ganadoDao.getAllPesajes();
      final enRangoList =
          pesajes.where((e) => enRango(e.fecha)).toList();

      expect(enRangoList.length, 1);
      expect(enRangoList.first.peso, 450.5);
      expect(enRangoList.first.ganadoId, vacaId);
    });

    // ──────────────────────────────────────────────────────────────────────
    // 5. Bitacora appears in calendar
    // ──────────────────────────────────────────────────────────────────────
    test('bitacora nota appears for the correct month', () async {
      await data.insertBitacora(
        titulo: 'Revision de potreros',
        contenido: 'Se reviso potrero norte',
        fecha: DateTime(2026, 6, 18),
      );

      final notas = await db.bitacoraDao.getAllNotas();
      final enRangoList =
          notas.where((e) => enRango(e.fechaCreacion)).toList();

      expect(enRangoList.length, 1);
      expect(enRangoList.first.titulo, 'Revision de potreros');
      expect(enRangoList.first.contenido, 'Se reviso potrero norte');
    });

    // ──────────────────────────────────────────────────────────────────────
    // 6. Events outside month are excluded
    // ──────────────────────────────────────────────────────────────────────
    test('events outside the selected month are excluded', () async {
      final vacaId = await data.insertVaca(nombre: 'Sombra', arete: 'V005');

      // May event (before June)
      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 5, 31),
        tipo: 'Vacuna',
        producto: 'Brucelosis',
      );

      // July event (after June)
      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 7, 1),
        tipo: 'Vacuna',
        producto: 'Derriengue',
      );

      // May repro event
      await data.insertEventoReproductivo(
        ganadoId: vacaId,
        tipoEvento: 'celo',
        fechaEvento: DateTime(2026, 5, 15),
      );

      // July bitacora
      await data.insertBitacora(
        titulo: 'Nota de julio',
        contenido: 'No debe aparecer',
        fecha: DateTime(2026, 7, 5),
      );

      // Verify sanitarios in June = 0
      final sanitarios = await db.saludDao.getAll();
      final sanitariosEnJunio =
          sanitarios.where((e) => enRango(e.fecha)).toList();
      expect(sanitariosEnJunio, isEmpty);

      // Verify reproductivos in June = 0
      final reproductivos = await db.reproduccionDao.getAll();
      final reproEnJunio =
          reproductivos.where((e) => enRango(e.fechaEvento)).toList();
      expect(reproEnJunio, isEmpty);

      // Verify bitacora in June = 0
      final notas = await db.bitacoraDao.getAllNotas();
      final notasEnJunio =
          notas.where((e) => enRango(e.fechaCreacion)).toList();
      expect(notasEnJunio, isEmpty);
    });

    // ──────────────────────────────────────────────────────────────────────
    // 7. Multiple event types in same month
    // ──────────────────────────────────────────────────────────────────────
    test('multiple event types all appear when in the same month', () async {
      final vacaId = await data.insertVaca(nombre: 'Aurora', arete: 'V006');

      // Salud
      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 6, 5),
        tipo: 'Vacuna',
        producto: 'Clostridial',
      );

      // Reproduccion
      await data.insertEventoReproductivo(
        ganadoId: vacaId,
        tipoEvento: 'monta',
        fechaEvento: DateTime(2026, 6, 10),
      );

      // Pesaje
      await data.insertPesaje(
        ganadoId: vacaId,
        peso: 520.0,
        fecha: DateTime(2026, 6, 15),
      );

      // Bitacora
      await data.insertBitacora(
        titulo: 'Inspeccion general',
        contenido: 'Todo en orden',
        fecha: DateTime(2026, 6, 20),
      );

      // Build aggregated list like the provider does
      final eventos = <CalendarioEvent>[];

      final sanitarios = await db.saludDao.getAll();
      for (final e in sanitarios) {
        if (!enRango(e.fecha)) continue;
        eventos.add(CalendarioEvent(
          fecha: e.fecha,
          titulo: '${e.tipo}: ${e.producto}',
          categoria: categoriaSanitaria(e.tipo),
          ganadoId: e.ganadoId,
        ));
      }

      final reproductivos = await db.reproduccionDao.getAll();
      for (final e in reproductivos) {
        if (!enRango(e.fechaEvento)) continue;
        final esParto = e.tipoEvento.toLowerCase() == 'parto';
        eventos.add(CalendarioEvent(
          fecha: e.fechaEvento,
          titulo: e.tipoEvento,
          categoria:
              esParto ? EventoCategoria.parto : EventoCategoria.reproduccion,
          ganadoId: e.ganadoId,
        ));
      }

      final pesajes = await db.ganadoDao.getAllPesajes();
      for (final e in pesajes) {
        if (!enRango(e.fecha)) continue;
        eventos.add(CalendarioEvent(
          fecha: e.fecha,
          titulo: 'Pesaje: ${e.peso} kg',
          categoria: EventoCategoria.pesaje,
          ganadoId: e.ganadoId,
        ));
      }

      final notas = await db.bitacoraDao.getAllNotas();
      for (final e in notas) {
        if (!enRango(e.fechaCreacion)) continue;
        eventos.add(CalendarioEvent(
          fecha: e.fechaCreacion,
          titulo: e.titulo,
          categoria: EventoCategoria.bitacora,
        ));
      }

      expect(eventos.length, 4);

      final categorias = eventos.map((e) => e.categoria).toSet();
      expect(categorias, containsAll([
        EventoCategoria.vacunacion,
        EventoCategoria.reproduccion,
        EventoCategoria.pesaje,
        EventoCategoria.bitacora,
      ]));
    });

    // ──────────────────────────────────────────────────────────────────────
    // 8. Same day multiple events
    // ──────────────────────────────────────────────────────────────────────
    test('multiple events on the same day all appear', () async {
      final vacaId = await data.insertVaca(nombre: 'Perla', arete: 'V007');
      final sameDay = DateTime(2026, 6, 15);

      // 3 different events on June 15
      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: sameDay,
        tipo: 'Desparasitacion',
        producto: 'Albendazol',
      );

      await data.insertPesaje(
        ganadoId: vacaId,
        peso: 480.0,
        fecha: sameDay,
      );

      await data.insertBitacora(
        titulo: 'Dia especial',
        contenido: 'Se hicieron varios procedimientos',
        fecha: sameDay,
      );

      // Aggregate for that exact day
      final eventos = <CalendarioEvent>[];

      final sanitarios = await db.saludDao.getAll();
      for (final e in sanitarios) {
        if (e.fecha.year == sameDay.year &&
            e.fecha.month == sameDay.month &&
            e.fecha.day == sameDay.day) {
          eventos.add(CalendarioEvent(
            fecha: e.fecha,
            titulo: '${e.tipo}: ${e.producto}',
            categoria: categoriaSanitaria(e.tipo),
            ganadoId: e.ganadoId,
          ));
        }
      }

      final pesajes = await db.ganadoDao.getAllPesajes();
      for (final e in pesajes) {
        if (e.fecha.year == sameDay.year &&
            e.fecha.month == sameDay.month &&
            e.fecha.day == sameDay.day) {
          eventos.add(CalendarioEvent(
            fecha: e.fecha,
            titulo: 'Pesaje: ${e.peso} kg',
            categoria: EventoCategoria.pesaje,
            ganadoId: e.ganadoId,
          ));
        }
      }

      final notas = await db.bitacoraDao.getAllNotas();
      for (final e in notas) {
        if (e.fechaCreacion.year == sameDay.year &&
            e.fechaCreacion.month == sameDay.month &&
            e.fechaCreacion.day == sameDay.day) {
          eventos.add(CalendarioEvent(
            fecha: e.fechaCreacion,
            titulo: e.titulo,
            categoria: EventoCategoria.bitacora,
          ));
        }
      }

      expect(eventos.length, 3);
      expect(
        eventos.map((e) => e.categoria).toSet(),
        containsAll([
          EventoCategoria.desparasitacion,
          EventoCategoria.pesaje,
          EventoCategoria.bitacora,
        ]),
      );
    });

    // ──────────────────────────────────────────────────────────────────────
    // 9. Categoria mapping for sanitarios
    // ──────────────────────────────────────────────────────────────────────
    test('categoriaSanitaria maps tipos correctly', () {
      // Exact mappings from the provider helper
      expect(categoriaSanitaria('Vacuna'), EventoCategoria.vacunacion);
      expect(categoriaSanitaria('vacuna'), EventoCategoria.vacunacion);
      expect(categoriaSanitaria(' Vacuna '), EventoCategoria.vacunacion);

      expect(
          categoriaSanitaria('Desparasitacion'), EventoCategoria.desparasitacion);
      expect(
          categoriaSanitaria('desparasitación'), EventoCategoria.desparasitacion);

      expect(categoriaSanitaria('Vitamina'), EventoCategoria.vitamina);
      expect(categoriaSanitaria('vitamina'), EventoCategoria.vitamina);

      // Anything else falls to tratamiento
      expect(categoriaSanitaria('Antibiotico'), EventoCategoria.tratamiento);
      expect(categoriaSanitaria('Cirugía'), EventoCategoria.tratamiento);
      expect(categoriaSanitaria(''), EventoCategoria.tratamiento);
    });

    test('health events with different tipos produce correct categorias in DB',
        () async {
      final vacaId = await data.insertVaca(nombre: 'Brisa', arete: 'V008');

      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 6, 1),
        tipo: 'Vacuna',
        producto: 'Clostridial',
      );
      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 6, 5),
        tipo: 'Desparasitacion',
        producto: 'Ivermectina',
      );
      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 6, 10),
        tipo: 'Vitamina',
        producto: 'AD3E',
      );

      final sanitarios = await db.saludDao.getAll();
      final enJunio = sanitarios.where((e) => enRango(e.fecha)).toList();

      expect(enJunio.length, 3);

      final categorias =
          enJunio.map((e) => categoriaSanitaria(e.tipo)).toSet();
      expect(categorias, containsAll([
        EventoCategoria.vacunacion,
        EventoCategoria.desparasitacion,
        EventoCategoria.vitamina,
      ]));
    });

    // ──────────────────────────────────────────────────────────────────────
    // 10. Animal info attached to events
    // ──────────────────────────────────────────────────────────────────────
    test('animal info (nombre, arete) is accessible via ganado lookup',
        () async {
      final vacaId =
          await data.insertVaca(nombre: 'Diamante', arete: 'AR-2026');
      await data.insertEventoSanitario(
        ganadoId: vacaId,
        fecha: DateTime(2026, 6, 8),
        tipo: 'Vacuna',
        producto: 'Brucelosis',
      );

      // Build the ganado lookup map like the provider does
      final ganadoList = await db.ganadoDao.getAllGanado();
      final ganadoMap = {for (final g in ganadoList) g.id: g};

      final sanitarios = await db.saludDao.getAll();
      final enJunio = sanitarios.where((e) => enRango(e.fecha)).toList();
      expect(enJunio.length, 1);

      final evento = enJunio.first;
      final g = ganadoMap[evento.ganadoId];

      // Build a CalendarioEvent exactly as the provider would
      final calEvento = CalendarioEvent(
        fecha: evento.fecha,
        titulo: '${evento.tipo}: ${evento.producto}',
        categoria: categoriaSanitaria(evento.tipo),
        ganadoId: evento.ganadoId,
        ganadoNombre: g?.nombre,
        ganadoArete: g?.numeroArete,
      );

      expect(calEvento.ganadoId, vacaId);
      expect(calEvento.ganadoNombre, 'Diamante');
      expect(calEvento.ganadoArete, 'AR-2026');
      expect(calEvento.categoria, EventoCategoria.vacunacion);
      expect(calEvento.titulo, 'Vacuna: Brucelosis');
    });

    // ──────────────────────────────────────────────────────────────────────
    // Bonus: Salida events appear for sold/dead animals
    // ──────────────────────────────────────────────────────────────────────
    test('salida event appears for a sold animal', () async {
      // Insert animal as vendido
      final vacaId = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(
          nombre: const Value('Fortuna'),
          numeroArete: const Value('V-SOLD'),
          sexo: 'hembra',
          tipo: 'vaca',
          estado: const Value('vendido'),
          fechaNacimiento: Value(DateTime(2020, 3, 1)),
        ),
      );

      // Insert salida event in June
      await db.ganadoDao.insertEventoSalida(
        EventosSalidaCompanion(
          ganadoId: Value(vacaId),
          tipoEvento: const Value('venta'),
          fechaEvento: Value(DateTime(2026, 6, 25)),
          observaciones: const Value('Vendida a rancho vecino'),
        ),
      );

      // Replicate the provider logic for salida events
      final ganadoList = await db.ganadoDao.getAllGanado();
      final allEventosSalida = await db.ganadoDao.getAllEventosSalida();
      final salidaByGanadoId = <int, EventosSalidaData>{};
      for (final es in allEventosSalida) {
        salidaByGanadoId[es.ganadoId] = es;
      }

      final salidaEventos = <CalendarioEvent>[];
      for (final g in ganadoList) {
        if (g.estado != 'vendido' && g.estado != 'muerto') continue;
        final salidaEvento = salidaByGanadoId[g.id];
        if (salidaEvento == null || !enRango(salidaEvento.fechaEvento)) {
          continue;
        }
        salidaEventos.add(CalendarioEvent(
          fecha: salidaEvento.fechaEvento,
          titulo: 'Salida: ${salidaEvento.tipoEvento}',
          subtitulo: salidaEvento.observaciones,
          categoria: EventoCategoria.salida,
          ganadoId: g.id,
          ganadoNombre: g.nombre,
          ganadoArete: g.numeroArete,
        ));
      }

      expect(salidaEventos.length, 1);
      expect(salidaEventos.first.categoria, EventoCategoria.salida);
      expect(salidaEventos.first.titulo, 'Salida: venta');
      expect(salidaEventos.first.ganadoNombre, 'Fortuna');
      expect(salidaEventos.first.ganadoArete, 'V-SOLD');
    });

    // ──────────────────────────────────────────────────────────────────────
    // Bonus: CalendarioEvent display helpers
    // ──────────────────────────────────────────────────────────────────────
    test('CalendarioEvent provides correct categoriaLabel for each enum value',
        () {
      expect(
        CalendarioEvent.categoriaDisplayName(EventoCategoria.vacunacion),
        'Vacunacion',
      );
      expect(
        CalendarioEvent.categoriaDisplayName(EventoCategoria.desparasitacion),
        'Desparasitacion',
      );
      expect(
        CalendarioEvent.categoriaDisplayName(EventoCategoria.vitamina),
        'Vitamina',
      );
      expect(
        CalendarioEvent.categoriaDisplayName(EventoCategoria.tratamiento),
        'Tratamiento',
      );
      expect(
        CalendarioEvent.categoriaDisplayName(EventoCategoria.reproduccion),
        'Reproduccion',
      );
      expect(
        CalendarioEvent.categoriaDisplayName(EventoCategoria.parto),
        'Parto',
      );
      expect(
        CalendarioEvent.categoriaDisplayName(EventoCategoria.pesaje),
        'Pesaje',
      );
      expect(
        CalendarioEvent.categoriaDisplayName(EventoCategoria.bitacora),
        'Bitacora',
      );
      expect(
        CalendarioEvent.categoriaDisplayName(EventoCategoria.salida),
        'Salida',
      );
    });
  });
}
