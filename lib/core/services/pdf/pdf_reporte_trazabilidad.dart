import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import 'pdf_helpers.dart';

// ===============================================================================
// REPORTE DE TRAZABILIDAD SINIIGA
// ===============================================================================

/// Generates a SINIIGA traceability report PDF for the given date range.
/// Returns the path to the saved file.
Future<String> generarReporteTrazabilidad(
  DateTime desde,
  DateTime hasta,
  WidgetRef ref,
) async {
  final db = ref.read(appDatabaseProvider);
  final font = await PdfGoogleFonts.openSansRegular();
  final fontBold = await PdfGoogleFonts.openSansBold();
  final dateStr = DateFormat('dd/MM/yyyy HH:mm', 'es_MX').format(DateTime.now());
  final dateFmt = DateFormat('dd/MM/yyyy', 'es_MX');
  final desdeStr = dateFmt.format(desde);
  final hastaStr = dateFmt.format(hasta);

  // ── Fetch data ───────────────────────────────────────────────────────────
  final allGanado = await db.ganadoDao.getAllGanado();
  final activos = allGanado.where((g) => g.estado == 'activo').toList();
  final altasPeriodo = allGanado
      .where((g) =>
          !g.fechaRegistro.isBefore(desde) && !g.fechaRegistro.isAfter(hasta))
      .toList();
  final eventosSanitarios =
      await db.saludDao.getEventosSanitariosPorRango(desde, hasta);
  final eventosSalida =
      await db.ganadoDao.getEventosSalidaPorRango(desde, hasta);

  // Lookup map for animal data by ID
  final ganadoMap = <int, GanadoData>{};
  for (final g in allGanado) {
    ganadoMap[g.id] = g;
  }

  // ── KPI calculations ────────────────────────────────────────────────────
  final ventas = eventosSalida.where((e) => e.tipoEvento == 'venta').toList();
  final muertes = eventosSalida.where((e) => e.tipoEvento == 'muerte').toList();

  final vacunaciones =
      eventosSanitarios.where((e) => e.tipo.toLowerCase() == 'vacuna').length;
  final desparasitaciones = eventosSanitarios
      .where((e) => e.tipo.toLowerCase() == 'desparasitacion' ||
          e.tipo.toLowerCase() == 'desparasitación')
      .length;
  final tratamientos = eventosSanitarios
      .where((e) =>
          e.tipo.toLowerCase() != 'vacuna' &&
          e.tipo.toLowerCase() != 'desparasitacion' &&
          e.tipo.toLowerCase() != 'desparasitación')
      .length;

  final animalesConArete = activos
      .where((g) => g.numeroArete != null && g.numeroArete!.isNotEmpty)
      .length;

  // ── Group activos by tipo for inventory ─────────────────────────────────
  const tipoOrder = ['toro', 'vaca', 'becerro', 'becerra'];
  final grupos = <String, List<GanadoData>>{};
  for (final g in activos) {
    final t = g.tipo.toLowerCase();
    (grupos[t] ??= []).add(g);
  }
  final sortedTipos = grupos.keys.toList()
    ..sort((a, b) {
      final ia = tipoOrder.indexOf(a);
      final ib = tipoOrder.indexOf(b);
      return (ia == -1 ? 999 : ia).compareTo(ib == -1 ? 999 : ib);
    });
  for (final key in sortedTipos) {
    grupos[key]!.sort((a, b) {
      final na = a.nombre ?? a.numeroArete ?? '';
      final nb = b.nombre ?? b.numeroArete ?? '';
      return na.compareTo(nb);
    });
  }

  // ── Build PDF ───────────────────────────────────────────────────────────
  final doc = pw.Document();

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4.copyWith(
        marginLeft: 2 * PdfPageFormat.cm,
        marginRight: 2 * PdfPageFormat.cm,
        marginTop: 2 * PdfPageFormat.cm,
        marginBottom: 2 * PdfPageFormat.cm,
      ),
      theme: pw.ThemeData.withFont(base: font, bold: fontBold),
      footer: (ctx) =>
          buildFooter(ctx, DateFormat('dd/MM/yyyy', 'es_MX').format(DateTime.now())),
      build: (ctx) => [
        // ── HEADER ──────────────────────────────────────────────────
        _trazabilidadHeader(desdeStr, hastaStr, dateStr),
        pw.SizedBox(height: 16),

        // ── KPI ROW 1 ──────────────────────────────────────────────
        buildKpiRow([
          buildKpiBox('Total cabezas', '${activos.length}', kPrimary),
          buildKpiBox('Altas periodo', '${altasPeriodo.length}', kKpiBlue),
          buildKpiBox('Ventas', '${ventas.length}', kKpiOrange),
          buildKpiBox('Muertes', '${muertes.length}', kKpiRed),
        ]),

        // ── KPI ROW 2 ──────────────────────────────────────────────
        buildKpiRow([
          buildKpiBox('Vacunaciones', '$vacunaciones', kKpiTeal),
          buildKpiBox('Desparasitaciones', '$desparasitaciones', kKpiPurple),
          buildKpiBox('Tratamientos', '$tratamientos', kKpiBlue),
          buildKpiBox(
              'Con arete', '$animalesConArete/${activos.length}', kPrimary),
        ]),

        pw.SizedBox(height: 20),

        // ── INVENTARIO POR CATEGORIA ────────────────────────────────
        buildSectionTitle('Inventario por Categoria'),
        pw.SizedBox(height: 4),

        if (activos.isEmpty)
          buildEmptyRow('Sin animales activos registrados')
        else
          ...sortedTipos.expand((tipo) {
            final lista = grupos[tipo]!;
            return [
              pw.Container(
                margin: const pw.EdgeInsets.only(top: 8, bottom: 4),
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: pw.BoxDecoration(
                  color: kRowAlt,
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Text(
                  '${tipoLabel(tipo)} (${lista.length})',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: kPrimary,
                  ),
                ),
              ),
              pw.TableHelper.fromTextArray(
                headers: ['Arete', 'Nombre', 'Tipo', 'Raza', 'Edad', 'Estado'],
                data: lista
                    .map((g) => [
                          g.numeroArete ?? '--',
                          g.nombre ?? '--',
                          tipoLabel(g.tipo.toLowerCase()),
                          g.raza ?? '--',
                          calcularEdadStr(g.fechaNacimiento),
                          estadoLabel(g.estado),
                        ])
                    .toList(),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 8,
                  color: kWhite,
                ),
                headerDecoration: const pw.BoxDecoration(color: kPrimary),
                oddRowDecoration: const pw.BoxDecoration(color: kRowAlt),
                cellStyle: const pw.TextStyle(fontSize: 8),
                cellPadding:
                    const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              ),
              pw.SizedBox(height: 10),
            ];
          }),

        pw.SizedBox(height: 16),

        // ── EVENTOS SANITARIOS ──────────────────────────────────────
        buildSectionTitle('Eventos Sanitarios'),
        pw.SizedBox(height: 4),

        if (eventosSanitarios.isEmpty)
          buildEmptyRow('Sin eventos sanitarios en el periodo')
        else
          pw.TableHelper.fromTextArray(
            headers: ['Fecha', 'Animal', 'Tipo', 'Producto', 'Dosis', 'Obs.'],
            data: eventosSanitarios.map((e) {
              final animal = ganadoMap[e.ganadoId];
              final animalStr = animal != null
                  ? '${animal.numeroArete ?? ''} ${animal.nombre ?? ''}'.trim()
                  : 'ID: ${e.ganadoId}';
              return [
                dateFmt.format(e.fecha),
                animalStr,
                e.tipo,
                e.producto,
                e.dosis ?? '--',
                e.observaciones ?? '--',
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 8,
              color: kWhite,
            ),
            headerDecoration: const pw.BoxDecoration(color: kPrimary),
            oddRowDecoration: const pw.BoxDecoration(color: kRowAlt),
            cellStyle: const pw.TextStyle(fontSize: 8),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            columnWidths: const {
              0: pw.FixedColumnWidth(60),
              5: pw.FlexColumnWidth(1.5),
            },
          ),

        pw.SizedBox(height: 20),

        // ── MOVIMIENTOS — ALTAS ──────────────────────────────────────
        buildSectionTitle('Movimientos'),
        pw.SizedBox(height: 4),

        pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 4),
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: pw.BoxDecoration(
            color: kRowAlt,
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Text(
            'Altas (${altasPeriodo.length})',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: kPrimary,
            ),
          ),
        ),

        if (altasPeriodo.isEmpty)
          buildEmptyRow('Sin altas en el periodo')
        else
          pw.TableHelper.fromTextArray(
            headers: ['Fecha registro', 'Arete', 'Nombre', 'Tipo'],
            data: altasPeriodo
                .map((g) => [
                      dateFmt.format(g.fechaRegistro),
                      g.numeroArete ?? '--',
                      g.nombre ?? '--',
                      tipoLabel(g.tipo.toLowerCase()),
                    ])
                .toList(),
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 8,
              color: kWhite,
            ),
            headerDecoration: const pw.BoxDecoration(color: kPrimary),
            oddRowDecoration: const pw.BoxDecoration(color: kRowAlt),
            cellStyle: const pw.TextStyle(fontSize: 8),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          ),

        pw.SizedBox(height: 12),

        // ── MOVIMIENTOS — VENTAS ─────────────────────────────────────
        pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 4),
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: pw.BoxDecoration(
            color: kRowAlt,
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Text(
            'Ventas (${ventas.length})',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: kKpiOrange,
            ),
          ),
        ),

        if (ventas.isEmpty)
          buildEmptyRow('Sin ventas en el periodo')
        else
          pw.TableHelper.fromTextArray(
            headers: ['Fecha', 'Animal', 'Comprador', 'Peso (kg)', 'Precio total'],
            data: ventas.map((e) {
              final animal = ganadoMap[e.ganadoId];
              final animalStr = animal != null
                  ? '${animal.numeroArete ?? ''} ${animal.nombre ?? ''}'.trim()
                  : 'ID: ${e.ganadoId}';
              return [
                dateFmt.format(e.fechaEvento),
                animalStr,
                e.comprador ?? '--',
                e.pesoFinal != null
                    ? NumberFormat('#,##0.0', 'es_MX').format(e.pesoFinal!)
                    : '--',
                e.precioTotal != null
                    ? '\$${NumberFormat('#,##0.00', 'es_MX').format(e.precioTotal!)}'
                    : '--',
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 8,
              color: kWhite,
            ),
            headerDecoration: const pw.BoxDecoration(color: kPrimary),
            oddRowDecoration: const pw.BoxDecoration(color: kRowAlt),
            cellStyle: const pw.TextStyle(fontSize: 8),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          ),

        pw.SizedBox(height: 12),

        // ── MOVIMIENTOS — MUERTES ────────────────────────────────────
        pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 4),
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: pw.BoxDecoration(
            color: kRowAlt,
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Text(
            'Muertes (${muertes.length})',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: kKpiRed,
            ),
          ),
        ),

        if (muertes.isEmpty)
          buildEmptyRow('Sin muertes en el periodo')
        else
          pw.TableHelper.fromTextArray(
            headers: ['Fecha', 'Animal', 'Causa'],
            data: muertes.map((e) {
              final animal = ganadoMap[e.ganadoId];
              final animalStr = animal != null
                  ? '${animal.numeroArete ?? ''} ${animal.nombre ?? ''}'.trim()
                  : 'ID: ${e.ganadoId}';
              return [
                dateFmt.format(e.fechaEvento),
                animalStr,
                e.causaMuerte ?? '--',
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 8,
              color: kWhite,
            ),
            headerDecoration: const pw.BoxDecoration(color: kPrimary),
            oddRowDecoration: const pw.BoxDecoration(color: kRowAlt),
            cellStyle: const pw.TextStyle(fontSize: 8),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          ),
      ],
    ),
  );

  final fileName =
      'Bovara_Trazabilidad_${DateFormat('yyyyMMdd', 'es_MX').format(desde)}_${DateFormat('yyyyMMdd', 'es_MX').format(hasta)}.pdf';
  return savePdf(doc, fileName);
}

// ===============================================================================
// PRIVATE HELPERS
// ===============================================================================

pw.Widget _trazabilidadHeader(
    String desdeStr, String hastaStr, String dateStr) {
  return pw.Container(
    width: double.infinity,
    padding: const pw.EdgeInsets.all(24),
    decoration: pw.BoxDecoration(
      color: kPrimary,
      borderRadius: pw.BorderRadius.circular(8),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'BOVARA',
          style: pw.TextStyle(
            fontSize: 10,
            color: kAccent,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Reporte de Trazabilidad SINIIGA',
          style: pw.TextStyle(
            fontSize: 22,
            color: kWhite,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          'Periodo: $desdeStr - $hastaStr',
          style: const pw.TextStyle(fontSize: 11, color: kAccent),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          'Generado: $dateStr',
          style: const pw.TextStyle(fontSize: 9, color: kAccent),
        ),
      ],
    ),
  );
}
