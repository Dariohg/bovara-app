import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/database/app_database.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// Brand colours
// ═══════════════════════════════════════════════════════════════════════════════

const PdfColor kPrimary  = PdfColor.fromInt(0xFF2E7D32);
const PdfColor kAccent   = PdfColor.fromInt(0xFF81C784);
const PdfColor kRowAlt   = PdfColor.fromInt(0xFFF1F8E9);
const PdfColor kGrey     = PdfColor.fromInt(0xFFEEEEEE);
const PdfColor kWhite    = PdfColor.fromInt(0xFFFFFFFF);
const PdfColor kBlack    = PdfColor.fromInt(0xFF212121);
const PdfColor kTextGrey = PdfColor.fromInt(0xFF757575);

// ═══════════════════════════════════════════════════════════════════════════════
// Shared widget builders
// ═══════════════════════════════════════════════════════════════════════════════

pw.Widget buildFooter(pw.Context ctx, String dateStr) {
  return pw.Container(
    padding: const pw.EdgeInsets.only(top: 6),
    decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: kGrey))),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text('Generado por Bovara', style: const pw.TextStyle(fontSize: 8, color: kTextGrey)),
        pw.Text(dateStr, style: const pw.TextStyle(fontSize: 8, color: kTextGrey)),
        pw.Text('Página ${ctx.pageNumber} de ${ctx.pagesCount}', style: const pw.TextStyle(fontSize: 8, color: kTextGrey)),
      ],
    ),
  );
}

pw.Widget buildSectionTitle(String title) {
  return pw.Container(
    margin: const pw.EdgeInsets.only(bottom: 6),
    padding: const pw.EdgeInsets.only(bottom: 3),
    decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: kPrimary, width: 1.5))),
    child: pw.Text(title, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: kPrimary)),
  );
}

pw.Widget buildEmptyRow(String text) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 4),
    child: pw.Text(text, style: pw.TextStyle(fontSize: 10, color: kTextGrey, fontStyle: pw.FontStyle.italic)),
  );
}

pw.Widget buildInfoRow(String label, String value) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 5),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text('$label:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey800)),
        pw.Flexible(child: pw.Text(value, style: const pw.TextStyle(fontSize: 10, color: kBlack), textAlign: pw.TextAlign.right)),
      ],
    ),
  );
}

String tipoLabel(String tipo) {
  switch (tipo) {
    case 'toro':    return 'Toros';
    case 'vaca':    return 'Vacas';
    case 'becerro': return 'Becerros';
    case 'becerra': return 'Becerras';
    default:        return tipo.toUpperCase();
  }
}

String estadoLabel(String estado) {
  switch (estado) {
    case 'activo':  return 'Activo';
    case 'vendido': return 'Vendido';
    case 'muerto':  return 'Muerto';
    default:        return estado;
  }
}

// ── Saves PDF bytes to a temp file, returns path ─────────────────────────────
Future<String> savePdf(pw.Document doc, String fileName) async {
  final bytes  = await doc.save();
  final tmpDir = await getTemporaryDirectory();
  final file   = File(p.join(tmpDir.path, fileName));
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

/// Returns a publicly accessible path (Downloads/Bovara on Android,
/// app Documents on iOS).
Future<String> obtenerRutaPublica(String fileName) async {
  Directory targetDir;
  if (Platform.isAndroid) {
    Directory? dl;
    try { dl = await getDownloadsDirectory(); } catch (_) {}
    dl ??= Directory('/storage/emulated/0/Download');
    targetDir = Directory(p.join(dl.path, 'Bovara'));
  } else {
    targetDir = await getApplicationDocumentsDirectory();
  }
  if (!await targetDir.exists()) await targetDir.create(recursive: true);
  return p.join(targetDir.path, fileName);
}

// ─── Legacy helpers (kept for generarFichaMejorada) ──────────────────────────

pw.Widget buildLegacyInfoRow(String label, String value) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 4),
    child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
      pw.Text('$label:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: PdfColors.grey800)),
      pw.Text(value, style: const pw.TextStyle(fontSize: 10, color: kBlack)),
    ]),
  );
}

