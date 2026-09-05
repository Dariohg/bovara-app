import 'dart:io';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import 'pdf_helpers.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// FICHA INDIVIDUAL PREMIUM
// ═══════════════════════════════════════════════════════════════════════════════

/// Generates a premium-quality animal PDF. Returns the path to the saved file.
Future<String> generarFichaAnimal(int ganadoId, WidgetRef ref) async {
  final db     = ref.read(appDatabaseProvider);
  final animal = await db.ganadoDao.getGanadoById(ganadoId).first;
  if (animal == null) throw Exception('Animal no encontrado');

  // ── Core data ──────────────────────────────────────────────────────────────
  final vacunas      = await db.saludDao.getHistorialPorAnimal(ganadoId);
  final pesajes      = await db.ganadoDao.watchPesajesPorAnimal(ganadoId).first;
  final reproduccion = await db.reproduccionDao.watchHistorialPorAnimal(ganadoId).first;
  final produccion   = await db.produccionDao.getProduccion(ganadoId).first;
  final fotos        = await db.ganadoDao.watchFotosPorAnimal(ganadoId).first;

  // ── Parents ────────────────────────────────────────────────────────────────
  GanadoData? madreDato;
  GanadoData? padreDato;
  String? madreTexto;
  String? padreTexto;
  if (animal.madreId != null) {
    madreDato = await db.ganadoDao.getGanadoById(animal.madreId!).first;
    madreTexto = madreDato?.nombre ?? madreDato?.numeroArete;
  }
  if (animal.padreId != null) {
    padreDato = await db.ganadoDao.getGanadoById(animal.padreId!).first;
    padreTexto = padreDato?.nombre ?? padreDato?.numeroArete;
  }
  padreTexto ??= animal.padreNombre;

  // ── Grandparents (best-effort) ─────────────────────────────────────────────
  GanadoData? abueloPaternoP; // padre del padre
  GanadoData? abueloPaternoM; // madre del padre
  GanadoData? abueloMaternoP; // padre de la madre
  GanadoData? abueloMaternoM; // madre de la madre
  try {
    if (padreDato?.padreId != null) {
      abueloPaternoP = await db.ganadoDao.getGanadoByIdOnce(padreDato!.padreId!);
    }
    if (padreDato?.madreId != null) {
      abueloPaternoM = await db.ganadoDao.getGanadoByIdOnce(padreDato!.madreId!);
    }
    if (madreDato?.padreId != null) {
      abueloMaternoP = await db.ganadoDao.getGanadoByIdOnce(madreDato!.padreId!);
    }
    if (madreDato?.madreId != null) {
      abueloMaternoM = await db.ganadoDao.getGanadoByIdOnce(madreDato!.madreId!);
    }
  } catch (_) {
    // Grandparent data is non-critical
  }

  // ── Crias (offspring) ──────────────────────────────────────────────────────
  List<GanadoData> crias = [];
  try {
    crias = await db.ganadoDao.watchCriasByMadreId(ganadoId).first;
  } catch (_) {
    // Offspring data is non-critical for PDF generation.
  }

  // ── Finanzas: costo directo acumulado ──────────────────────────────────────
  double costoDirecto = 0;
  try {
    costoDirecto = await db.finanzasDao.costoDirectoPorAnimal(ganadoId);
  } catch (_) {
    // Financial data is non-critical for PDF generation.
  }

  // ── Fonts ──────────────────────────────────────────────────────────────────
  final font     = await PdfGoogleFonts.openSansRegular();
  final fontBold = await PdfGoogleFonts.openSansBold();

  // ── Profile image ──────────────────────────────────────────────────────────
  pw.ImageProvider? profileImg;
  if (animal.imagenUrl != null && animal.imagenUrl!.isNotEmpty) {
    final f = File(animal.imagenUrl!);
    if (await f.exists()) profileImg = pw.MemoryImage(await f.readAsBytes());
  }

  final dateStr     = DateFormat('dd/MM/yyyy', 'es_MX').format(DateTime.now());
  final displayName = animal.nombre
      ?? (animal.numeroArete != null ? '#${animal.numeroArete}' : animal.tipo);
  final edadStr     = calcularEdadStr(animal.fechaNacimiento);
  final areteStatus = areteStatusText(animal.areteBoton, animal.areteBandera);
  final isVaca      = animal.tipo.toLowerCase() == 'vaca';

  // ── KPI computations ──────────────────────────────────────────────────────
  final double? pesoActual = pesajes.isNotEmpty ? pesajes.first.peso : null;
  final int totalVacunas   = vacunas.length;
  final int numCrias       = crias.length;

  double? promedioLeche;
  if (isVaca && produccion.isNotEmpty) {
    final total = produccion.fold<double>(0, (s, p) => s + p.litros);
    promedioLeche = total / produccion.length;
  }

  // ── Pre-build gallery (async file reads before addPage) ────────────────────
  pw.Widget? galleryWidget;
  if (fotos.isNotEmpty) galleryWidget = await _fichaGallery(fotos);

  // ── Build sorted pesajes for chart (ascending date) ────────────────────────
  final sortedPesajes = List<Pesaje>.from(pesajes)
    ..sort((a, b) => a.fecha.compareTo(b.fecha));

  // ═══════════════════════════════════════════════════════════════════════════
  // PDF Document
  // ═══════════════════════════════════════════════════════════════════════════
  final doc = pw.Document();

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4.copyWith(
        marginLeft: 2 * PdfPageFormat.cm,
        marginRight: 2 * PdfPageFormat.cm,
        marginTop: 1.8 * PdfPageFormat.cm,
        marginBottom: 1.8 * PdfPageFormat.cm,
      ),
      theme: pw.ThemeData.withFont(base: font, bold: fontBold),
      footer: (ctx) => buildFooter(ctx, dateStr),
      build: (ctx) => [
        // ── 1. HEADER ─────────────────────────────────────────────────────
        _fichaHeader(displayName, animal, dateStr),

        // ── 2. KPI SUMMARY ROW ────────────────────────────────────────────
        buildKpiRow([
          buildKpiBox(
            'Peso actual',
            pesoActual != null ? '${NumberFormat('#,##0', 'es_MX').format(pesoActual)} kg' : '--',
            kPrimary,
          ),
          buildKpiBox('Vacunas', '$totalVacunas', kKpiBlue),
          if (isVaca)
            buildKpiBox(
              'Prod. prom.',
              promedioLeche != null
                  ? '${NumberFormat('#,##0.0', 'es_MX').format(promedioLeche)} L/día'
                  : '--',
              kKpiTeal,
            ),
          buildKpiBox('Crias', '$numCrias', kKpiOrange),
          buildKpiBox(
            'Costo directo',
            costoDirecto > 0
                ? '\$${NumberFormat('#,##0', 'es_MX').format(costoDirecto)}'
                : '\$0',
            kKpiPurple,
          ),
        ]),

        pw.SizedBox(height: 12),

        // ── 3. BASIC INFO ─────────────────────────────────────────────────
        _fichaBasicInfo(
          animal, profileImg, madreTexto, padreTexto,
          edadStr: edadStr, areteStatus: areteStatus,
        ),

        pw.SizedBox(height: 16),

        // ── 4. FAMILY TREE ────────────────────────────────────────────────
        if (padreDato != null || madreDato != null || animal.padreNombre != null) ...[
          buildSectionTitle('Arbol Genealogico'),
          _fichaFamilyTree(
            animal: animal,
            padre: padreDato,
            madre: madreDato,
            abueloPaternoP: abueloPaternoP,
            abueloPaternoM: abueloPaternoM,
            abueloMaternoP: abueloMaternoP,
            abueloMaternoM: abueloMaternoM,
          ),
          pw.SizedBox(height: 16),
        ],

        // ── 5. WEIGHT HISTORY + CHART ─────────────────────────────────────
        buildSectionTitle('Historial de Peso'),
        if (pesajes.isEmpty)
          buildEmptyRow('Sin registros de peso')
        else ...[
          if (sortedPesajes.length >= 2)
            _fichaWeightChart(sortedPesajes),
          pw.SizedBox(height: 8),
          _fichaWeightSummary(sortedPesajes),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: ['Fecha', 'Peso (kg)', 'Notas'],
            data: pesajes.map((p) => [
              DateFormat('dd/MM/yyyy', 'es_MX').format(p.fecha),
              NumberFormat('#,##0.0', 'es_MX').format(p.peso),
              p.notas ?? '',
            ]).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: kWhite),
            headerDecoration: const pw.BoxDecoration(color: kPrimary),
            oddRowDecoration: const pw.BoxDecoration(color: kRowAlt),
            cellStyle: const pw.TextStyle(fontSize: 10),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            columnWidths: const {0: pw.FixedColumnWidth(72), 2: pw.FlexColumnWidth(2)},
          ),
        ],

        pw.SizedBox(height: 16),

        // ── 6. HEALTH HISTORY ─────────────────────────────────────────────
        buildSectionTitle('Historial Sanitario'),
        vacunas.isEmpty
            ? buildEmptyRow('Sin registros sanitarios')
            : pw.TableHelper.fromTextArray(
                headers: ['Fecha', 'Medicamento', 'Tipo', 'Origen'],
                data: vacunas.map((v) => [
                  DateFormat('dd/MM/yyyy', 'es_MX').format(v.fecha),
                  v.producto,
                  v.tipo,
                  v.esLote ? 'Lote' : 'Individual',
                ]).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: kWhite),
                headerDecoration: const pw.BoxDecoration(color: kPrimary),
                oddRowDecoration: const pw.BoxDecoration(color: kRowAlt),
                cellStyle: const pw.TextStyle(fontSize: 10),
                cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                columnWidths: const {0: pw.FixedColumnWidth(72), 3: pw.FixedColumnWidth(64)},
              ),

        pw.SizedBox(height: 16),

        // ── 7. REPRODUCTION TIMELINE ──────────────────────────────────────
        buildSectionTitle('Reproduccion'),
        reproduccion.isEmpty
            ? buildEmptyRow('Sin eventos reproductivos')
            : pw.TableHelper.fromTextArray(
                headers: ['Fecha', 'Tipo de evento', 'Observaciones'],
                data: reproduccion.map((r) => [
                  DateFormat('dd/MM/yyyy', 'es_MX').format(r.fechaEvento),
                  r.tipoEvento,
                  r.observaciones ?? '',
                ]).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: kWhite),
                headerDecoration: const pw.BoxDecoration(color: kPrimary),
                oddRowDecoration: const pw.BoxDecoration(color: kRowAlt),
                cellStyle: const pw.TextStyle(fontSize: 10),
                cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                columnWidths: const {0: pw.FixedColumnWidth(72)},
              ),

        // ── 8. MILK PRODUCTION (vacas only) ───────────────────────────────
        if (isVaca) ...[
          pw.SizedBox(height: 16),
          buildSectionTitle('Produccion de Leche'),
          produccion.isEmpty
              ? buildEmptyRow('Sin registros de produccion')
              : pw.TableHelper.fromTextArray(
                  headers: ['Fecha', 'Litros'],
                  data: produccion.map((pr) => [
                    DateFormat('dd/MM/yyyy', 'es_MX').format(pr.fecha),
                    NumberFormat('#,##0.0', 'es_MX').format(pr.litros),
                  ]).toList(),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: kWhite),
                  headerDecoration: const pw.BoxDecoration(color: kPrimary),
                  oddRowDecoration: const pw.BoxDecoration(color: kRowAlt),
                  cellStyle: const pw.TextStyle(fontSize: 10),
                  cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                ),
        ],

        // ── 9. OFFSPRING SECTION ──────────────────────────────────────────
        if (crias.isNotEmpty) ...[
          pw.SizedBox(height: 16),
          buildSectionTitle('Descendencia (${crias.length})'),
          pw.Wrap(
            spacing: 8,
            runSpacing: 8,
            children: crias.map((c) => buildCriaCard(c)).toList(),
          ),
        ],

        // ── 10. GALLERY ───────────────────────────────────────────────────
        if (galleryWidget != null) ...[
          pw.SizedBox(height: 16),
          buildSectionTitle('Galeria'),
          galleryWidget,
        ],
      ],
    ),
  );

  final identifier = (animal.nombre ?? animal.numeroArete ?? 'animal')
      .replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
  final fileName = 'ficha_${identifier}_${DateFormat('yyyyMMdd', 'es_MX').format(DateTime.now())}.pdf';
  return savePdf(doc, fileName);
}

