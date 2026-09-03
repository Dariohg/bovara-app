import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import 'pdf/pdf_helpers.dart' as helpers;
import 'pdf/pdf_ficha_animal.dart' as ficha;
import 'pdf/pdf_reporte_hato.dart' as hato;
import 'pdf/pdf_reporte_aretes.dart' as aretes;
import 'pdf/pdf_reporte_trazabilidad.dart' as pdf_trazabilidad;

class PdfService {
  // ═══════════════════════════════════════════════════════════════
  // FASE 1 — FICHA INDIVIDUAL
  // ═══════════════════════════════════════════════════════════════

  /// Generates a full animal PDF. Returns the path to the saved file.
  Future<String> generarFichaAnimal(int ganadoId, WidgetRef ref) =>
      ficha.generarFichaAnimal(ganadoId, ref);

  // ═══════════════════════════════════════════════════════════════
  // FASE 2 — REPORTE GENERAL DEL HATO
  // ═══════════════════════════════════════════════════════════════

  /// Generates a full herd report. Returns the path to the saved file.
  Future<String> generarReporteHato(
          List<GanadoData> ganadoList, WidgetRef ref) =>
      hato.generarReporteHato(ganadoList, ref);

  // ═══════════════════════════════════════════════════════════════
  // FASE 3 — REPORTE DE TRAZABILIDAD SINIIGA
  // ═══════════════════════════════════════════════════════════════

  /// Generates a SINIIGA traceability report PDF. Returns the path.
  Future<String> generarReporteTrazabilidad(
          DateTime desde, DateTime hasta, WidgetRef ref) =>
      pdf_trazabilidad.generarReporteTrazabilidad(desde, hasta, ref);

  // ═══════════════════════════════════════════════════════════════
  // EXISTENTE — REPORTE DE ARETES
  // ═══════════════════════════════════════════════════════════════

  Future<void> generarReporteEstadoAretes(List<GanadoData> ganadoList) =>
      aretes.generarReporteEstadoAretes(ganadoList);

  // ═══════════════════════════════════════════════════════════════
  // EXISTENTE — FICHA MEJORADA LEGACY
  // ═══════════════════════════════════════════════════════════════

  Future<void> generarFichaMejorada({
    required GanadoData animal,
    required List<EventosSanitario> vacunas,
    required List<Pesaje> pesajes,
    List<ProduccionLecheData>? produccion,
    List<GanadoData>? crias,
    List<GanadoFoto>? fotos,
  }) =>
      ficha.generarFichaMejorada(
        animal: animal,
        vacunas: vacunas,
        pesajes: pesajes,
        produccion: produccion,
        crias: crias,
        fotos: fotos,
      );

  // ═══════════════════════════════════════════════════════════════
  // PUBLIC UTILITY
  // ═══════════════════════════════════════════════════════════════

  /// Returns a publicly accessible path (Downloads/Bovara on Android,
  /// app Documents on iOS).
  Future<String> obtenerRutaPublica(String fileName) =>
      helpers.obtenerRutaPublica(fileName);
}
