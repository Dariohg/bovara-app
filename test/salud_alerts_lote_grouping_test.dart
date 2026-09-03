import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:bovara_multiplatform/features/salud/data/salud_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late SaludRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = SaludRepository(db.saludDao);
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> crearVaca(String nombre) {
    return db.ganadoDao.insertGanado(
      GanadoCompanion.insert(
        nombre: Value(nombre),
        sexo: 'hembra',
        tipo: 'vaca',
        estado: const Value(GanadoEstado.activo),
      ),
    );
  }

  test(
    'alertas de lote no se mezclan cuando hay misma fecha/producto pero distinto lote_id',
    () async {
      final id1 = await crearVaca('Luna');
      final id2 = await crearVaca('Brisa');
      final id3 = await crearVaca('Perla');
      final fechaAplicacion = DateTime(2026, 5, 1);
      final proxima = DateTime.now().add(const Duration(days: 5));

      await repo.registrarEventoLote(
        ganadoIds: [id1, id2],
        fecha: fechaAplicacion,
        tipo: 'Vacuna',
        producto: 'Clostridial',
        proximaDosis: proxima,
        loteId: 'L-001',
      );
      await repo.registrarEventoLote(
        ganadoIds: [id3],
        fecha: fechaAplicacion,
        tipo: 'Vacuna',
        producto: 'Clostridial',
        proximaDosis: proxima,
        loteId: 'L-002',
      );

      final alertas = await repo.obtenerAlertasPendientes();
      expect(alertas.length, 2);
      final lotes = alertas.map((a) => a.loteId).toSet();
      expect(lotes.contains('L-001'), isTrue);
      expect(lotes.contains('L-002'), isTrue);
      final sizes = alertas.map((a) => a.ganadoIds.length).toSet();
      expect(sizes.contains(2), isTrue);
      expect(sizes.contains(1), isTrue);
    },
  );
}