// ═══════════════════════════════════════════════════════════════════════════════
// FICHA MEJORADA LEGACY
// ═══════════════════════════════════════════════════════════════════════════════

Future<void> generarFichaMejorada({
  required GanadoData animal,
  required List<EventosSanitario> vacunas,
  required List<Pesaje> pesajes,
  List<ProduccionLecheData>? produccion,
  List<GanadoData>? crias,
  List<GanadoFoto>? fotos,
}) async {
  final doc = pw.Document();
  final font = await PdfGoogleFonts.openSansRegular();
  final fontBold = await PdfGoogleFonts.openSansBold();

  pw.ImageProvider? profileImage;
  if (animal.imagenUrl != null) {
    final file = File(animal.imagenUrl!);
    if (file.existsSync()) profileImage = pw.MemoryImage(await file.readAsBytes());
  }

  String promedioLeche = 'N/A';
  if (animal.sexo == 'hembra' && produccion != null && produccion.isNotEmpty) {
    final double total = produccion.fold(0.0, (sum, item) => sum + item.litros);
    promedioLeche = '${NumberFormat('#,##0.0', 'es_MX').format(total / produccion.length)} L/día';
  }

  final List<pw.Widget> fotosWidgets = [];
  if (fotos != null && fotos.isNotEmpty) {
    for (var f in fotos.reversed.take(3).toList()) {
      final file = File(f.fotoPath);
      if (file.existsSync()) {
        final bytes = await file.readAsBytes();
        fotosWidgets.add(pw.Expanded(
          child: pw.Container(
            height: 120,
            margin: const pw.EdgeInsets.symmetric(horizontal: 4),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey400),
              borderRadius: pw.BorderRadius.circular(8),
              image: pw.DecorationImage(image: pw.MemoryImage(bytes)),
            ),
            child: pw.Align(
              alignment: pw.Alignment.bottomCenter,
              child: pw.Container(
                width: double.infinity,
                color: PdfColors.grey900,
                padding: const pw.EdgeInsets.all(2),
                child: pw.Text(DateFormat('dd/MM/yy', 'es_MX').format(f.fechaCaptura),
                    style: const pw.TextStyle(color: kWhite, fontSize: 8), textAlign: pw.TextAlign.center),
              ),
            ),
          ),
        ));
      }
    }
  }

  final padreInfo = animal.padreNombre ?? (animal.padreId != null ? 'Interno (ID ${animal.padreId})' : 'No reg.');
  final madreInfo = animal.madreId != null ? 'Interna (ID ${animal.madreId})' : 'No reg.';
  String edadStr = 'No registrada';
  if (animal.fechaNacimiento != null) {
    final now = DateTime.now();
    final dob = animal.fechaNacimiento!;
    int years = now.year - dob.year;
    int months = now.month - dob.month;
    if (months < 0 || (months == 0 && now.day < dob.day)) {
      years--;
      months += 12;
    }
    edadStr = years > 0 ? '$years años, $months meses' : '$months meses';
  }
  String infoAretes;
  if (animal.areteBoton && animal.areteBandera) {
    infoAretes = 'Ambos (Completo)';
  } else if (!animal.areteBoton && !animal.areteBandera) {
    infoAretes = 'Ninguno (Falta aretar)';
  } else if (animal.areteBoton) {
    infoAretes = 'Solo Botón (Falta Bandera)';
  } else {
    infoAretes = 'Solo Bandera (Falta Botón)';
  }

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      theme: pw.ThemeData.withFont(base: font, bold: fontBold),
      build: (pw.Context context) => [
        pw.Container(
          padding: const pw.EdgeInsets.all(20),
          decoration: const pw.BoxDecoration(color: kPrimary, borderRadius: pw.BorderRadius.vertical(top: pw.Radius.circular(10))),
          child: pw.Row(children: [
            pw.Container(
              width: 120, height: 120,
              decoration: pw.BoxDecoration(
                shape: pw.BoxShape.circle, color: kWhite,
                border: pw.Border.all(color: kWhite, width: 3),
                image: profileImage != null ? pw.DecorationImage(image: profileImage) : null,
              ),
              child: profileImage == null
                  ? pw.Center(child: pw.Text(animal.tipo.substring(0, 1).toUpperCase(),
                      style: pw.TextStyle(fontSize: 40, color: kPrimary, fontWeight: pw.FontWeight.bold)))
                  : null,
            ),
            pw.SizedBox(width: 25),
            pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text(animal.nombre ?? 'Sin Nombre', style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold, color: kWhite)),
              pw.Text("Arete: ${animal.numeroArete ?? 'No registrado'}", style: const pw.TextStyle(fontSize: 18, color: kWhite)),
              pw.SizedBox(height: 6),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: pw.BoxDecoration(color: kWhite, borderRadius: pw.BorderRadius.circular(6)),
                child: pw.Text(animal.estado.toUpperCase(), style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: kPrimary)),
              ),
            ]),
          ]),
        ),
        pw.Container(
          padding: const pw.EdgeInsets.all(15),
          decoration: pw.BoxDecoration(border: pw.Border.all(color: kGrey, width: 2), borderRadius: const pw.BorderRadius.vertical(bottom: pw.Radius.circular(10))),
          child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Expanded(child: pw.Column(children: [
              buildLegacyInfoRow('Tipo', animal.tipo.toUpperCase()),
              buildLegacyInfoRow('Sexo', animal.sexo.toUpperCase()),
              buildLegacyInfoRow('Color', animal.color ?? 'No reg.'),
              buildLegacyInfoRow('Edad', edadStr),
            ])),
            pw.SizedBox(width: 20),
            pw.Expanded(child: pw.Column(children: [
              buildLegacyInfoRow('Nacimiento', animal.fechaNacimiento != null ? DateFormat('dd/MM/yyyy', 'es_MX').format(animal.fechaNacimiento!) : '-'),
              buildLegacyInfoRow('Padre', padreInfo),
              buildLegacyInfoRow('Madre', madreInfo),
              buildLegacyInfoRow('Id. Visual', infoAretes),
            ])),
          ]),
        ),
        pw.SizedBox(height: 15),
        if (animal.sexo == 'hembra')
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(10),
            color: PdfColors.blue50,
            child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
              pw.Text('Promedio de Producción:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
              pw.Text(promedioLeche, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16, color: PdfColors.blue900)),
            ]),
          ),
        pw.SizedBox(height: 20),
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            buildLegacySectionTitle('Historial Sanitario'),
            if (vacunas.isEmpty)
              pw.Text('Sin registros', style: const pw.TextStyle(color: PdfColors.grey))
            else
              pw.TableHelper.fromTextArray(
                headers: ['Fecha', 'Producto'],
                data: vacunas.take(10).map((v) => [DateFormat('dd/MM/yy', 'es_MX').format(v.fecha), v.producto]).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9, color: kWhite),
                headerDecoration: const pw.BoxDecoration(color: kAccent),
                cellStyle: const pw.TextStyle(fontSize: 9),
              ),
          ])),
          pw.SizedBox(width: 15),
          pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            buildLegacySectionTitle('Historial de Peso'),
            if (pesajes.isEmpty)
              pw.Text('Sin registros', style: const pw.TextStyle(color: PdfColors.grey))
            else
              pw.TableHelper.fromTextArray(
                headers: ['Fecha', 'Kg'],
                data: pesajes.take(10).map((p) => [DateFormat('dd/MM/yy', 'es_MX').format(p.fecha), '${p.peso}']).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9, color: kWhite),
                headerDecoration: const pw.BoxDecoration(color: kAccent),
                cellStyle: const pw.TextStyle(fontSize: 9),
              ),
          ])),
        ]),
        pw.SizedBox(height: 20),
        if (crias != null && crias.isNotEmpty) ...[
          buildLegacySectionTitle('Descendencia (${crias.length})'),
          pw.Wrap(spacing: 10, runSpacing: 10, children: crias.map((cria) {
            return pw.Container(
              width: 140,
              padding: const pw.EdgeInsets.all(5),
              decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300), borderRadius: pw.BorderRadius.circular(5)),
              child: pw.Row(children: [
                pw.Container(width: 6, height: 6, decoration: pw.BoxDecoration(color: cria.sexo == 'macho' ? PdfColors.blue : PdfColors.pink, shape: pw.BoxShape.circle)),
                pw.SizedBox(width: 6),
                pw.Expanded(child: pw.Text("${cria.numeroArete ?? '-'} (${cria.nombre ?? ''})", style: const pw.TextStyle(fontSize: 9), maxLines: 1, overflow: pw.TextOverflow.clip)),
              ]),
            );
          }).toList()),
          pw.SizedBox(height: 20),
        ],
        if (fotosWidgets.isNotEmpty) ...[
          buildLegacySectionTitle('Galería Reciente'),
          pw.Row(children: fotosWidgets),
        ],
        pw.SizedBox(height: 20),
        pw.Divider(color: kPrimary),
        pw.Center(child: pw.Text('Generado por Bovara App', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey))),
      ],
    ),
  );

  final String nombreArchivo = animal.numeroArete ?? 'ficha_${animal.id}';
  await Printing.sharePdf(bytes: await doc.save(), filename: 'Ficha_$nombreArchivo.pdf');
}

