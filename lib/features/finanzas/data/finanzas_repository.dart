import '../../../core/database/app_database.dart';
import 'finanzas_dao.dart';

class FinanzasRepository {
  final FinanzasDao _dao;

  FinanzasRepository(this._dao);

  // ── CRUD MovimientosFinancieros ──────────────────────────────────────────

  Stream<List<MovimientosFinanciero>> watchAll() => _dao.watchAll();

  Stream<List<MovimientosFinanciero>> watchPorRango(
    DateTime desde,
    DateTime hasta,
  ) =>
      _dao.watchPorRango(desde, hasta);

  Future<List<MovimientosFinanciero>> getPorRango(
    DateTime desde,
    DateTime hasta,
  ) =>
      _dao.getPorRango(desde, hasta);

  Future<MovimientosFinanciero?> getById(int id) => _dao.getById(id);

  Future<int> insertMovimiento(MovimientosFinancierosCompanion entry) =>
      _dao.insertMovimiento(entry);

  Future<void> updateMovimiento(MovimientosFinancierosCompanion entry) =>
      _dao.updateMovimiento(entry);

  Future<int> deleteMovimiento(int id) => _dao.deleteMovimiento(id);

  // ── Queries de EventosSalida (solo lectura — ventas de ganado) ──────────

  Stream<List<EventosSalidaData>> watchVentasPorRango(
    DateTime desde,
    DateTime hasta,
  ) =>
      _dao.watchVentasPorRango(desde, hasta);

  Future<List<EventosSalidaData>> getVentasPorRango(
    DateTime desde,
    DateTime hasta,
  ) =>
      _dao.getVentasPorRango(desde, hasta);

  Stream<List<EventosSalidaData>> watchTodasLasVentas() =>
      _dao.watchTodasLasVentas();

  // ── Queries agregados para dashboard ────────────────────────────────────

  Future<double> sumVentasPorRango(DateTime desde, DateTime hasta) =>
      _dao.sumVentasPorRango(desde, hasta);

  Future<double> sumMovimientosPorTipoYRango(
    String tipo,
    DateTime desde,
    DateTime hasta,
  ) =>
      _dao.sumMovimientosPorTipoYRango(tipo, desde, hasta);

  Future<double> costoDirectoPorAnimal(int ganadoId) =>
      _dao.costoDirectoPorAnimal(ganadoId);

  Future<Map<String, double>> gastosPorCategoria(
    DateTime desde,
    DateTime hasta,
  ) =>
      _dao.gastosPorCategoria(desde, hasta);

  Future<Map<String, double>> ventasPorMes(
    DateTime desde,
    DateTime hasta,
  ) =>
      _dao.ventasPorMes(desde, hasta);

  Future<Map<String, Map<String, double>>> movimientosPorMes(
    DateTime desde,
    DateTime hasta,
  ) =>
      _dao.movimientosPorMes(desde, hasta);
}
