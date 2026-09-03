import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/ganado/data/ganado_repository_impl.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:bovara_multiplatform/features/salud/data/salud_repository.dart';
import 'package:bovara_multiplatform/features/reproduccion/data/reproduccion_repository.dart';
import 'package:bovara_multiplatform/features/produccion/data/produccion_repository.dart';
import 'package:bovara_multiplatform/features/bitacora/data/bitacora_repository.dart';
import 'package:bovara_multiplatform/features/bitacora/data/auto_bitacora_logger.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/fake_image_service.dart';
import 'helpers/test_db.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late GanadoRepository ganadoRepo;
  late SaludRepository saludRepo;
  late ReproduccionRepository reproRepo;
  late ProduccionRepository produccionRepo;
  late BitacoraRepository bitacoraRepo;
  late AutoBitacoraLogger autoLogger;

  setUp(() {
    db = createTestDb();
    autoLogger = AutoBitacoraLogger(db);
    ganadoRepo = GanadoRepository(
      db.ganadoDao,
      FakeImageService(),
      autoBitacoraLogger: autoLogger,
    );
    saludRepo = SaludRepository(db.saludDao, autoBitacoraLogger: autoLogger);
    reproRepo = ReproduccionRepository(db.reproduccionDao, autoBitacoraLogger: autoLogger);
    produccionRepo = ProduccionRepository(db.produccionDao);
    bitacoraRepo = BitacoraRepository(db.bitacoraDao);
  });

  tearDown(() async => await db.close());

  test('The Full Ranch Lifecycle - from ranch setup through sale', () async {
    // ---------------------------------------------------------------
    // STEP 1: Ranch setup - Register a toro and 3 vacas
    // ---------------------------------------------------------------

    await ganadoRepo.saveGanado(
      nombre: 'El Rey',
      numeroArete: 'T001',
      sexo: 'macho',
      tipo: 'toro',
      raza: 'Brahman',
      fechaNacimiento: DateTime(2020, 3, 10),
    );

    await ganadoRepo.saveGanado(
      nombre: 'Luna',
      numeroArete: 'V001',
      sexo: 'hembra',
      tipo: 'vaca',
      raza: 'Holstein',
      fechaNacimiento: DateTime(2021, 5, 20),
    );

    await ganadoRepo.saveGanado(
      nombre: 'Estrella',
      numeroArete: 'V002',
      sexo: 'hembra',
      tipo: 'vaca',
      raza: 'Jersey',
      fechaNacimiento: DateTime(2021, 8, 12),
    );

    await ganadoRepo.saveGanado(
      nombre: 'Paloma',
      numeroArete: 'V003',
      sexo: 'hembra',
      tipo: 'vaca',
      raza: 'Simmental',
      fechaNacimiento: DateTime(2022, 1, 5),
    );

    // Verify: 4 animals, all activo
    final setupAnimals = await ganadoRepo.getAllGanado().first;
    expect(setupAnimals, hasLength(4), reason: 'Step 1: should have 4 animals');
    for (final animal in setupAnimals) {
      expect(animal.estado, GanadoEstado.activo,
          reason: 'Step 1: all animals should be activo');
    }

    // Capture IDs for subsequent steps
    final toro = await ganadoRepo.getGanadoByArete('T001');
    final luna = await ganadoRepo.getGanadoByArete('V001');
    final estrella = await ganadoRepo.getGanadoByArete('V002');
    final paloma = await ganadoRepo.getGanadoByArete('V003');

    expect(toro, isNotNull);
    expect(luna, isNotNull);
    expect(estrella, isNotNull);
    expect(paloma, isNotNull);

    final toroId = toro!.id;
    final lunaId = luna!.id;
    final estrellaId = estrella!.id;
    final palomaId = paloma!.id;

    expect(toro.nombre, 'El Rey');
    expect(luna.nombre, 'Luna');
    expect(estrella.nombre, 'Estrella');
    expect(paloma.nombre, 'Paloma');

    // ---------------------------------------------------------------
    // STEP 2: Initial health - Vaccinate all 3 vacas (lote event)
    // ---------------------------------------------------------------

    final fechaVacuna = DateTime(2026, 3, 1);

    await saludRepo.registrarEventoLote(
      ganadoIds: [lunaId, estrellaId, palomaId],
      fecha: fechaVacuna,
      tipo: 'vacuna',
      producto: 'Ivermectina',
      dosis: '5ml',
      observaciones: 'Vacunacion inicial del hato',
    );

    // Verify: each vaca has 1 health event via lote historial
    final lunaLote = await saludRepo.getHistorialLote(lunaId).first;
    final estrellaLote = await saludRepo.getHistorialLote(estrellaId).first;
    final palomaLote = await saludRepo.getHistorialLote(palomaId).first;

    expect(lunaLote, hasLength(1), reason: 'Step 2: Luna should have 1 lote health event');
    expect(estrellaLote, hasLength(1), reason: 'Step 2: Estrella should have 1 lote health event');
    expect(palomaLote, hasLength(1), reason: 'Step 2: Paloma should have 1 lote health event');

    expect(lunaLote.first.producto, 'Ivermectina');
    expect(lunaLote.first.tipo, 'vacuna');
    expect(lunaLote.first.esLote, isTrue);

    // ---------------------------------------------------------------
    // STEP 3: Initial pesajes - Weigh all animals
    // ---------------------------------------------------------------

    final fechaPesaje = DateTime(2026, 3, 5);

    await ganadoRepo.agregarPesaje(ganadoId: lunaId, peso: 450, fecha: fechaPesaje);
    await ganadoRepo.agregarPesaje(ganadoId: estrellaId, peso: 420, fecha: fechaPesaje);
    await ganadoRepo.agregarPesaje(ganadoId: palomaId, peso: 380, fecha: fechaPesaje);
    await ganadoRepo.agregarPesaje(ganadoId: toroId, peso: 650, fecha: fechaPesaje);

    // Verify: each has 1 pesaje record
    final lunaPesajes1 = await ganadoRepo.getPesajes(lunaId).first;
    final estrellaPesajes1 = await ganadoRepo.getPesajes(estrellaId).first;
    final palomaPesajes1 = await ganadoRepo.getPesajes(palomaId).first;
    final toroPesajes1 = await ganadoRepo.getPesajes(toroId).first;

    expect(lunaPesajes1, hasLength(1), reason: 'Step 3: Luna should have 1 pesaje');
    expect(estrellaPesajes1, hasLength(1), reason: 'Step 3: Estrella should have 1 pesaje');
    expect(palomaPesajes1, hasLength(1), reason: 'Step 3: Paloma should have 1 pesaje');
    expect(toroPesajes1, hasLength(1), reason: 'Step 3: El Rey should have 1 pesaje');

    expect(lunaPesajes1.first.peso, 450);
    expect(estrellaPesajes1.first.peso, 420);
    expect(palomaPesajes1.first.peso, 380);
    expect(toroPesajes1.first.peso, 650);

    // ---------------------------------------------------------------
    // STEP 4: Breeding - Register reproductive events for Luna
    //         celo -> servicio (monta) -> diagnostico gestacion
    // ---------------------------------------------------------------

    final fechaCelo = DateTime(2026, 3, 15);
    final fechaServicio = DateTime(2026, 3, 16);
    final fechaDiagnostico = DateTime(2026, 5, 1);
    final fechaProbableParto = DateTime(2026, 12, 24);

    // Celo detected
    await reproRepo.saveEvento(
      ganadoId: lunaId,
      tipoEvento: 'celo',
      fechaEvento: fechaCelo,
      observaciones: 'Celo detectado en la manana',
    );

    // Servicio (monta) with El Rey
    await reproRepo.saveEvento(
      ganadoId: lunaId,
      tipoEvento: 'monta',
      fechaEvento: fechaServicio,
      resultado: 'pendiente',
      fechaProbableParto: fechaProbableParto,
      observaciones: 'Servida con El Rey (T001)',
    );

    // Diagnostico de gestacion positivo
    await reproRepo.saveEvento(
      ganadoId: lunaId,
      tipoEvento: 'palpacion',
      fechaEvento: fechaDiagnostico,
      resultado: 'preñada',
      fechaProbableParto: fechaProbableParto,
      observaciones: 'Gestacion confirmada por palpacion',
    );

    // Verify: Luna has 3 reproductive events
    final lunaRepro = await reproRepo.getHistorial(lunaId).first;
    expect(lunaRepro, hasLength(3), reason: 'Step 4: Luna should have 3 reproductive events');

    final tiposRepro = lunaRepro.map((e) => e.tipoEvento).toSet();
    expect(tiposRepro, containsAll(['celo', 'monta', 'palpacion']));

    // ---------------------------------------------------------------
    // STEP 5: Milk production - Start lactancia for Estrella,
    //         register 3 daily production records
    // ---------------------------------------------------------------

    final fechaInicioLactancia = DateTime(2026, 7, 1);

    // Start lactancia
    final lactanciaId = await produccionRepo.iniciarLactanciaManual(
      ganadoId: estrellaId,
      fechaInicio: fechaInicioLactancia,
      nombreReferencia: 'Lactancia primavera',
      notas: 'Primer ciclo de ordena',
    );
    expect(lactanciaId, isPositive, reason: 'Step 5: lactancia should be created');

    // Register 3 production records on different dates
    final fechaOrde1 = DateTime(2026, 7, 2, 7, 0);
    final fechaOrde2 = DateTime(2026, 7, 3, 7, 0);
    final fechaOrde3 = DateTime(2026, 7, 4, 7, 0);

    await produccionRepo.registrarOrde(estrellaId, 8.0, fechaOrde1);
    await produccionRepo.registrarOrde(estrellaId, 7.5, fechaOrde2);
    await produccionRepo.registrarOrde(estrellaId, 9.0, fechaOrde3);

    // Verify: active lactancia
    final activaLactancia = await produccionRepo.getLactanciaActiva(estrellaId).first;
    expect(activaLactancia, isNotNull, reason: 'Step 5: Estrella should have an active lactancia');
    expect(activaLactancia!.estado, 'activa');

    // Verify: 3 production records
    final estrellaProduccion = await produccionRepo.getHistorial(estrellaId).first;
    expect(estrellaProduccion, hasLength(3),
        reason: 'Step 5: Estrella should have 3 production records');

    final litros = estrellaProduccion.map((r) => r.litros).toList();
    expect(litros, containsAll([8.0, 7.5, 9.0]));

    // ---------------------------------------------------------------
    // STEP 6: Parto - Luna gives birth, register the cria (Lucero)
    // ---------------------------------------------------------------

    final fechaParto = DateTime(2026, 12, 20);

    // Register parto event for Luna
    await reproRepo.saveEvento(
      ganadoId: lunaId,
      tipoEvento: 'parto',
      fechaEvento: fechaParto,
      resultado: 'exitoso',
      observaciones: 'Parto sin complicaciones, cria hembra',
    );

    // Register the cria as a becerra
    await ganadoRepo.saveGanado(
      nombre: 'Lucero',
      sexo: 'hembra',
      tipo: 'becerra',
      madreId: lunaId,
      padreId: toroId,
      fechaNacimiento: fechaParto,
      notas: 'Hija de Luna y El Rey',
    );

    // Verify: 5 total animals now
    final postPartoAnimals = await ganadoRepo.getAllGanado().first;
    expect(postPartoAnimals, hasLength(5), reason: 'Step 6: should have 5 animals after birth');

    // Find Lucero and verify lineage
    final lucero = postPartoAnimals.firstWhere((a) => a.nombre == 'Lucero');
    expect(lucero.madreId, lunaId, reason: 'Step 6: Lucero madreId should be Luna');
    expect(lucero.padreId, toroId, reason: 'Step 6: Lucero padreId should be El Rey');
    expect(lucero.tipo, 'becerra');
    expect(lucero.sexo, 'hembra');

    final luceroId = lucero.id;

    // ---------------------------------------------------------------
    // STEP 7: Growth tracking - Add pesajes for the becerra
    //         at birth, 1-month, and 2-month
    // ---------------------------------------------------------------

    final fechaNacimientoCria = DateTime(2026, 12, 20);
    final fecha1Mes = DateTime(2027, 1, 20);
    final fecha2Meses = DateTime(2027, 2, 20);

    await ganadoRepo.agregarPesaje(ganadoId: luceroId, peso: 35, fecha: fechaNacimientoCria);
    await ganadoRepo.agregarPesaje(ganadoId: luceroId, peso: 55, fecha: fecha1Mes);
    await ganadoRepo.agregarPesaje(ganadoId: luceroId, peso: 80, fecha: fecha2Meses);

    // Verify: becerra has 3 pesajes
    final luceroPesajes = await ganadoRepo.getPesajes(luceroId).first;
    expect(luceroPesajes, hasLength(3), reason: 'Step 7: Lucero should have 3 pesajes');

    final pesosLucero = luceroPesajes.map((p) => p.peso).toList();
    expect(pesosLucero, containsAll([35, 55, 80]));

    // ---------------------------------------------------------------
    // STEP 8: Second pesaje round - Re-weigh Luna after parto
    // ---------------------------------------------------------------

    final fechaPostParto = DateTime(2027, 1, 5);

    await ganadoRepo.agregarPesaje(ganadoId: lunaId, peso: 420, fecha: fechaPostParto);

    // Verify: Luna now has 2 pesajes
    final lunaPesajes2 = await ganadoRepo.getPesajes(lunaId).first;
    expect(lunaPesajes2, hasLength(2), reason: 'Step 8: Luna should have 2 pesajes');

    final pesosLuna = lunaPesajes2.map((p) => p.peso).toList();
    expect(pesosLuna, containsAll([450, 420]));

    // ---------------------------------------------------------------
    // STEP 9: Venta - Sell Paloma to Don Jose
    // ---------------------------------------------------------------

    await ganadoRepo.registrarSalida(
      ganadoId: palomaId,
      tipoEvento: SalidaTipoEvento.venta,
      fechaEvento: DateTime(2027, 2, 1),
      precioTotal: 15000,
      comprador: 'Don Jose',
      observaciones: 'Venta por necesidad de espacio',
    );

    // Verify: Paloma's estado is now vendido
    final palomaPost = await ganadoRepo.getGanadoById(palomaId).first;
    expect(palomaPost, isNotNull, reason: 'Step 9: Paloma should still exist');
    expect(palomaPost!.estado, GanadoEstado.vendido,
        reason: 'Step 9: Paloma estado should be vendido');

    // Verify: evento de salida exists
    final eventoSalida = await ganadoRepo.getEventoSalida(palomaId).first;
    expect(eventoSalida, isNotNull, reason: 'Step 9: Paloma should have a salida event');
    expect(eventoSalida!.tipoEvento, SalidaTipoEvento.venta);
    expect(eventoSalida.precioTotal, 15000);
    expect(eventoSalida.comprador, 'Don Jose');

    // Verify: getAllGanado still has 5, but active count is 4
    final postVentaAnimals = await ganadoRepo.getAllGanado().first;
    expect(postVentaAnimals, hasLength(5),
        reason: 'Step 9: total animals should still be 5');

    final activeCountPostVenta =
        postVentaAnimals.where((a) => a.estado == GanadoEstado.activo).length;
    expect(activeCountPostVenta, 4,
        reason: 'Step 9: active animals should be 4');

    // ---------------------------------------------------------------
    // STEP 10: Bitacora - Add manual journal entry, verify
    //          auto-generated entries from salida
    // ---------------------------------------------------------------

    await bitacoraRepo.saveNota(BitacoraCompanion(
      titulo: const Value('Dia productivo en el rancho'),
      contenido: const Value(
          'Dia productivo en el rancho. Se completaron todas las tareas.'),
      fechaCreacion: Value(DateTime(2027, 2, 1)),
    ));

    // Verify: bitacora has entries (manual + auto-generated from salida and lote vacuna)
    final notas = await bitacoraRepo.watchAllNotas().first;
    expect(notas.length, greaterThanOrEqualTo(1),
        reason: 'Step 10: bitacora should have at least the manual entry');

    // Verify the manual entry is present
    final manualNota = notas.where(
      (n) => n.titulo == 'Dia productivo en el rancho',
    );
    expect(manualNota, isNotEmpty,
        reason: 'Step 10: manual journal entry should be present');

    // Auto-generated entries (salida and/or vacunacion lote) may also be present.
    // The auto-logger creates entries for venta and for lote vaccination.
    // We just verify the total count is more than the manual one.
    final autoEntries = notas.where(
      (n) => n.titulo != 'Dia productivo en el rancho',
    );
    expect(autoEntries, isNotEmpty,
        reason:
            'Step 10: should have auto-generated bitacora entries from venta and/or lote vaccination');

    // ---------------------------------------------------------------
    // STEP 11: Final verification - Check the entire ranch state
    // ---------------------------------------------------------------

    // Total animals: 5
    final allAnimals = await ganadoRepo.getAllGanado().first;
    expect(allAnimals, hasLength(5), reason: 'Final: total animals should be 5');

    // Active animals: 4 (1 vendida)
    final activeAnimals =
        allAnimals.where((a) => a.estado == GanadoEstado.activo).toList();
    expect(activeAnimals, hasLength(4),
        reason: 'Final: active animals should be 4 (Paloma is vendida)');

    // Vendida: 1
    final vendidas =
        allAnimals.where((a) => a.estado == GanadoEstado.vendido).toList();
    expect(vendidas, hasLength(1), reason: 'Final: should have exactly 1 vendida');
    expect(vendidas.first.nombre, 'Paloma');

    // Vacas activas (tipo == 'vaca'): 2 (Luna, Estrella)
    // Note: getVacasActivas() includes both vacas and becerras per DAO design,
    // so we filter from the full list for a strict tipo == 'vaca' check.
    final vacasActivasStrict =
        activeAnimals.where((a) => a.tipo == 'vaca').toList();
    expect(vacasActivasStrict, hasLength(2),
        reason: 'Final: active vacas should be 2 (Luna, Estrella)');
    final nombresVacas = vacasActivasStrict.map((v) => v.nombre).toSet();
    expect(nombresVacas, containsAll(['Luna', 'Estrella']));

    // getVacasActivas() returns vacas + becerras (3 total: Luna, Estrella, Lucero)
    final vacasYBecerras = await ganadoRepo.getVacasActivas().first;
    expect(vacasYBecerras, hasLength(3),
        reason: 'Final: getVacasActivas returns vacas + becerras (3)');

    // Toros activos: 1 (El Rey)
    final torosActivos = await ganadoRepo.getTorosActivos().first;
    expect(torosActivos, hasLength(1),
        reason: 'Final: active toros should be 1 (El Rey)');
    expect(torosActivos.first.nombre, 'El Rey');

    // Becerras activas: 1 (Lucero)
    final becerrasActivas =
        activeAnimals.where((a) => a.tipo == 'becerra').toList();
    expect(becerrasActivas, hasLength(1),
        reason: 'Final: active becerras should be 1 (Lucero)');
    expect(becerrasActivas.first.nombre, 'Lucero');

    // Cross-check: Lucero has correct lineage
    final finalLucero = allAnimals.firstWhere((a) => a.nombre == 'Lucero');
    final finalLuna = allAnimals.firstWhere((a) => a.nombre == 'Luna');
    final finalElRey = allAnimals.firstWhere((a) => a.nombre == 'El Rey');
    expect(finalLucero.madreId, finalLuna.id,
        reason: 'Final: Lucero madre should be Luna');
    expect(finalLucero.padreId, finalElRey.id,
        reason: 'Final: Lucero padre should be El Rey');
  });
}