// ═══════════════════════════════════════════════════════════════════════════════
// PRIVATE HELPERS — Ficha Individual Premium
// ═══════════════════════════════════════════════════════════════════════════════

pw.Widget _fichaHeader(String displayName, GanadoData animal, String dateStr) {
  final areteText = animal.numeroArete != null ? 'Arete: #${animal.numeroArete}' : '';
  return pw.Container(
    width: double.infinity,
    padding: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    decoration: pw.BoxDecoration(
      color: kPrimary,
      borderRadius: pw.BorderRadius.circular(8),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('BOVARA',
              style: pw.TextStyle(fontSize: 11, color: kAccent, fontWeight: pw.FontWeight.bold, letterSpacing: 3)),
          pw.SizedBox(height: 2),
          pw.Text('Ficha Animal Premium',
              style: pw.TextStyle(fontSize: 20, color: kWhite, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          pw.Text(displayName, style: const pw.TextStyle(fontSize: 14, color: kWhite)),
          if (areteText.isNotEmpty)
            pw.Text(areteText, style: const pw.TextStyle(fontSize: 10, color: kAccent)),
        ]),
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
          pw.Text(dateStr, style: const pw.TextStyle(fontSize: 10, color: kAccent)),
          pw.SizedBox(height: 6),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: pw.BoxDecoration(color: kWhite, borderRadius: pw.BorderRadius.circular(12)),
            child: pw.Text(animal.estado.toUpperCase(),
                style: pw.TextStyle(fontSize: 9, color: kPrimary, fontWeight: pw.FontWeight.bold)),
          ),
        ]),
      ],
    ),
  );
}

