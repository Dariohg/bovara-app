import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../database/app_database.dart';
import 'pdf/pdf_helpers.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// Data class
// ═══════════════════════════════════════════════════════════════════════════════

class ResumenData {
  final DateTime desde;
  final DateTime hasta;

  // Hato
  final int totalCabezas;
  final int activos;
  final int altasPeriodo;
  final int ventasPeriodo;
  final int muertesPeriodo;

  // Salud
  final int vacunacionesRealizadas;
  final int tratamientosRealizados;

  // Reproduccion
  final int serviciosRealizados; // montas + inseminaciones
  final int partosRegistrados;
  final int diagnosticosPrennez; // palpaciones con resultado 'preñada'

  // Produccion
  final double litrosTotales;
  final int vacasEnOrdena;

  // Pesajes
  final int pesajesRealizados;
  final double pesoPromedio;

  // Finanzas
  final double ingresos;
  final double gastos;
  final double ventasGanado;

  // Alertas
  final int alertasUrgentes;

  const ResumenData({
    required this.desde,
    required this.hasta,
    required this.totalCabezas,
    required this.activos,
    required this.altasPeriodo,
    required this.ventasPeriodo,
    required this.muertesPeriodo,
    required this.vacunacionesRealizadas,
    required this.tratamientosRealizados,
    required this.serviciosRealizados,
    required this.partosRegistrados,
    required this.diagnosticosPrennez,
    required this.litrosTotales,
    required this.vacasEnOrdena,
    required this.pesajesRealizados,
    required this.pesoPromedio,
    required this.ingresos,
    required this.gastos,
    required this.ventasGanado,
    required this.alertasUrgentes,
  });

  double get balance => ingresos + ventasGanado - gastos;
}

// ═══════════════════════════════════════════════════════════════════════════════
// Service
// ═══════════════════════════════════════════════════════════════════════════════

class ResumenService {
  final AppDatabase db;

  ResumenService(this.db);

  // ── Build ResumenData from database ──────────────────────────────────────

