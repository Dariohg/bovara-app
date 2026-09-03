import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/reproduccion/data/reproduccion_repository.dart';

void main() {
  test(
    'permite eliminar una monta cuando existen dos montas registradas',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final ganadoId = await db.ganadoDao.insertGanado(
        GanadoCompanion.insert(sexo: 'hembra', tipo: 'vaca'),
      );

      final repo = ReproduccionRepository(db.reproduccionDao);

      await repo.saveEvento(
        ganadoId: ganadoId,
        tipoEvento: 'monta',
        fechaEvento: DateTime(2026, 1, 10),
        resultado: 'pendiente',
        fechaProbableParto: DateTime(2026, 10, 20),
      );

      await repo.saveEvento(
        ganadoId: ganadoId,
        tipoEvento: 'monta',
        fechaEvento: DateTime(2026, 1, 31),
        resultado: 'pendiente',
        fechaProbableParto: DateTime(2026, 11, 10),
      );

      final before = await db.reproduccionDao
          .watchHistorialPorAnimal(ganadoId)
          .first;
      expect(before.length, 2);

      final idToDelete = before.last.id;
      await repo.deleteEvento(idToDelete);

      final after = await db.reproduccionDao
          .watchHistorialPorAnimal(ganadoId)
          .first;
      expect(after.length, 1);
      expect(after.single.id, isNot(idToDelete));
    },
  );
}