pw.Widget _fichaBasicInfo(
  GanadoData animal,
  pw.ImageProvider? img,
  String? madreTexto,
  String? padreTexto, {
  required String edadStr,
  required String areteStatus,
}) {
  final leftCol = [
    ['Tipo',    animal.tipo.toUpperCase()],
    ['Sexo',    animal.sexo.toUpperCase()],
    ['Color',   animal.color ?? 'No registrado'],
    ['Raza',    animal.raza ?? 'No registrada'],
    ['Estado',  animal.estado.toUpperCase()],
  ];
  final rightCol = [
    ['Nacimiento', animal.fechaNacimiento != null ? DateFormat('dd/MM/yyyy', 'es_MX').format(animal.fechaNacimiento!) : '--'],
    ['Edad',       edadStr],
    ['Madre',      madreTexto ?? '--'],
    ['Padre',      padreTexto ?? '--'],
    ['Aretes',     areteStatus],
  ];
  if (animal.notas != null && animal.notas!.isNotEmpty) {
    leftCol.add(['Notas', animal.notas!]);
  }

  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      if (img != null)
        pw.Container(
          width: 100, height: 100,
          margin: const pw.EdgeInsets.only(right: 16),
          decoration: pw.BoxDecoration(
            borderRadius: pw.BorderRadius.circular(8),
            border: pw.Border.all(color: kAccent, width: 1.5),
            image: pw.DecorationImage(image: img),
          ),
        ),
      pw.Expanded(child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: leftCol.map((r) => buildInfoRow(r[0], r[1])).toList(),
          )),
          pw.SizedBox(width: 16),
          pw.Expanded(child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: rightCol.map((r) => buildInfoRow(r[0], r[1])).toList(),
          )),
        ],
      )),
    ],
  );
}

