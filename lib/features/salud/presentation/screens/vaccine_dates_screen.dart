import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/salud_provider.dart';
import 'vaccine_report_constants.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// VaccineDatesScreen — Fechas de aplicación de un producto
// ═══════════════════════════════════════════════════════════════════════════════

class VaccineDatesScreen extends ConsumerStatefulWidget {
  final String producto;
  final int? medicamentoId;
  const VaccineDatesScreen({
    super.key,
    required this.producto,
    this.medicamentoId,
  });

  @override
  ConsumerState<VaccineDatesScreen> createState() => _VaccineDatesScreenState();
}

class _VaccineDatesScreenState extends ConsumerState<VaccineDatesScreen> {
  static const int _pageSize = 50;
  int _visibleCount = _pageSize;

  @override
  Widget build(BuildContext context) {
    final datesAsync = ref.watch(
      reporteFechasLoteProvider((
        producto: widget.producto,
        medicamentoId: widget.medicamentoId,
      )),
    );

    return Scaffold(
      backgroundColor: kVrBg,
      appBar: AppBar(
        backgroundColor: kVrBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          widget.producto,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: kVrPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        leading: IconButton(
          tooltip: 'Regresar',
          icon: const Icon(Icons.arrow_back_rounded, color: kVrPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: kVrBorder),
        ),
      ),
      body: datesAsync.when(
        loading: () => Center(
          child: Semantics(label: 'Cargando', child: CircularProgressIndicator(color: kVrAccent, strokeWidth: 2)),
        ),
        error: (_, __) =>
            const Center(child: Text('Ocurrió un error. Intenta de nuevo.')),
        data: (dates) {
          if (dates.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: kVrAccent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppRadius.xxl),
                    ),
                    child: const Icon(
                      Icons.event_busy_rounded,
                      color: kVrAccent,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Sin fechas de aplicación registradas',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: kVrPrimary,
                    ),
                  ),
                ],
              ),
            );
          }

          final total = dates.length;
          final visibleCount = total < _visibleCount ? total : _visibleCount;
          final visibles = dates.take(visibleCount).toList(growable: false);
          final hasMore = total > visibleCount;
          final canCollapse = visibleCount > _pageSize && total > _pageSize;
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  itemCount: visibles.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final date = visibles[index];
                    return InkWell(
                      onTap: () => context.push(
                        Routes.buildVaccineAnimals(
                          widget.producto,
                          date.toIso8601String(),
                          medicamentoId: widget.medicamentoId,
                        ),
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: kVrSurface,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: kVrBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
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
                                color: kVrAccent.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(AppRadius.md),
                              ),
                              child: const Icon(
                                Icons.calendar_today_rounded,
                                color: kVrAccent,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                DateFormat(
                                  'EEEE d \'de\' MMMM yyyy',
                                  'es_MX',
                                ).format(date),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: kVrPrimary,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: kVrMuted,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (hasMore || canCollapse)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    children: [
                      if (hasMore)
                        TextButton(
                          onPressed: () =>
                              setState(() => _visibleCount += _pageSize),
                          child: Text(
                            'Mostrar ${_pageSize.clamp(1, total - visibleCount)} más',
                          ),
                        ),
                      if (canCollapse)
                        TextButton(
                          onPressed: () =>
                              setState(() => _visibleCount = _pageSize),
                          child: const Text('Ver menos'),
                        ),
                      const Spacer(),
                      Text(
                        'Mostrando $visibleCount de $total',
                        style: const TextStyle(
                          fontSize: 11,
                          color: kVrSec,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
