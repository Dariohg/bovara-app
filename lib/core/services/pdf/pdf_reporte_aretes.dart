import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import 'pdf_helpers.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// REPORTE DE ARETES
// ═══════════════════════════════════════════════════════════════════════════════

Future<void> generarReporteEstadoAretes(List<GanadoData> ganadoList) async {
  final doc = pw.Document();
  final font = await PdfGoogleFonts.openSansRegular();
  final fontBold = await PdfGoogleFonts.openSansBold();

  final Map<String, List<GanadoData>> grupos = {};
  for (var g in ganadoList) {
    final tipo = g.tipo.toUpperCase();
    if (!grupos.containsKey(tipo)) grupos[tipo] = [];
    grupos[tipo]!.add(g);
  }
  const order = ['TORO', 'VACA', 'TORITO', 'BECERRO', 'BECERRA'];
  final sortedKeys = grupos.keys.toList()
    ..sort((a, b) {
      final ia = order.indexOf(a);
      final ib = order.indexOf(b);
      return (ia == -1 ? 999 : ia).compareTo(ib == -1 ? 999 : ib);
    });

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      theme: pw.ThemeData.withFont(base: font, bold: fontBold),
      build: (pw.Context context) => [
        pw.Header(
          level: 0,
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Reporte de Identificación (Aretes)',
                  style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: kPrimary)),
              pw.Text(DateFormat('dd/MM/yyyy', 'es_MX').format(DateTime.now()),
                  style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
            ],
          ),
        ),
        pw.SizedBox(height: 20),
        ...sortedKeys.map((tipo) {
          final lista = grupos[tipo]!;
          final registrados = lista.where((g) => g.numeroArete != null && g.numeroArete!.trim().isNotEmpty).toList();
          final sinRegistro = lista.length - registrados.length;
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 20),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                  color: kGrey,
                  child: pw.Text(tipo, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                ),
                pw.SizedBox(height: 10),
                if (registrados.length > 10)
                  buildTwoColumnList(registrados)
                else
                  buildSingleColumnList(registrados),
                if (sinRegistro > 0)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(left: 10, top: 5),
                    child: pw.Text('• $sinRegistro sin arete (No registrados)',
                        style: pw.TextStyle(fontStyle: pw.FontStyle.italic, color: PdfColors.grey700)),
                  ),
                if (lista.isEmpty)
                  pw.Text('Sin animales.', style: pw.TextStyle(fontStyle: pw.FontStyle.italic)),
              ],
            ),
          );
        }),
      ],
    ),
  );
  await Printing.sharePdf(bytes: await doc.save(), filename: 'reporte_aretes_bovara.pdf');
}