/// Simplified genealogy tree with up to 2 levels of ancestors.
pw.Widget _fichaFamilyTree({
  required GanadoData animal,
  GanadoData? padre,
  GanadoData? madre,
  GanadoData? abueloPaternoP,
  GanadoData? abueloPaternoM,
  GanadoData? abueloMaternoP,
  GanadoData? abueloMaternoM,
}) {
  // Helper to build a generation column (grandparent pair).
  pw.Widget gpColumn(GanadoData? gp1, GanadoData? gp2) {
    return pw.Column(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        buildAncestorNode(gp1?.numeroArete, gp1?.nombre),
        pw.SizedBox(height: 4),
        buildAncestorNode(gp2?.numeroArete, gp2?.nombre),
      ],
    );
  }

  final hasGrandparents = abueloPaternoP != null || abueloPaternoM != null
      || abueloMaternoP != null || abueloMaternoM != null;

  return pw.Container(
    padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 4),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: kGrey),
      borderRadius: pw.BorderRadius.circular(6),
      color: kWhite,
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.center,
      children: [
        // Grandparents column (if any)
        if (hasGrandparents) ...[
          pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              pw.Text('Abuelos paternos', style: const pw.TextStyle(fontSize: 7, color: kTextGrey)),
              pw.SizedBox(height: 3),
              gpColumn(abueloPaternoP, abueloPaternoM),
              pw.SizedBox(height: 10),
              pw.Text('Abuelos maternos', style: const pw.TextStyle(fontSize: 7, color: kTextGrey)),
              pw.SizedBox(height: 3),
              gpColumn(abueloMaternoP, abueloMaternoM),
            ],
          ),
          pw.SizedBox(width: 10),
          pw.Container(width: 16, height: 1, color: kTextGrey),
          pw.SizedBox(width: 6),
        ],
        // Parents column
        pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          children: [
            pw.Text('Padre', style: pw.TextStyle(fontSize: 7, color: kTextGrey, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 2),
            buildAncestorNode(
              padre?.numeroArete,
              padre?.nombre ?? animal.padreNombre,
            ),
            pw.SizedBox(height: 10),
            pw.Text('Madre', style: pw.TextStyle(fontSize: 7, color: kTextGrey, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 2),
            buildAncestorNode(madre?.numeroArete, madre?.nombre),
          ],
        ),
        pw.SizedBox(width: 6),
        pw.Container(width: 16, height: 1, color: kPrimary),
        pw.SizedBox(width: 6),
        // Current animal (centre, highlighted)
        pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          children: [
            pw.Text('Animal', style: pw.TextStyle(fontSize: 7, color: kPrimary, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 2),
            buildAncestorNode(animal.numeroArete, animal.nombre, highlight: true),
          ],
        ),
      ],
    ),
  );
}