pw.Widget buildLegacySectionTitle(String title) {
  return pw.Container(
    margin: const pw.EdgeInsets.only(bottom: 8),
    padding: const pw.EdgeInsets.only(bottom: 2),
    decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: kPrimary, width: 1.5))),
    child: pw.Text(title, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: kPrimary)),
  );
}

pw.Widget buildSingleColumnList(List<GanadoData> lista) =>
    pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: lista.map(buildAnimalRow).toList());

pw.Widget buildTwoColumnList(List<GanadoData> lista) {
  final half = (lista.length / 2).ceil();
  return pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
    pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: lista.sublist(0, half).map(buildAnimalRow).toList())),
    pw.SizedBox(width: 10),
    pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: lista.sublist(half).map(buildAnimalRow).toList())),
  ]);
}

pw.Widget buildAnimalRow(GanadoData g) {
  String estadoArete;
  if (g.areteBoton && g.areteBandera) {
    estadoArete = '';
  } else if (g.areteBoton && !g.areteBandera) {
    estadoArete = '(Solo Botón)';
  } else if (!g.areteBoton && g.areteBandera) {
    estadoArete = '(Solo Bandera)';
  } else {
    estadoArete = '(Sin aretes físicos)';
  }
  return pw.Padding(
    padding: const pw.EdgeInsets.only(left: 10, bottom: 4),
    child: pw.RichText(text: pw.TextSpan(children: [
      const pw.TextSpan(text: '• ', style: pw.TextStyle(color: kPrimary)),
      pw.TextSpan(text: g.numeroArete, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
      if (estadoArete.isNotEmpty)
        pw.TextSpan(text: '  $estadoArete', style: const pw.TextStyle(fontSize: 9, color: PdfColors.redAccent)),
    ])),
  );
}

// ═══════════════════════════════════════════════════════════════════════════════
// Premium Ficha helpers  (added for Ficha Individual PDF Premium)
// ═══════════════════════════════════════════════════════════════════════════════

/// Additional KPI‐box colours
const PdfColor kKpiBlue    = PdfColor.fromInt(0xFF1565C0);
const PdfColor kKpiOrange  = PdfColor.fromInt(0xFFEF6C00);
const PdfColor kKpiTeal    = PdfColor.fromInt(0xFF00897B);
const PdfColor kKpiPurple  = PdfColor.fromInt(0xFF6A1B9A);
const PdfColor kKpiRed     = PdfColor.fromInt(0xFFC62828);
const PdfColor kDarkGreen  = PdfColor.fromInt(0xFF1B5E20);
const PdfColor kLightGreen = PdfColor.fromInt(0xFFE8F5E9);

/// A single KPI metric box with colored background.
pw.Widget buildKpiBox(String label, String value, PdfColor bgColor) {
  return pw.Expanded(
    child: pw.Container(
      margin: const pw.EdgeInsets.symmetric(horizontal: 3),
      padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: pw.BoxDecoration(
        color: bgColor,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: kWhite,
            ),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 7, color: kWhite),
            textAlign: pw.TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    ),
  );
}

/// A row of KPI metric boxes.
pw.Widget buildKpiRow(List<pw.Widget> boxes) {
  return pw.Container(
    margin: const pw.EdgeInsets.only(top: 10, bottom: 6),
    child: pw.Row(children: boxes),
  );
}

