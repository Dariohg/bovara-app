import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/core/services/image_service.dart';
import 'package:bovara_multiplatform/features/bitacora/data/auto_bitacora_logger.dart';
import 'package:bovara_multiplatform/features/ganado/data/ganado_repository_impl.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:bovara_multiplatform/features/reproduccion/data/reproduccion_repository.dart';
import 'package:bovara_multiplatform/features/salud/data/salud_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeImageService extends ImageService {
  @override
  Future<String?> procesarImagen(String sourcePath) async => sourcePath;

  @override
  Future<void> eliminarImagen(String? path) async {}

  @override
  Future<void> eliminarImagenesAnimal(List<String?> paths) async {}
}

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

  test('reproduccion: parto crea/actualiza una sola nota automática', () async {
    final ganadoId = await crearVaca(nombre: 'Luna');
    final repo = ReproduccionRepository(
      db.reproduccionDao,
      autoBitacoraLogger: logger,
    );

    final eventId = await repo.saveEvento(
      ganadoId: ganadoId,
      tipoEvento: 'parto',
      fechaEvento: DateTime(2026, 5, 10),
      observaciones: 'Sin complicaciones',
    );

    var notas = await db.select(db.bitacora).get();
    expect(notas.length, 1);
    expect(notas.single.titulo, 'Parto registrado');
    expect(notas.single.contenido, contains('Sin complicaciones'));

    await repo.saveEvento(
      id: eventId,
      ganadoId: ganadoId,
      tipoEvento: 'parto',
      fechaEvento: DateTime(2026, 5, 10),
      observaciones: 'Actualización',
    );

    notas = await db.select(db.bitacora).get();
    expect(notas.length, 1);
    expect(notas.single.contenido, contains('Actualización'));
  });

  test('salud lote: vacunación masiva registra nota resumen', () async {
    final id1 = await crearVaca(nombre: 'Nube');
    final id2 = await crearVaca(nombre: 'Brisa');
    final repo = SaludRepository(db.saludDao, autoBitacoraLogger: logger);

    await repo.registrarEventoLote(
      ganadoIds: [id1, id2],
      fecha: DateTime(2026, 5, 11),
      tipo: 'vacuna',
      producto: 'Clostridial',
      dosis: '5 ml',
      observaciones: 'Campaña mayo',
    );

    final notas = await db.select(db.bitacora).get();
    expect(notas.length, 1);
    expect(notas.single.titulo, 'Vacunación por lote registrada');
    expect(notas.single.contenido, contains('Aplicados: 2 animales'));
    expect(notas.single.contenido, contains('Clostridial'));

    final eventos = await db.select(db.eventosSanitarios).get();
    expect(eventos.length, 2);
    final loteIds = eventos.map((e) => e.loteId).toSet();
    expect(loteIds.length, 1);
    expect(loteIds.single, isNotNull);
  });

  test('salud lote desde alerta: muestra agregados y pendientes', () async {
    final id1 = await crearVaca(nombre: 'Nube');
    final id2 = await crearVaca(nombre: 'Brisa');
    final id3 = await crearVaca(nombre: 'Duna');
    final repo = SaludRepository(db.saludDao, autoBitacoraLogger: logger);

    await repo.registrarEventoLote(
      ganadoIds: [id1, id3],
      ganadoIdsPendientesOriginales: [id1, id2],
      registradoDesdeAlertaHome: true,
      fecha: DateTime(2026, 5, 12),
      tipo: 'vacuna',
      producto: 'Brucelosis',
    );

    final notas = await db.select(db.bitacora).get();
    expect(notas.length, 1);
    expect(notas.single.contenido, contains('Origen: Alerta de inicio'));
    expect(notas.single.contenido, contains('Agregados al lote'));
    expect(notas.single.contenido, contains('Pendientes no aplicados'));
  });

  test('salida: venta registra nota automática', () async {
    final ganadoId = await crearVaca(nombre: 'Perla');
    final repo = GanadoRepository(
      db.ganadoDao,
      _FakeImageService(),
      autoBitacoraLogger: logger,
    );

    await repo.registrarSalida(
      ganadoId: ganadoId,
      tipoEvento: SalidaTipoEvento.venta,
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
  });
}
