import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../providers/indicadores_repro_provider.dart';

class IndicadoresReproScreen extends ConsumerWidget {
  const IndicadoresReproScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final indicadoresAsync = ref.watch(indicadoresReproProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text(
          'Indicadores Reproductivos',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: AppColors.bg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Regresar',
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => context.pop(),
        ),
      ),
      body: indicadoresAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.only(top: 16),
          child: Column(
            children: [
              SkeletonCard(),
              SkeletonCard(),
              SkeletonCard(),
            ],
          ),
        ),
        error: (_, __) => ErrorRetryWidget(
          message: 'No se pudieron cargar los indicadores reproductivos.',
          onRetry: () => ref.invalidate(indicadoresReproProvider),
        ),
        data: (data) {
          if (data.totalCiclos == 0 && data.totalServicios == 0) {
            return _EmptyState();
          }
          return _IndicadoresBody(data: data);
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Empty state
// ---------------------------------------------------------------------------

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.reproCelo.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.xxl),
              ),
              child: const Icon(
                Icons.analytics_outlined,
                color: AppColors.reproCelo,
                size: 32,
              ),
            ),
            const SizedBox(height: AppSpacing.s20),
            const Text(
              'Sin datos reproductivos',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            const Text(
              'Registra eventos de reproduccion desde el detalle de cada animal.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textTertiary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Body with all indicators
// ---------------------------------------------------------------------------

class _IndicadoresBody extends StatelessWidget {
  final IndicadoresRepro data;
  const _IndicadoresBody({required this.data});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KPI grid 2x2
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  label: 'Tasa de concepcion',
                  value: NumberFormat('#,##0.0', 'es_MX').format(data.tasaConcepcion),
                  suffix: '%',
                  valueColor: _colorForConcepcion(data.tasaConcepcion),
                  badgeText: _badgeTextConcepcion(data.tasaConcepcion),
                  badgeColor: _colorForConcepcion(data.tasaConcepcion),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiCard(
                  label: 'Dias abiertos prom.',
                  value: data.diasAbiertosPromedio > 0
                      ? NumberFormat('#,##0', 'es_MX').format(data.diasAbiertosPromedio)
                      : '--',
                  suffix: data.diasAbiertosPromedio > 0 ? ' d' : null,
                  valueColor:
                      _colorForDiasAbiertos(data.diasAbiertosPromedio),
                  badgeText:
                      _badgeTextDiasAbiertos(data.diasAbiertosPromedio),
                  badgeColor:
                      _colorForDiasAbiertos(data.diasAbiertosPromedio),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  label: 'Intervalo entre partos',
                  value: data.intervaloEntrePartos > 0
                      ? NumberFormat('#,##0', 'es_MX').format(data.intervaloEntrePartos)
                      : '--',
                  suffix: data.intervaloEntrePartos > 0 ? ' d' : null,
                  valueColor: _colorForIEP(data.intervaloEntrePartos),
                  badgeText: _badgeTextIEP(data.intervaloEntrePartos),
                  badgeColor: _colorForIEP(data.intervaloEntrePartos),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiCard(
                  label: 'Tasa de abortos',
                  value: NumberFormat('#,##0.0', 'es_MX').format(data.tasaAbortos),
                  suffix: '%',
                  valueColor: _colorForAbortos(data.tasaAbortos),
                  badgeText: _badgeTextAbortos(data.tasaAbortos),
                  badgeColor: _colorForAbortos(data.tasaAbortos),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.s20),

          // Estado actual section
          const _SectionTitle(title: 'Estado actual', icon: Icons.info_outline_rounded),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MiniStatCard(
                  label: 'En seguimiento',
                  value: data.vacasEnSeguimiento.toString(),
                  color: AppColors.reproServicio,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: _MiniStatCard(
                  label: 'Prenadas',
                  value: data.vacasPrenadasConfirmadas.toString(),
                  color: AppColors.reproPrenez,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: _MiniStatCard(
                  label: 'Serv/concep.',
                  value: data.serviciosPorConcepcion > 0
                      ? NumberFormat('#,##0.0', 'es_MX').format(data.serviciosPorConcepcion)
                      : '--',
                  color: AppColors.info,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.s20),

          // Proximos partos section
          const _SectionTitle(
            title: 'Proximos partos',
            icon: Icons.calendar_today_rounded,
          ),
          const SizedBox(height: 10),
          if (data.proximosPartos.isEmpty)
            const _EmptyListMessage(
              message:
                  'No hay partos estimados en los proximos 30 dias.',
            )
          else
            ...data.proximosPartos.map((p) => _ProximoPartoCard(parto: p)),

          const SizedBox(height: AppSpacing.s20),

          // Fertilidad por semental section
          const _SectionTitle(
            title: 'Fertilidad por semental',
            icon: Icons.leaderboard_rounded,
          ),
          const SizedBox(height: 10),
          if (data.fertilidadSementales.isEmpty)
            const _EmptyListMessage(message: 'No hay datos de sementales.')
          else
            ...data.fertilidadSementales.asMap().entries.map(
                  (entry) => _SementalCard(
                    rank: entry.key + 1,
                    semental: entry.value,
                  ),
                ),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  // ── Color helpers ─────────────────────────────────────────────────────────

  Color _colorForConcepcion(double v) {
    if (v >= 60) return AppColors.reproPrenez;
    if (v >= 40) return AppColors.warning;
    return AppColors.danger;
  }

  String _badgeTextConcepcion(double v) {
    if (v >= 60) return 'Buena';
    if (v >= 40) return 'Regular';
    return 'Baja';
  }

  Color _colorForDiasAbiertos(double v) {
    if (v <= 0) return AppColors.textMuted;
    if (v < 120) return AppColors.reproPrenez;
    if (v <= 150) return AppColors.warning;
    return AppColors.danger;
  }

  String _badgeTextDiasAbiertos(double v) {
    if (v <= 0) return 'Sin datos';
    if (v < 120) return 'Optimo';
    if (v <= 150) return 'Aceptable';
    return 'Elevado';
  }

  Color _colorForIEP(double v) {
    if (v <= 0) return AppColors.textMuted;
    if (v < 400) return AppColors.reproPrenez;
    if (v <= 450) return AppColors.warning;
    return AppColors.danger;
  }

  String _badgeTextIEP(double v) {
    if (v <= 0) return 'Sin datos';
    if (v < 400) return 'Optimo';
    if (v <= 450) return 'Aceptable';
    return 'Largo';
  }

  Color _colorForAbortos(double v) {
    if (v <= 5) return AppColors.reproPrenez;
    if (v <= 10) return AppColors.warning;
    return AppColors.danger;
  }

  String _badgeTextAbortos(double v) {
    if (v <= 5) return 'Normal';
    if (v <= 10) return 'Vigilar';
    return 'Alto';
  }
}

// ---------------------------------------------------------------------------
// KPI Card
// ---------------------------------------------------------------------------

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String? suffix;
  final Color valueColor;
  final String badgeText;
  final Color badgeColor;

  const _KpiCard({
    required this.label,
    required this.value,
    this.suffix,
    required this.valueColor,
    required this.badgeText,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: valueColor,
                ),
              ),
              if (suffix != null)
                Text(
                  suffix!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              badgeText,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: badgeColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mini stat card (for "Estado actual" row)
// ---------------------------------------------------------------------------

class _MiniStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniStatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section title
// ---------------------------------------------------------------------------

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Empty list message
// ---------------------------------------------------------------------------

class _EmptyListMessage extends StatelessWidget {
  final String message;
  const _EmptyListMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Proximo parto card
// ---------------------------------------------------------------------------

class _ProximoPartoCard extends StatelessWidget {
  final ProximoParto parto;
  const _ProximoPartoCard({required this.parto});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy', 'es_MX');

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () => context.push(Routes.buildGanadoDetail(parto.ganadoId)),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.reproParto.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(
                    Icons.child_friendly_rounded,
                    size: 18,
                    color: AppColors.reproParto,
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        parto.nombre,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Parto estimado: ${fmt.format(parto.fechaEstimada)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.reproParto.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    parto.diasRestantes <= 0
                        ? 'Hoy'
                        : 'en ${parto.diasRestantes} d',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.reproParto,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Semental card
// ---------------------------------------------------------------------------

class _SementalCard extends StatelessWidget {
  final int rank;
  final FertilidadSemental semental;

  const _SementalCard({required this.rank, required this.semental});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () =>
              context.push(Routes.buildGanadoDetail(semental.sementalId)),
          child: Container(
            padding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: rank == 1
                        ? AppColors.warningAmber.withValues(alpha: 0.15)
                        : AppColors.surfaceSub,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '#$rank',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: rank == 1
                            ? AppColors.warning
                            : AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Text(
                    semental.nombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  '${semental.totalCrias} cria${semental.totalCrias == 1 ? '' : 's'}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