  Future<ResumenData> buildResumen(DateTime desde, DateTime hasta) async {
    // Hato — use SQL aggregates instead of loading all rows
    final hatoRow = await db.customSelect(
      'SELECT COUNT(*) AS total, '
      "SUM(CASE WHEN estado = 'activo' THEN 1 ELSE 0 END) AS activos "
      'FROM ganado',
    ).getSingle();
    final totalCabezas = hatoRow.read<int>('total');
    final activos = hatoRow.read<int>('activos');

    final altasRow = await db.customSelect(
      'SELECT COUNT(*) AS total FROM ganado '
      'WHERE fecha_registro >= ? AND fecha_registro <= ?',
      variables: [
        Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
        Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
      ],
    ).getSingle();
    final altasPeriodo = altasRow.read<int>('total');

    // Ventas y muertes from eventos_salida
    final ventasMuertes = await db
        .customSelect(
          'SELECT tipo_evento, COUNT(*) AS total FROM eventos_salida '
          'WHERE fecha_evento >= ? AND fecha_evento <= ? '
          'GROUP BY tipo_evento',
          variables: [
            Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
            Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
          ],
        )
        .get();
    int ventasPeriodo = 0, muertesPeriodo = 0;
    for (final row in ventasMuertes) {
      final tipo = row.read<String>('tipo_evento');
      final count = row.read<int>('total');
      if (tipo == 'venta') ventasPeriodo = count;
      if (tipo == 'muerte') muertesPeriodo = count;
    }

    // Salud — group by tipo
    final saludRows = await db
        .customSelect(
          'SELECT tipo, COUNT(*) AS total FROM eventos_sanitarios '
          'WHERE fecha >= ? AND fecha <= ? '
          'GROUP BY tipo',
          variables: [
            Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
            Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
          ],
        )
        .get();
    int vacunaciones = 0, tratamientos = 0;
    for (final row in saludRows) {
      final tipo = row.read<String>('tipo').toLowerCase();
      final count = row.read<int>('total');
      if (tipo == 'vacuna' ||
          tipo == 'desparasitacion' ||
          tipo == 'desparasitación' ||
          tipo == 'vitamina') {
        vacunaciones += count;
      } else {
        tratamientos += count;
      }
    }

    // Reproduccion — group by tipo_evento
    final reproRows = await db
        .customSelect(
          'SELECT tipo_evento, COUNT(*) AS total FROM eventos_reproductivos '
          'WHERE fecha_evento >= ? AND fecha_evento <= ? '
          'GROUP BY tipo_evento',
          variables: [
            Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
            Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
          ],
        )
        .get();
    int servicios = 0, partos = 0;
    for (final row in reproRows) {
      final tipo = row.read<String>('tipo_evento').toLowerCase();
      final count = row.read<int>('total');
      if (tipo == 'monta' || tipo == 'inseminacion') servicios += count;
      if (tipo == 'parto') partos += count;
    }

    // Diagnosticos de prenez: palpaciones with resultado = 'preñada'
    final diagnPrennezRow = await db
        .customSelect(
          'SELECT COUNT(*) AS total FROM eventos_reproductivos '
          'WHERE fecha_evento >= ? AND fecha_evento <= ? '
          "AND tipo_evento = 'palpacion' "
          "AND resultado = 'preñada'",
          variables: [
            Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
            Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
          ],
        )
        .getSingle();
    final diagnPrennez = diagnPrennezRow.read<int>('total');

    // Produccion
    final litros = await db.produccionDao.totalLitrosInRange(desde, hasta);
    final vacasOrdena = await db.produccionDao.countVacasEnOrdena(desde, hasta);

    // Pesajes — use SQL aggregates instead of loading all rows
    final pesajeRow = await db.customSelect(
      'SELECT COUNT(*) AS total, CAST(COALESCE(AVG(peso), 0) AS REAL) AS promedio '
      'FROM pesajes WHERE fecha >= ? AND fecha <= ?',
      variables: [
        Variable.withInt(desde.millisecondsSinceEpoch ~/ 1000),
        Variable.withInt(hasta.millisecondsSinceEpoch ~/ 1000),
      ],
    ).getSingle();
    final pesajesEnRangoCount = pesajeRow.read<int>('total');
    final pesoPromedio = pesajeRow.read<double>('promedio');

    // Finanzas
    final ingresosMovimientos =
        await db.finanzasDao.sumMovimientosPorTipoYRango('ingreso', desde, hasta);
    final gastosMovimientos =
        await db.finanzasDao.sumMovimientosPorTipoYRango('gasto', desde, hasta);
    final ventasGanado = await db.finanzasDao.sumVentasPorRango(desde, hasta);

    return ResumenData(
      desde: desde,
      hasta: hasta,
      totalCabezas: totalCabezas,
      activos: activos,
      altasPeriodo: altasPeriodo,
      ventasPeriodo: ventasPeriodo,
      muertesPeriodo: muertesPeriodo,
      vacunacionesRealizadas: vacunaciones,
      tratamientosRealizados: tratamientos,
      serviciosRealizados: servicios,
      partosRegistrados: partos,
      diagnosticosPrennez: diagnPrennez,
      litrosTotales: litros,
      vacasEnOrdena: vacasOrdena,
      pesajesRealizados: pesajesEnRangoCount,
      pesoPromedio: pesoPromedio,
      ingresos: ingresosMovimientos,
      gastos: gastosMovimientos,
      ventasGanado: ventasGanado,
      alertasUrgentes: 0, // Filled by caller if needed
    );
  }

  // ── Text summary (WhatsApp-friendly) ─────────────────────────────────────

