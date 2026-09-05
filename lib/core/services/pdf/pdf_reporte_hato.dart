import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import 'pdf_helpers.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// REPORTE GENERAL DEL HATO (Fase 2)
// ═══════════════════════════════════════════════════════════════════════════════

/// Generates a full herd report. Returns the path to the saved file.
Future<String> generarReporteHato(List<GanadoData> ganadoList, WidgetRef ref) async {
  final db       = ref.read(appDatabaseProvider);
  final font     = await PdfGoogleFonts.openSansRegular();
  final fontBold = await PdfGoogleFonts.openSansBold();
  final dateStr  = DateFormat('dd/MM/yyyy HH:mm', 'es_MX').format(DateTime.now());

  // Stats
  int activos = 0, vendidos = 0, muertos = 0, toros = 0, vacas = 0, becerros = 0, becerras = 0;
  for (final g in ganadoList) {
    switch (g.estado) {
      case 'activo':   activos++;  break;
      case 'vendido':  vendidos++; break;
      case 'muerto':   muertos++;  break;
    }
    switch (g.tipo.toLowerCase()) {
      case 'toro':    toros++;    break;
      case 'vaca':    vacas++;    break;
      case 'becerro': becerros++; break;
      case 'becerra': becerras++; break;
    }
  }

  // Pre-fetch last weight and last vaccine for each animal
  final lastPeso   = <int, String>{};
  final lastVacuna = <int, String>{};
  for (final g in ganadoList) {
    final pesajes = await db.ganadoDao.watchPesajesPorAnimal(g.id).first;
    if (pesajes.isNotEmpty) {
      lastPeso[g.id] = '${NumberFormat('#,##0.0', 'es_MX').format(pesajes.first.peso)} kg';
    }
    final vacunas = await db.saludDao.getHistorialPorAnimal(g.id);
    if (vacunas.isNotEmpty) {
      lastVacuna[g.id] = '${vacunas.first.producto} (${DateFormat('dd/MM/yy', 'es_MX').format(vacunas.first.fecha)})';
    }
  }

  const tipoOrder = ['toro', 'vaca', 'becerro', 'becerra'];
  final grupos = <String, List<GanadoData>>{};
  for (final g in ganadoList) {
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
      footer: (ctx) => buildFooter(ctx, DateFormat('dd/MM/yyyy', 'es_MX').format(DateTime.now())),
      build: (ctx) => [
        // ── Portada ──────────────────────────────────────────────
        _hatoHeader(dateStr),
        pw.SizedBox(height: 16),
        _hatoResumen(ganadoList.length, activos, vendidos, muertos, toros, vacas, becerros, becerras),
        pw.SizedBox(height: 24),

        // ── Sección por tipo ─────────────────────────────────────
        ...sortedTipos.expand((tipo) {
          final lista = grupos[tipo]!;
          return [
            buildSectionTitle('${tipoLabel(tipo)} (${lista.length})'),
            pw.SizedBox(height: 4),
            pw.TableHelper.fromTextArray(
              headers: ['Nombre / Arete', 'Color', 'Estado', 'Último peso', 'Última vacuna'],
              data: lista.map((g) => [
                g.nombre ?? (g.numeroArete != null ? '#${g.numeroArete}' : '—'),
                g.color ?? '—',
                estadoLabel(g.estado),
                lastPeso[g.id] ?? '—',
                lastVacuna[g.id] ?? '—',
              ]).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9, color: kWhite),
              headerDecoration: const pw.BoxDecoration(color: kPrimary),
              oddRowDecoration: const pw.BoxDecoration(color: kRowAlt),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            ),
            pw.SizedBox(height: 20),
          ];
        }),
      ],
    ),
  );

  final fileName = 'reporte_hato_${DateFormat('yyyyMMdd', 'es_MX').format(DateTime.now())}.pdf';
  return savePdf(doc, fileName);
}

// ═══════════════════════════════════════════════════════════════════════════════
// PRIVATE HELPERS — Hato
// ═══════════════════════════════════════════════════════════════════════════════

pw.Widget _hatoHeader(String dateStr) {
  return pw.Container(
    width: double.infinity,
    padding: const pw.EdgeInsets.all(24),
    decoration: pw.BoxDecoration(color: kPrimary, borderRadius: pw.BorderRadius.circular(8)),
    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Text('BOVARA', style: pw.TextStyle(fontSize: 10, color: kAccent, fontWeight: pw.FontWeight.bold, letterSpacing: 3)),
      pw.SizedBox(height: 4),
      pw.Text('Reporte General del Hato', style: pw.TextStyle(fontSize: 24, color: kWhite, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 6),
      pw.Text('Generado: $dateStr', style: const pw.TextStyle(fontSize: 11, color: kAccent)),
    ]),
  );
}

pw.Widget _hatoResumen(int total, int activos, int vendidos, int muertos, int toros, int vacas, int becerros, int becerras) {
  final stats = [
    ['Total', '$total'],
    ['Activos', '$activos'],
    ['Vendidos', '$vendidos'],
    ['Muertos', '$muertos'],
    ['Toros', '$toros'],
    ['Vacas', '$vacas'],
    ['Becerros', '$becerros'],
    ['Becerras', '$becerras'],
  ];
  return pw.Container(
    padding: const pw.EdgeInsets.all(16),
    decoration: pw.BoxDecoration(color: kRowAlt, borderRadius: pw.BorderRadius.circular(8)),
    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Text('Resumen', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: kPrimary)),
      pw.SizedBox(height: 10),
      pw.Wrap(spacing: 20, runSpacing: 8, children: stats.map((s) {
        return pw.SizedBox(
          width: 80,
          child: pw.Column(children: [
            pw.Text(s[1], style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: kPrimary)),
            pw.Text(s[0], style: const pw.TextStyle(fontSize: 9, color: kTextGrey)),
          ]),
        );
      }).toList()),
    ]),
  );
}
