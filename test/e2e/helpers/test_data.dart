import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';
import 'package:drift/drift.dart' show Value;

/// Helpers to insert test data directly into the DB via DAOs.
class TestData {
  final AppDatabase db;
  TestData(this.db);

  /// Insert a vaca and return its ID.
  Future<int> insertVaca({String? nombre, String? arete}) {
    return db.ganadoDao.insertGanado(
      GanadoCompanion.insert(
        nombre: Value(nombre ?? 'Vaca Test'),
        numeroArete: Value(arete),
        sexo: 'hembra',
        tipo: 'vaca',
        estado: const Value(GanadoEstado.activo),
        fechaNacimiento: Value(DateTime(2022, 1, 1)),
      ),
    );
  }

  /// Insert a toro and return its ID.
  Future<int> insertToro({String? nombre, String? arete}) {
    return db.ganadoDao.insertGanado(
      GanadoCompanion.insert(
        nombre: Value(nombre ?? 'Toro Test'),
        numeroArete: Value(arete),
        sexo: 'macho',
        tipo: 'toro',
        estado: const Value(GanadoEstado.activo),
        fechaNacimiento: Value(DateTime(2020, 6, 15)),
      ),
    );
  }

  /// Insert a becerro/becerra and return its ID.
  Future<int> insertCria({
    required String sexo,
    String? nombre,
    int? madreId,
    int? padreId,
    DateTime? fechaNacimiento,
  }) {
    final tipo = sexo == 'macho' ? 'becerro' : 'becerra';
    return db.ganadoDao.insertGanado(
      GanadoCompanion.insert(
        nombre: Value(nombre),
        sexo: sexo,
        tipo: tipo,
        estado: const Value(GanadoEstado.activo),
        madreId: Value(madreId),
        padreId: Value(padreId),
        fechaNacimiento: Value(fechaNacimiento ?? DateTime(2026, 1, 1)),
      ),
    );
  }

  /// Insert a pesaje for a given animal.
  Future<int> insertPesaje({
    required int ganadoId,
    required double peso,
    required DateTime fecha,
  }) {
    return db.ganadoDao.insertPesaje(
      PesajesCompanion(
        ganadoId: Value(ganadoId),
        peso: Value(peso),
        fecha: Value(fecha),
      ),
    );
  }

  /// Insert a health event (evento sanitario).
  Future<int> insertEventoSanitario({
    required int ganadoId,
    required DateTime fecha,
    required String tipo,
    required String producto,
    String? dosis,
    DateTime? proximaDosis,
    bool esLote = false,
    String? loteId,
  }) {
    return db.saludDao.insertEvento(
      EventosSanitariosCompanion(
        ganadoId: Value(ganadoId),
        fecha: Value(fecha),
        tipo: Value(tipo),
        producto: Value(producto),
        dosis: Value(dosis),
        proximaDosis: Value(proximaDosis),
        esLote: Value(esLote),
        loteId: Value(loteId),
      ),
    );
  }

  /// Insert a reproductive event.
  Future<int> insertEventoReproductivo({
    required int ganadoId,
    required String tipoEvento,
    required DateTime fechaEvento,
    String? resultado,
    DateTime? fechaProbableParto,
    String? observaciones,
  }) {
    return db.reproduccionDao.insertEvento(
      EventosReproductivosCompanion(
        ganadoId: Value(ganadoId),
        tipoEvento: Value(tipoEvento),
        fechaEvento: Value(fechaEvento),
        resultado: Value(resultado),
        fechaProbableParto: Value(fechaProbableParto),
        observaciones: Value(observaciones),
      ),
    );
  }

  /// Insert a milk production record.
  Future<int> insertProduccionLeche({
    required int ganadoId,
    required double litros,
    required DateTime fecha,
    int? lactanciaId,
  }) {
    return db.produccionDao.insertProduccion(
      ProduccionLecheCompanion(
        ganadoId: Value(ganadoId),
        litros: Value(litros),
        fecha: Value(fecha),
        lactanciaId: Value(lactanciaId),
      ),
    );
  }

  /// Insert a bitacora note.
  Future<int> insertBitacora({
    required String titulo,
    String? contenido,
    DateTime? fecha,
  }) {
    return db.bitacoraDao.insertNota(
      BitacoraCompanion(
        titulo: Value(titulo),
        contenido: Value(contenido ?? ''),
        fechaCreacion: Value(fecha ?? DateTime.now()),
      ),
    );
  }
}
