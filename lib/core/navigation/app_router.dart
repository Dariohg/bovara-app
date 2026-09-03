import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../features/produccion/presentation/screens/milk_chart_screen.dart';
import 'routes.dart';

// Pantallas
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/ganado/presentation/screens/add_ganado_screen.dart';
import '../../features/ganado/presentation/screens/ganado_detail_screen.dart';
import '../../features/ganado/presentation/screens/ganado_list_screen.dart';
import '../../features/ganado/presentation/screens/edit_ganado_screen.dart';
import '../../features/ganado/presentation/screens/register_exit_screen.dart';
import '../../features/salud/presentation/screens/add_health_event_screen.dart';
import '../../features/salud/presentation/screens/batch_health_event_screen.dart';
import '../../features/salud/presentation/screens/medicamentos_screen.dart';
import '../../features/salud/presentation/screens/vaccine_report_screens.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/reproduccion/presentation/screens/add_reproduccion_event_screen.dart';
import '../../features/reproduccion/presentation/screens/reproduccion_timeline_screen.dart';
import '../../features/ganado/presentation/screens/weight_chart_screen.dart';
import '../../features/bitacora/presentation/screens/bitacora_screen.dart';
import '../../features/calendario/presentation/screens/calendario_screen.dart';
import '../../features/ganado/presentation/screens/arbol_genealogico_screen.dart';
import '../../features/finanzas/presentation/screens/finanzas_screen.dart';
import '../../features/finanzas/presentation/screens/add_movimiento_screen.dart';
import '../../features/finanzas/presentation/screens/historial_screen.dart';
import '../../features/ganado/presentation/screens/pesaje_rapido_screen.dart';
import '../../features/reproduccion/presentation/screens/indicadores_repro_screen.dart';
import '../../features/lotes/presentation/screens/lotes_list_screen.dart';
import '../../features/lotes/presentation/screens/lote_detail_screen.dart';
import '../../features/lotes/presentation/screens/add_edit_lote_screen.dart';
import '../../features/lotes/presentation/screens/potreros_screen.dart';
import '../../features/lotes/presentation/screens/croquis_screen.dart';
import '../../features/produccion/presentation/screens/dashboard_leche_screen.dart';
import '../../features/comparador/presentation/screens/comparador_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.home,
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Página no encontrada')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off_rounded, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No se encontró la ruta:\n${state.uri}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.go(Routes.home),
              icon: const Icon(Icons.home_rounded),
              label: const Text('Ir al inicio'),
            ),
          ],
        ),
      ),
    ),
    routes: [
      // --- HOME ---
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const HomeScreen(),
      ),

      // --- AJUSTES ---
      GoRoute(
        path: Routes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),

      // --- LISTA COMPLETA (Unificada) ---
      GoRoute(
        path: Routes.ganadoList,
        builder: (context, state) {
          // Recibimos el filtro "extra" (Vacas, Toros, etc.)
          final filter = state.extra as String?;
          // IMPORTANTE: GanadoListScreen debe tener 'initialFilter' en su constructor
          return GanadoListScreen(initialFilter: filter);
        },
      ),

      // --- REGISTRAR GANADO ---
      GoRoute(
        path: Routes.addGanado,
        builder: (context, state) {
          final madrePreseleccionada = state.extra as GanadoData?;
          return AddGanadoScreen(madrePreseleccionada: madrePreseleccionada);
        },
      ),

      // --- EDITAR GANADO ---
      GoRoute(
        path: Routes.editGanado,
        builder: (context, state) {
          final idStr = state.pathParameters['id'];
          final id = int.tryParse(idStr ?? '') ?? 0;
          return EditGanadoScreen(ganadoId: id);
        },
      ),

      GoRoute(
        path: Routes.registerExit,
        builder: (context, state) {
          final idStr = state.pathParameters['id'];
          final id = int.tryParse(idStr ?? '') ?? 0;
          return RegisterExitScreen(ganadoId: id);
        },
      ),

      // --- DETALLE GANADO ---
      GoRoute(
        path: Routes.ganadoDetail,
        builder: (context, state) {
          final idStr = state.pathParameters['id'];
          final id = int.tryParse(idStr ?? '') ?? 0;
          return GanadoDetailScreen(ganadoId: id);
        },
      ),

      // --- SALUD ---
      GoRoute(
        path: Routes.addHealthEvent,
        builder: (context, state) {
          final idStr = state.pathParameters['ganadoId'];
          final id = int.tryParse(idStr ?? '') ?? 0;
          return AddHealthEventScreen(ganadoId: id);
        },
      ),
      GoRoute(
        path: Routes.batchHealthEvent,
        builder: (context, state) => const BatchHealthEventScreen(),
      ),
      GoRoute(
        path: Routes.medicamentos,
        builder: (context, state) => const MedicamentosScreen(),
      ),
      GoRoute(
        path: Routes.vaccineList,
        builder: (context, state) => const VaccineListScreen(),
      ),
      GoRoute(
        path: Routes.vaccineDates,
        builder: (context, state) {
          final producto = Uri.decodeComponent(
            state.pathParameters['producto'] ?? '',
          );
          final medicamentoId = int.tryParse(
            state.uri.queryParameters['medicamentoId'] ?? '',
          );
          return VaccineDatesScreen(
            producto: producto,
            medicamentoId: medicamentoId,
          );
        },
      ),
      GoRoute(
        path: Routes.vaccineAnimals,
        builder: (context, state) {
          final producto = Uri.decodeComponent(
            state.pathParameters['producto'] ?? '',
          );
          final dateStr = Uri.decodeComponent(
            state.pathParameters['date'] ?? '',
          );
          final date = DateTime.tryParse(dateStr) ?? DateTime.now();
          final medicamentoId = int.tryParse(
            state.uri.queryParameters['medicamentoId'] ?? '',
          );
          return VaccineAnimalsScreen(
            producto: producto,
            medicamentoId: medicamentoId,
            fecha: date,
          );
        },
      ),

      // --- REPRODUCCIÓN ---
      GoRoute(
        path: '${Routes.addReproduccion}/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return AddReproduccionEventScreen(ganadoId: id);
        },
      ),
      GoRoute(
        path: Routes.reproduccionProcesos,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return ReproduccionTimelineScreen(ganadoId: id);
        },
      ),
      GoRoute(
        path: Routes.reproduccionProceso,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          final eventoId =
              int.tryParse(state.pathParameters['eventoId'] ?? '') ?? 0;
          return ReproduccionTimelineScreen(
            ganadoId: id,
            focusEventoId: eventoId,
          );
        },
      ),
      GoRoute(
        path: Routes.weightChart,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return WeightChartScreen(ganadoId: id);
        },
      ),
      GoRoute(
        path: Routes.milkChart,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          final lactanciaId = int.tryParse(
            state.uri.queryParameters['lactanciaId'] ?? '',
          );
          return MilkChartScreen(ganadoId: id, lactanciaId: lactanciaId);
        },
      ),
      GoRoute(
        path: Routes.bitacora,
        builder: (context, state) => const BitacoraScreen(),
      ),
      GoRoute(
        path: Routes.calendario,
        builder: (context, state) => const CalendarioScreen(),
      ),
      GoRoute(
        path: Routes.arbolGenealogico,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return ArbolGenealogicoScreen(ganadoId: id);
        },
      ),

      // --- FINANZAS ---
      GoRoute(
        path: Routes.finanzas,
        builder: (context, state) => const FinanzasScreen(),
      ),
      GoRoute(
        path: Routes.finanzasAgregar,
        builder: (context, state) {
          final movimiento = state.extra as MovimientosFinanciero?;
          return AddMovimientoScreen(movimiento: movimiento);
        },
      ),
      GoRoute(
        path: Routes.finanzasHistorial,
        builder: (context, state) => const HistorialScreen(),
      ),

      // --- PESAJE RAPIDO ---
      GoRoute(
        path: Routes.pesajeRapido,
        builder: (context, state) => const PesajeRapidoScreen(),
      ),

      // --- INDICADORES REPRODUCTIVOS ---
      GoRoute(
        path: Routes.indicadoresRepro,
        builder: (context, state) => const IndicadoresReproScreen(),
      ),

      // --- LOTES Y POTREROS ---
      GoRoute(
        path: Routes.lotesList,
        builder: (context, state) => const LotesListScreen(),
      ),
      GoRoute(
        path: Routes.loteDetail,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return LoteDetailScreen(loteId: id);
        },
      ),
      GoRoute(
        path: Routes.addLote,
        builder: (context, state) => const AddEditLoteScreen(),
      ),
      GoRoute(
        path: Routes.editLote,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return AddEditLoteScreen(loteId: id);
        },
      ),
      GoRoute(
        path: Routes.potreros,
        builder: (context, state) => const PotrerosScreen(),
      ),
      GoRoute(
        path: Routes.croquis,
        builder: (context, state) => const CroquisScreen(),
      ),

      // --- DASHBOARD LECHE ---
      GoRoute(
        path: Routes.dashboardLeche,
        builder: (context, state) => const DashboardLecheScreen(),
      ),

      // --- COMPARADOR DE ANIMALES ---
      GoRoute(
        path: Routes.comparador,
        builder: (context, state) => const ComparadorScreen(),
      ),
    ],
  );
});