/// Line chart of weight history.
pw.Widget _fichaWeightChart(List<Pesaje> sortedPesajes) {
  // Map each pesaje to sequential index on X axis, weight on Y axis
  final dateLabels = sortedPesajes
      .map((p) => DateFormat('dd/MM/yy', 'es_MX').format(p.fecha))
      .toList();
  final chartData = <pw.PointChartValue>[];
  for (var i = 0; i < sortedPesajes.length; i++) {
    chartData.add(pw.PointChartValue(i.toDouble(), sortedPesajes[i].peso));
  }

  // Compute Y axis range
  final weights = sortedPesajes.map((p) => p.peso).toList();
  final minW = weights.reduce(math.min);
  final maxW = weights.reduce(math.max);
  final yMargin = math.max((maxW - minW) * 0.15, 5.0);
  final yMin = (minW - yMargin).floorToDouble();
  final yMax = (maxW + yMargin).ceilToDouble();
  // Generate ~5 evenly spaced Y ticks
  final yStep = math.max(((yMax - yMin) / 5).ceilToDouble(), 1.0);
  final yValues = <double>[];
  for (var v = yMin; v <= yMax; v += yStep) {
    yValues.add(v);
  }
  if (yValues.last < yMax) yValues.add(yMax);

  return pw.SizedBox(
    height: 150,
    child: pw.Chart(
      grid: pw.CartesianGrid(
        xAxis: pw.FixedAxis<int>(
          List<int>.generate(dateLabels.length, (i) => i),
          format: (v) { final i = v.toInt(); return i >= 0 && i < dateLabels.length ? dateLabels[i] : ''; },
          textStyle: const pw.TextStyle(fontSize: 6, color: kTextGrey),
          marginStart: 6,
          marginEnd: 6,
          ticks: true,
          angle: dateLabels.length > 6 ? 45 : 0,
        ),
        yAxis: pw.FixedAxis<double>(
          yValues,
          format: (v) => '${v.toInt()}',
          textStyle: const pw.TextStyle(fontSize: 7, color: kTextGrey),
          divisions: true,
          divisionsColor: kGrey,
        ),
      ),
      datasets: [
        pw.LineDataSet(
          data: chartData,
          color: kPrimary,
          lineWidth: 1.5,
          pointColor: kDarkGreen,
          drawSurface: true,
          surfaceColor: kAccent,
          surfaceOpacity: 0.15,
          isCurved: sortedPesajes.length > 3,
        ),
      ],
    ),
  );
}