/// A single ancestor node in the family tree.
pw.Widget buildAncestorNode(String? arete, String? nombre, {bool highlight = false}) {
  final displayText = nombre ?? arete ?? 'No registrado';
  final subText = (nombre != null && arete != null) ? '#$arete' : null;
  return pw.Container(
    width: 110,
    padding: const pw.EdgeInsets.all(6),
    decoration: pw.BoxDecoration(
      color: highlight ? kLightGreen : kWhite,
      border: pw.Border.all(
        color: highlight ? kPrimary : kGrey,
        width: highlight ? 1.5 : 1,
      ),
      borderRadius: pw.BorderRadius.circular(4),
    ),
    child: pw.Column(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        pw.Text(
          displayText,
          style: pw.TextStyle(
            fontSize: highlight ? 9 : 8,
            fontWeight: highlight ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: kBlack,
          ),
          textAlign: pw.TextAlign.center,
          maxLines: 1,
          overflow: pw.TextOverflow.clip,
        ),
        if (subText != null)
          pw.Text(
            subText,
            style: const pw.TextStyle(fontSize: 7, color: kTextGrey),
            textAlign: pw.TextAlign.center,
          ),
      ],
    ),
  );
}

/// Small connector line widget for family tree.
pw.Widget buildTreeConnector({double width = 1, double height = 10}) {
  return pw.Container(
    width: width,
    height: height,
    color: kTextGrey,
  );
}

/// A compact cria (offspring) card for the offspring grid.
pw.Widget buildCriaCard(GanadoData cria) {
  final sexoColor = cria.sexo.toLowerCase() == 'macho'
      ? const PdfColor.fromInt(0xFF1976D2)
      : const PdfColor.fromInt(0xFFD81B60);
  final estadoStr = cria.estado.toLowerCase();
  final isActive = estadoStr == 'activo';

  String edadStr = '';
  if (cria.fechaNacimiento != null) {
    final now = DateTime.now();
    final fn = cria.fechaNacimiento!;
    int y = now.year - fn.year;
    int m = now.month - fn.month;
    if (m < 0 || (m == 0 && now.day < fn.day)) { y--; m += 12; }
    edadStr = y > 0 ? '$y a, $m m' : '$m m';
  }

  return pw.Container(
    width: 155,
    padding: const pw.EdgeInsets.all(6),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: isActive ? kAccent : kGrey, width: 0.8),
      borderRadius: pw.BorderRadius.circular(4),
      color: isActive ? kLightGreen : kWhite,
    ),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: 7, height: 7,
          margin: const pw.EdgeInsets.only(top: 2, right: 4),
          decoration: pw.BoxDecoration(color: sexoColor, shape: pw.BoxShape.circle),
        ),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                cria.nombre ?? cria.numeroArete ?? 'Sin ID',
                style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: kBlack),
                maxLines: 1,
                overflow: pw.TextOverflow.clip,
              ),
              if (cria.nombre != null && cria.numeroArete != null)
                pw.Text('#${cria.numeroArete}', style: const pw.TextStyle(fontSize: 7, color: kTextGrey)),
              pw.Row(children: [
                if (edadStr.isNotEmpty)
                  pw.Text(edadStr, style: const pw.TextStyle(fontSize: 7, color: kTextGrey)),
                if (edadStr.isNotEmpty) pw.Text('  ', style: const pw.TextStyle(fontSize: 7)),
                pw.Text(
                  isActive ? 'Activo' : estadoStr,
                  style: pw.TextStyle(
                    fontSize: 7,
                    color: isActive ? kPrimary : kKpiRed,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ]),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Calculates edad string from a birth date.
String calcularEdadStr(DateTime? fechaNacimiento) {
  if (fechaNacimiento == null) return 'No registrada';
  final now = DateTime.now();
  final dob = fechaNacimiento;
  int y = now.year - dob.year;
  int m = now.month - dob.month;
  if (m < 0 || (m == 0 && now.day < dob.day)) { y--; m += 12; }
  return y > 0
      ? '$y ${y == 1 ? "año" : "años"} y $m ${m == 1 ? "mes" : "meses"}'
      : '$m ${m == 1 ? "mes" : "meses"}';
}

/// Arete status text.
String areteStatusText(bool boton, bool bandera) {
  if (boton && bandera) return 'Completo (Boton + Bandera)';
  if (boton) return 'Solo Boton';
  if (bandera) return 'Solo Bandera';
  return 'Sin aretes fisicos';
}