  String generateText(ResumenData data) {
    final df = DateFormat('dd/MM/yyyy', 'es_MX');
    final nf = NumberFormat('#,##0.0', 'es_MX');
    final moneyFmt = NumberFormat('\$#,##0.00', 'es_MX');

    final buf = StringBuffer();
    buf.writeln('*BOVARA - Resumen del Rancho*');
    buf.writeln('${df.format(data.desde)} al ${df.format(data.hasta)}');
    buf.writeln('━━━━━━━━━━━━━━━━━━━━');
    buf.writeln();

    buf.writeln('*Hato*');
    buf.writeln('Total: ${data.totalCabezas} cabezas (${data.activos} activos)');
    if (data.altasPeriodo > 0) buf.writeln('Altas: +${data.altasPeriodo}');
    if (data.ventasPeriodo > 0) buf.writeln('Ventas: ${data.ventasPeriodo}');
    if (data.muertesPeriodo > 0) buf.writeln('Muertes: ${data.muertesPeriodo}');
    buf.writeln();

    if (data.vacunacionesRealizadas > 0 || data.tratamientosRealizados > 0) {
      buf.writeln('*Salud*');
      if (data.vacunacionesRealizadas > 0) {
        buf.writeln('Vacunaciones: ${data.vacunacionesRealizadas}');
      }
      if (data.tratamientosRealizados > 0) {
        buf.writeln('Tratamientos: ${data.tratamientosRealizados}');
      }
      buf.writeln();
    }

    if (data.serviciosRealizados > 0 ||
        data.partosRegistrados > 0 ||
        data.diagnosticosPrennez > 0) {
      buf.writeln('*Reproduccion*');
      if (data.serviciosRealizados > 0) {
        buf.writeln('Servicios: ${data.serviciosRealizados}');
      }
      if (data.partosRegistrados > 0) {
        buf.writeln('Partos: ${data.partosRegistrados}');
      }
      if (data.diagnosticosPrennez > 0) {
        buf.writeln('Diagnosticos prenez: ${data.diagnosticosPrennez}');
      }
      buf.writeln();
    }

    if (data.litrosTotales > 0) {
      buf.writeln('*Produccion Lechera*');
      buf.writeln('Total: ${nf.format(data.litrosTotales)} litros');
      buf.writeln('Vacas en ordena: ${data.vacasEnOrdena}');
      if (data.vacasEnOrdena > 0) {
        buf.writeln(
            'Promedio/vaca: ${nf.format(data.litrosTotales / data.vacasEnOrdena)} L');
      }
      buf.writeln();
    }

    if (data.pesajesRealizados > 0) {
      buf.writeln('*Pesajes*');
      buf.writeln('Realizados: ${data.pesajesRealizados}');
      buf.writeln('Peso promedio: ${nf.format(data.pesoPromedio)} kg');
      buf.writeln();
    }

    if (data.ingresos > 0 || data.gastos > 0 || data.ventasGanado > 0) {
      buf.writeln('*Finanzas*');
      if (data.ingresos > 0) {
        buf.writeln('Ingresos: ${moneyFmt.format(data.ingresos)}');
      }
      if (data.ventasGanado > 0) {
        buf.writeln('Ventas ganado: ${moneyFmt.format(data.ventasGanado)}');
      }
      if (data.gastos > 0) {
        buf.writeln('Gastos: ${moneyFmt.format(data.gastos)}');
      }
      buf.writeln('Balance: ${moneyFmt.format(data.balance)}');
      buf.writeln();
    }

    buf.writeln('━━━━━━━━━━━━━━━━━━━━');
    buf.writeln('_Generado por Bovara_');

    return buf.toString();
  }

  // ── PDF summary ──────────────────────────────────────────────────────────