/// Weight history summary stats row.
pw.Widget _fichaWeightSummary(List<Pesaje> sortedPesajes) {
  if (sortedPesajes.isEmpty) return pw.SizedBox();

  final pesoInicial = sortedPesajes.first.peso;
  final pesoActual  = sortedPesajes.last.peso;
  final gananciaTotal = pesoActual - pesoInicial;

  String gananciaXMes = '--';
  if (sortedPesajes.length >= 2) {
    final dias = sortedPesajes.last.fecha.difference(sortedPesajes.first.fecha).inDays;
    if (dias > 0) {
      final meses = dias / 30.44;
      gananciaXMes = '${NumberFormat('#,##0.0', 'es_MX').format(gananciaTotal / meses)} kg';
    }
  }

  return pw.Container(
    padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    decoration: pw.BoxDecoration(
      color: kLightGreen,
      borderRadius: pw.BorderRadius.circular(4),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
      children: [
        _summaryItem('Peso inicial', '${NumberFormat('#,##0.0', 'es_MX').format(pesoInicial)} kg'),
        _summaryItem('Peso actual', '${NumberFormat('#,##0.0', 'es_MX').format(pesoActual)} kg'),
        _summaryItem('Ganancia total', '${gananciaTotal >= 0 ? "+" : ""}${NumberFormat('#,##0.0', 'es_MX').format(gananciaTotal)} kg'),
        _summaryItem('Ganancia/mes', gananciaXMes),
      ],
    ),
  );
}

pw.Widget _summaryItem(String label, String value) {
  return pw.Column(children: [
    pw.Text(value, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: kDarkGreen)),
    pw.Text(label, style: const pw.TextStyle(fontSize: 7, color: kTextGrey)),
  ]);
}

Future<pw.Widget> _fichaGallery(List<GanadoFoto> fotos) async {
  final widgets = <pw.Widget>[];
  for (final f in fotos.take(4)) {
    final file = File(f.fotoPath);
    if (!await file.exists()) continue;
    final bytes = await file.readAsBytes();
    widgets.add(pw.Expanded(
      child: pw.Container(
        height: 90,
        margin: const pw.EdgeInsets.only(right: 6),
        decoration: pw.BoxDecoration(
          borderRadius: pw.BorderRadius.circular(6),
          border: pw.Border.all(color: kGrey, width: 0.5),
          image: pw.DecorationImage(image: pw.MemoryImage(bytes)),
        ),
        child: pw.Align(
          alignment: pw.Alignment.bottomCenter,
          child: pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(2),
            color: PdfColors.grey900,
            child: pw.Text(
              DateFormat('dd/MM/yy', 'es_MX').format(f.fechaCaptura),
              style: const pw.TextStyle(color: kWhite, fontSize: 6),
              textAlign: pw.TextAlign.center,
            ),
          ),
        ),
      ),
    ));
  }
  if (widgets.isEmpty) return pw.SizedBox();
  return pw.Row(children: widgets);
}
