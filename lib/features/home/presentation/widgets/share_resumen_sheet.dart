import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/resumen_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';

// ---------------------------------------------------------------------------
// Show share-resumen bottom sheet (entry point)
// ---------------------------------------------------------------------------

void showShareResumenSheet(BuildContext context, WidgetRef ref) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ShareResumenContent(parentRef: ref),
  );
}

// ---------------------------------------------------------------------------
// Period option data
// ---------------------------------------------------------------------------

enum _PeriodType { week, month, custom }

// ---------------------------------------------------------------------------
// Content widget
// ---------------------------------------------------------------------------

class _ShareResumenContent extends StatefulWidget {
  final WidgetRef parentRef;
  const _ShareResumenContent({required this.parentRef});

  @override
  State<_ShareResumenContent> createState() => _ShareResumenContentState();
}

class _ShareResumenContentState extends State<_ShareResumenContent> {
  _PeriodType? _loadingPeriod;

  String _formatRange(DateTime desde, DateTime hasta) {
    final fmt = DateFormat('d MMM yyyy', 'es_MX');
    return '${fmt.format(desde)} - ${fmt.format(hasta)}';
  }

  Future<void> _handleTap(_PeriodType period) async {
    if (_loadingPeriod != null) return;
    HapticFeedback.lightImpact();

    DateTime desde;
    DateTime hasta;

    if (period == _PeriodType.custom) {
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
            colorScheme: ColorScheme.light(
              primary: AppColors.accent,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        ),
      );
      if (picked == null) return;
      desde = picked.start;
      hasta = picked.end;
    } else if (period == _PeriodType.week) {
      hasta = DateTime.now();
      desde = hasta.subtract(const Duration(days: 7));
    } else {
      hasta = DateTime.now();
      desde = DateTime(hasta.year, hasta.month - 1, hasta.day);
    }

    setState(() => _loadingPeriod = period);

    try {
      final db = widget.parentRef.read(appDatabaseProvider);
      final service = ResumenService(db);
      final data = await service.buildResumen(desde, hasta);
      await service.shareResumen(data);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        SnackbarUtils.showError(context, 'Error al generar resumen');
      }
    } finally {
      if (mounted) setState(() => _loadingPeriod = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final weekStart = now.subtract(const Duration(days: 7));
    final monthStart = DateTime(now.year, now.month - 1, now.day);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                height: 4,
                width: 36,
                decoration: BoxDecoration(
                  color: AppColors.textDisabled,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Title row
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.share_rounded,
                      size: 20,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    const Text(
                      'Compartir Resumen',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              // Period options
              _PeriodCard(
                icon: Icons.date_range_rounded,
                iconColor: AppColors.info,
                title: 'Ultima semana',
                subtitle: _formatRange(weekStart, now),
                isLoading: _loadingPeriod == _PeriodType.week,
                onTap: () => _handleTap(_PeriodType.week),
              ),
              const SizedBox(height: 10),
              _PeriodCard(
                icon: Icons.calendar_month_rounded,
                iconColor: AppColors.tipoVaca,
                title: 'Ultimo mes',
                subtitle: _formatRange(monthStart, now),
                isLoading: _loadingPeriod == _PeriodType.month,
                onTap: () => _handleTap(_PeriodType.month),
              ),
              const SizedBox(height: 10),
              _PeriodCard(
                icon: Icons.edit_calendar_rounded,
                iconColor: AppColors.saludVitamina,
                title: 'Personalizado',
                subtitle: 'Seleccionar fechas',
                isLoading: _loadingPeriod == _PeriodType.custom,
                onTap: () => _handleTap(_PeriodType.custom),
              ),

              const SizedBox(height: AppSpacing.s8),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Period option card
// ---------------------------------------------------------------------------

class _PeriodCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool isLoading;
  final VoidCallback onTap;

  const _PeriodCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 22, color: iconColor),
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
            if (isLoading)
              SizedBox(
                width: 20,
                height: 20,
                child: Semantics(
                  label: 'Cargando',
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.accent,
                  ),
                ),
              )
            else
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textDisabled,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
