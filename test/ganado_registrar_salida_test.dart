import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/core/services/image_service.dart';
import 'package:bovara_multiplatform/features/ganado/data/ganado_repository_impl.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';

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
  late GanadoRepository repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = GanadoRepository(db.ganadoDao, _FakeImageService());
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> crearAnimalBase() {
    return db.ganadoDao.insertGanado(
      GanadoCompanion.insert(
        sexo: 'hembra',
        tipo: 'vaca',
        estado: const Value(GanadoEstado.activo),
      ),
    );
  }

  test(
    'registrar salida por muerte guarda causa y cambia estado a muerto',
    () async {
      final ganadoId = await crearAnimalBase();

      await repository.registrarSalida(
        ganadoId: ganadoId,
        tipoEvento: SalidaTipoEvento.muerte,
        fechaEvento: DateTime(2026, 5, 17),
        causaMuerte: 'accidente',
        observaciones: 'Prueba de regresión',
      );

      final evento = await db.ganadoDao
          .watchEventoSalidaByGanadoId(ganadoId)
          .first;
      final ganado = await db.ganadoDao.getGanadoByIdOnce(ganadoId);

      expect(evento, isNotNull);
      expect(evento!.tipoEvento, SalidaTipoEvento.muerte);
      expect(evento.causaMuerte, 'accidente');
      expect(ganado, isNotNull);
      expect(ganado!.estado, GanadoEstado.muerto);
    },
  );

  test(
    'registrar salida por venta deja causa en null y cambia estado a vendido',
    () async {
      final ganadoId = await crearAnimalBase();

      await repository.registrarSalida(
        ganadoId: ganadoId,
        tipoEvento: SalidaTipoEvento.venta,
        fechaEvento: DateTime(2026, 5, 17),
        tipoVenta: 'bulto',
        precioTotal: 12000,
        observaciones: 'Venta de prueba',
      );

      final evento = await db.ganadoDao
          .watchEventoSalidaByGanadoId(ganadoId)
          .first;
      final ganado = await db.ganadoDao.getGanadoByIdOnce(ganadoId);

      expect(evento, isNotNull);
      expect(evento!.tipoEvento, SalidaTipoEvento.venta);
      expect(evento.causaMuerte, isNull);
      expect(ganado, isNotNull);
      expect(ganado!.estado, GanadoEstado.vendido);
    },
  );

  test('rechaza tipo de evento inválido', () async {
    final ganadoId = await crearAnimalBase();

    expect(
      () => repository.registrarSalida(
        ganadoId: ganadoId,
        tipoEvento: 'muerto',
        fechaEvento: DateTime(2026, 5, 17),
      ),
      throwsA(isA<ArgumentError>()),
    );
  });
}
