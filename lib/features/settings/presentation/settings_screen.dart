import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

import '../../../core/services/app_logger.dart';
import '../../../core/theme/app_theme.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/services/backup_service.dart';
import '../../../../core/services/legacy_migration_service.dart';
import '../../../../core/services/pdf_service.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../home/presentation/providers/home_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backupService = BackupService();
    final ganadoListAsync = ref.watch(allGanadoProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text(
          'Ajustes',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        elevation: 0,
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [

          // ── Reportes ────────────────────────────────────────────────────────
          const _SectionHeader(title: 'Reportes'),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.picture_as_pdf_rounded,
                iconColor: AppColors.warning,
                title: 'Reporte de Inventario y Aretes',
                subtitle: 'PDF con el estado de identificación',
                onTap: () {
                  ganadoListAsync.when(
                    data: (list) async {
                      if (list.isEmpty) {
                        SnackbarUtils.showError(context,
                            'No hay animales para generar el reporte.');
                        return;
                      }
                      try {
                        await PdfService().generarReporteEstadoAretes(list);
                      } catch (e, st) {
                        AppLogger.error(e, st, 'Settings.reporteAretes');
                        if (context.mounted) {
                          SnackbarUtils.showError(
                              context, 'Error al generar reporte');
                        }
                      }
                    },
                    loading: () => SnackbarUtils.showSuccess(
                        context, 'Cargando datos, intenta en un momento...'),
                    error: (e, _) =>
                        SnackbarUtils.showError(context, 'Error cargando datos: $e'),
                  );
                },
              ),
              const _TileDivider(),
              _SettingsTile(
                icon: Icons.summarize_rounded,
                iconColor: AppColors.accent,
                title: 'Reporte general del hato',
                subtitle: 'PDF con inventario completo por tipo de animal',
                onTap: () {
                  ganadoListAsync.when(
                    data: (list) => _generarReporteHato(context, ref, list),
                    loading: () => SnackbarUtils.showSuccess(
                        context, 'Cargando datos, intenta en un momento...'),
                    error: (e, _) =>
                        SnackbarUtils.showError(context, 'Error cargando datos: $e'),
                  );
                },
              ),
              const _TileDivider(),
              _SettingsTile(
                icon: Icons.assignment_rounded,
                iconColor: AppColors.info,
                title: 'Reporte de Trazabilidad (SINIIGA)',
                subtitle: 'PDF con inventario, vacunaciones y movimientos',
                onTap: () => _generarReporteTrazabilidad(context, ref),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.s24),

          // ── Transferir datos ─────────────────────────────────────────────────
          const _SectionHeader(title: 'Transferir datos'),
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'Comparte tu hato por WhatsApp, guárdalo en Drive o impórtalo desde otro dispositivo.',
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.upload_rounded,
                iconColor: AppColors.accent,
                title: 'Exportar hato completo',
                subtitle: 'Archivo .bovara con todos los animales e imágenes',
                onTap: () => backupService.exportarBackup(context, ref),
              ),
              const _TileDivider(),
              _SettingsTile(
                icon: Icons.download_rounded,
                iconColor: AppColors.info,
                title: 'Importar datos',
                subtitle: 'Restaura un respaldo o agrega animales desde otro dispositivo',
                onTap: () => backupService.importarBackup(context, ref),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.s24),

          // ── Migración ────────────────────────────────────────────────────────
          const _SectionHeader(title: 'Migración'),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.system_update_alt_rounded,
                iconColor: AppColors.tipoVaca,
                title: 'Importar de App Antigua',
                subtitle: 'Traer datos de Bovara V1 (solo Android)',
                onTap: () => _importarLegacy(context, ref),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.s24),

          // ── Acerca de ──────────────────────────────────────────────────────
          const _SectionHeader(title: 'Acerca de'),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.privacy_tip_outlined,
                iconColor: AppColors.info,
                title: 'Política de Privacidad',
                subtitle: 'Cómo manejamos tus datos',
                onTap: () => _showPrivacyPolicy(context),
              ),
              const _TileDivider(),
              _SettingsTile(
                icon: Icons.info_outline_rounded,
                iconColor: AppColors.textTertiary,
                title: 'Acerca de Bovara',
                subtitle: 'Versión, licencias e información',
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'Bovara',
                  applicationVersion: 'v1.2.0',
                  applicationIcon: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Image.asset(
                      'assets/icon/icon.png',
                      width: 48,
                      height: 48,
                      semanticLabel: 'Ícono de Bovara',
                    ),
                  ),
                  children: [
                    const Text(
                      'App de gestión ganadera. Controla tu hato: registros, salud, reproducción, producción y más.',
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 40),

          // Versión
          const Center(
            child: Text(
              'Bovara · v1.2.0',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generarReporteHato(
      BuildContext context, WidgetRef ref, dynamic ganadoList) async {
    if (ganadoList.isEmpty) {
      SnackbarUtils.showError(context, 'No hay animales para generar el reporte.');
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(color: AppColors.accent),
            SizedBox(height: AppSpacing.s20),
            Text('Generando reporte del hato...', textAlign: TextAlign.center),
          ],
        ),
      ),
    );

    try {
      final pdfService = PdfService();
      final path = await pdfService.generarReporteHato(ganadoList, ref);

      if (!context.mounted) return;
      Navigator.of(context).pop();

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Reporte generado'),
          content: const Text('¿Qué deseas hacer con el reporte?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cerrar')),
            OutlinedButton.icon(
              icon: const Icon(Icons.save_alt),
              label: const Text('Guardar'),
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  final fileName = p.basename(path);
                  final publicPath = await pdfService.obtenerRutaPublica(fileName);
                  await File(path).copy(publicPath);
                  if (context.mounted) {
                    SnackbarUtils.showSuccess(
                      context,
                      Platform.isAndroid
                          ? 'Guardado en Descargas/Bovara/'
                          : 'Guardado en Documentos',
                    );
                  }
                } catch (e, st) {
                  AppLogger.error(e, st, 'Settings.exportBackup');
                  if (context.mounted) {
                    SnackbarUtils.showError(context, 'Error al guardar: $e');
                  }
                }
              },
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.share),
              label: const Text('Compartir'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(ctx);
                Share.shareXFiles([XFile(path)], text: 'Reporte del Hato — Bovara');
              },
            ),
          ],
        ),
      );
    } catch (e, st) {
      AppLogger.error(e, st, 'Settings.reporteHato');
      if (!context.mounted) return;
      Navigator.of(context).pop();
      SnackbarUtils.showError(context, 'Error al generar reporte: $e');
    }
  }

  Future<void> _generarReporteTrazabilidad(
      BuildContext context, WidgetRef ref) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: DateTimeRange(
        start: now.subtract(const Duration(days: 30)),
        end: now,
      ),
      locale: const Locale('es'),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.accent,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;

    if (!context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(color: AppColors.accent),
            SizedBox(height: AppSpacing.s20),
            Text('Generando reporte de trazabilidad...',
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );

    try {
      final pdfService = PdfService();
      final path = await pdfService.generarReporteTrazabilidad(
          picked.start, picked.end, ref);

      if (!context.mounted) return;
      Navigator.of(context).pop();

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Reporte generado'),
          content: const Text('¿Que deseas hacer con el reporte?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cerrar')),
            OutlinedButton.icon(
              icon: const Icon(Icons.save_alt),
              label: const Text('Guardar'),
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  final fileName = p.basename(path);
                  final publicPath =
                      await pdfService.obtenerRutaPublica(fileName);
                  await File(path).copy(publicPath);
                  if (context.mounted) {
                    SnackbarUtils.showSuccess(
                      context,
                      Platform.isAndroid
                          ? 'Guardado en Descargas/Bovara/'
                          : 'Guardado en Documentos',
                    );
                  }
                } catch (e, st) {
                  AppLogger.error(e, st, 'Settings.reporteTrazabilidad');
                  if (context.mounted) {
                    SnackbarUtils.showError(context, 'Error al guardar: $e');
                  }
                }
              },
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.share),
              label: const Text('Compartir'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(ctx);
                Share.shareXFiles([XFile(path)],
                    text: 'Reporte de Trazabilidad SINIIGA - Bovara');
              },
            ),
          ],
        ),
      );
    } catch (e, st) {
      AppLogger.error(e, st, 'Settings.reporteTrazabilidad');
      if (!context.mounted) return;
      Navigator.of(context).pop();
      SnackbarUtils.showError(context, 'Error al generar reporte: $e');
    }
  }

  void _showPrivacyPolicy(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (ctx, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  const Text(
                    'Política de Privacidad',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: FutureBuilder<String>(
                future: rootBundle.loadString('assets/privacy_policy.md'),
                builder: (_, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('No se pudo cargar la política de privacidad.'));
                  }
                  if (!snapshot.hasData) {
                    return Center(child: Semantics(label: 'Cargando', child: CircularProgressIndicator()));
                  }
                  return SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      snapshot.data!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _importarLegacy(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Importar datos antiguos'),
        content: const Text(
          'Selecciona el archivo de backup (.db) de la versión anterior.\n\n'
          'NOTA: Solo se importarán textos, fechas y pesos. Las FOTOS NO se pueden importar automáticamente.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Seleccionar Archivo'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles();

      if (result != null) {
        final path = result.files.single.path;
        if (path == null) return;
        final file = File(path);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Migrando datos... por favor espera.')),
          );
        }

        final migrationService = LegacyMigrationService(ref);
        final resultado = await migrationService.migrateFromLegacyBackup(file);

        if (context.mounted) {
          if (resultado.success) {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('¡Importación Exitosa!'),
                content: Text(resultado.message),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('OK'))
                ],
              ),
            );
            ref.invalidate(homeStatsProvider);
            ref.invalidate(allGanadoProvider);
          } else {
            SnackbarUtils.showError(context, resultado.message);
          }
        }
      }
    } catch (e, st) {
      AppLogger.error(e, st, 'Settings.importBackup');
      if (context.mounted) {
        SnackbarUtils.showError(context, 'Error al seleccionar archivo: $e');
      }
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Componentes internos
// ─────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: -0.3,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _TileDivider extends StatelessWidget {
  const _TileDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: 64),
      child: Divider(height: 1, color: AppColors.surfaceSub),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: title,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textDisabled, size: 20),
          ],
        ),
      ),
      ),
    );
  }
}
