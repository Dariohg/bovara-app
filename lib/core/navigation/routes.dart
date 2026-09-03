class Routes {
  // Rutas principales
  static const String home = '/';
  static const String addGanado = '/add_ganado';
  static const String ganadoList = '/ganado_list';
  static const String settings = '/settings';
  static const String batchHealthEvent = '/salud/batch';

  static const String vaccineList = '/salud/vaccine_list';
  static const String medicamentos = '/salud/medicamentos';
  static const String addReproduccion = '/add_reproduccion';
  static const String reproduccionProcesos = '/reproduccion_procesos/:id';
  static const String reproduccionProceso =
      '/reproduccion_proceso/:id/:eventoId';
  static const String bitacora = '/bitacora';
  static const String calendario = '/calendario';
  static const String finanzas = '/finanzas';
  static const String finanzasAgregar = '/finanzas/agregar';
  static const String finanzasHistorial = '/finanzas/historial';
  static const String pesajeRapido = '/pesaje_rapido';
  static const String indicadoresRepro = '/indicadores_repro';

  // --- LOTES Y POTREROS ---
  static const String lotesList = '/lotes';
  static const String loteDetail = '/lotes/detail/:id';
  static const String addLote = '/lotes/add';
  static const String editLote = '/lotes/edit/:id';
  static const String potreros = '/potreros';
  static const String croquis = '/croquis';
  static const String dashboardLeche = '/dashboard_leche';
  static const String comparador = '/comparador';

  // Rutas con parámetros (ej: /detail/123)
  static const String ganadoDetail = '/ganado_detail/:id';
  static const String editGanado = '/edit_ganado/:id';
  static const String registerExit = '/register_exit/:id';
  static const String addHealthEvent = '/salud/add/:ganadoId';
  static const String vaccineDates = '/salud/vaccine_dates/:producto';
  static const String vaccineAnimals = '/salud/vaccine_animals/:producto/:date';
  static const String weightChart = '/weight_chart/:id';
  static const String milkChart = '/milk_chart/:id';

  // Helper para armar la ruta con ID
  static String buildGanadoDetail(int id) => '/ganado_detail/$id';
  static String buildEditGanado(int id) => '/edit_ganado/$id';
  static String buildRegisterExit(int id) => '/register_exit/$id';
  static String buildAddHealthEvent(int ganadoId) => '/salud/add/$ganadoId';
  static String buildVaccineDates(String producto, {int? medicamentoId}) {
    final encodedProducto = Uri.encodeComponent(producto);
    final query = medicamentoId != null ? '?medicamentoId=$medicamentoId' : '';
    return '/salud/vaccine_dates/$encodedProducto$query';
  }

  static String buildVaccineAnimals(
    String producto,
    String dateIso, {
    int? medicamentoId,
  }) {
    final encodedProducto = Uri.encodeComponent(producto);
    final encodedDate = Uri.encodeComponent(dateIso);
    final query = medicamentoId != null ? '?medicamentoId=$medicamentoId' : '';
    return '/salud/vaccine_animals/$encodedProducto/$encodedDate$query';
  }

  static String buildWeightChart(int id) => '/weight_chart/$id';
  static String buildMilkChart(int id, {int? lactanciaId}) {
    final q = lactanciaId == null ? '' : '?lactanciaId=$lactanciaId';
    return '/milk_chart/$id$q';
  }

  static String buildAddReproduccion(int ganadoId) =>
      '/add_reproduccion/$ganadoId';
  static String buildReproduccionProcesos(int id) =>
      '/reproduccion_procesos/$id';
  static String buildReproduccionProceso(int id, int eventoId) =>
      '/reproduccion_proceso/$id/$eventoId';

  static const String arbolGenealogico = '/arbol_genealogico/:id';
  static String buildArbolGenealogico(int id) => '/arbol_genealogico/$id';

  static String buildLoteDetail(int id) => '/lotes/detail/$id';
  static String buildEditLote(int id) => '/lotes/edit/$id';
}