  Future<String> generatePdf(ResumenData data) async {
    final df = DateFormat('dd/MM/yyyy', 'es_MX');
    final nf = NumberFormat('#,##0.0', 'es_MX');
    final moneyFmt = NumberFormat('\$#,##0.00', 'es_MX');
    final dateStr = DateFormat('dd/MM/yyyy HH:mm', 'es_MX').format(DateTime.now());

    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(40),
        build: (ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  color: kPrimary,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'BOVARA',
                          style: pw.TextStyle(
                            fontSize: 22,
                            fontWeight: pw.FontWeight.bold,
                            color: kWhite,
                          ),
                        ),
                        pw.Text(
                          'Resumen del Rancho',
                          style: const pw.TextStyle(
                            fontSize: 12,
                            color: kWhite,
                          ),
                        ),
                      ],
                    ),
                    pw.Text(
                      '${df.format(data.desde)} — ${df.format(data.hasta)}',
                      style: const pw.TextStyle(fontSize: 11, color: kWhite),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // KPIs row
              pw.Row(children: [
                buildKpiBox('Total Cabezas', '${data.totalCabezas}', kPrimary),
                buildKpiBox('Activos', '${data.activos}', kKpiTeal),
                buildKpiBox('Ventas', '${data.ventasPeriodo}', kKpiOrange),
                buildKpiBox('Altas', '+${data.altasPeriodo}', kKpiBlue),
              ]),
              pw.SizedBox(height: 20),

              // Two columns layout
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Left column
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        if (data.vacunacionesRealizadas > 0 ||
                            data.tratamientosRealizados > 0) ...[
                          buildSectionTitle('Salud'),
                          _pdfInfoRow(
                              'Vacunaciones', '${data.vacunacionesRealizadas}'),
                          _pdfInfoRow(
                              'Tratamientos', '${data.tratamientosRealizados}'),
                          pw.SizedBox(height: 14),
                        ],
                        if (data.serviciosRealizados > 0 ||
                            data.partosRegistrados > 0) ...[
                          buildSectionTitle('Reproduccion'),
                          _pdfInfoRow(
                              'Servicios', '${data.serviciosRealizados}'),
                          _pdfInfoRow('Partos', '${data.partosRegistrados}'),
                          if (data.diagnosticosPrennez > 0)
                            _pdfInfoRow(
                                'Diag. prenez', '${data.diagnosticosPrennez}'),
                          pw.SizedBox(height: 14),
                        ],
                        if (data.pesajesRealizados > 0) ...[
                          buildSectionTitle('Pesajes'),
                          _pdfInfoRow(
                              'Realizados', '${data.pesajesRealizados}'),
                          _pdfInfoRow('Peso prom.',
                              '${nf.format(data.pesoPromedio)} kg'),
                          pw.SizedBox(height: 14),
                        ],
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 20),
                  // Right column
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        if (data.litrosTotales > 0) ...[
                          buildSectionTitle('Produccion Lechera'),
                          _pdfInfoRow(
                              'Total litros', nf.format(data.litrosTotales)),
                          _pdfInfoRow('Vacas ordena', '${data.vacasEnOrdena}'),
                          if (data.vacasEnOrdena > 0)
                            _pdfInfoRow(
                              'Prom/vaca',
                              '${nf.format(data.litrosTotales / data.vacasEnOrdena)} L',
                            ),
                          pw.SizedBox(height: 14),
                        ],
                        if (data.ingresos > 0 ||
                            data.gastos > 0 ||
                            data.ventasGanado > 0) ...[
                          buildSectionTitle('Finanzas'),
                          if (data.ingresos > 0)
                            _pdfInfoRow(
                                'Ingresos', moneyFmt.format(data.ingresos)),
                          if (data.ventasGanado > 0)
                            _pdfInfoRow('Ventas ganado',
                                moneyFmt.format(data.ventasGanado)),
                          if (data.gastos > 0)
                            _pdfInfoRow(
                                'Gastos', moneyFmt.format(data.gastos)),
                          _pdfInfoRow(
                              'Balance', moneyFmt.format(data.balance)),
                          pw.SizedBox(height: 14),
                        ],
                      ],
                    ),
                  ),
                ],
              ),

              pw.Spacer(),
              buildFooter(ctx, dateStr),
            ],
          );
        },
      ),
    );

    final fileName =
        'Bovara_Resumen_${DateFormat('yyyyMMdd', 'es_MX').format(data.desde)}_${DateFormat('yyyyMMdd', 'es_MX').format(data.hasta)}.pdf';
    return savePdf(doc, fileName);
  }

  pw.Widget _pdfInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            '$label:',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey800,
            ),
          ),
          pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 10, color: kBlack),
          ),
        ],
      ),
    );
  }

  // ── Share text + PDF via share_plus ───────────────────────────────────────

  Future<void> shareResumen(ResumenData data) async {
    final text = generateText(data);
    final pdfPath = await generatePdf(data);

    await Share.shareXFiles(
      [XFile(pdfPath)],
      text: text,
      subject: 'Bovara - Resumen del Rancho',
    );
  }
}
