import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/salud_provider.dart';
import 'vaccine_report_constants.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// VaccineAnimalsScreen — Animales de una aplicación específica
// ═══════════════════════════════════════════════════════════════════════════════

class VaccineAnimalsScreen extends ConsumerStatefulWidget {
  final String producto;
  final int? medicamentoId;
  final DateTime fecha;
  const VaccineAnimalsScreen({
    super.key,
    required this.producto,
    this.medicamentoId,
    required this.fecha,
  });

  @override
  ConsumerState<VaccineAnimalsScreen> createState() =>
      _VaccineAnimalsScreenState();
}

class _VaccineAnimalsScreenState extends ConsumerState<VaccineAnimalsScreen> {
  static const int _pageSize = 60;
  int _visibleCount = _pageSize;

  @override
  Widget build(BuildContext context) {
    final animalsAsync = ref.watch(
      reporteAnimalesProvider((
        producto: widget.producto,
        medicamentoId: widget.medicamentoId,
        fecha: widget.fecha,
      )),
    );

    return Scaffold(
      backgroundColor: kVrBg,
      appBar: AppBar(
        backgroundColor: kVrBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aplicación de ${widget.producto}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: kVrPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              DateFormat('dd/MM/yyyy', 'es_MX').format(widget.fecha),
              style: const TextStyle(
                fontSize: 12,
                color: kVrSec,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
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
      body: animalsAsync.when(
        loading: () => Center(
          child: Semantics(label: 'Cargando', child: CircularProgressIndicator(color: kVrAccent, strokeWidth: 2)),
        ),
        error: (_, __) =>
            const Center(child: Text('Ocurrió un error. Intenta de nuevo.')),
        data: (animales) {
          if (animales.isEmpty) {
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
                      Icons.pets_rounded,
                      color: kVrAccent,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Sin animales para esta aplicación',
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

          final total = animales.length;
          final visibleCount = total < _visibleCount ? total : _visibleCount;
          final visibles = animales.take(visibleCount).toList(growable: false);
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
                    final animal = visibles[index];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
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
                          // Tipo badge circular
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: kVrAccent.withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                animal.tipo[0].toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: kVrAccent,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  animal.numeroArete ?? 'Sin Arete',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: kVrPrimary,
                                  ),
                                ),
                                Text(
                                  animal.nombre ?? animal.tipo,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: kVrSec,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: kVrAccent.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_rounded,
                                  color: kVrAccent,
                                  size: 13,
                                ),
                                SizedBox(width: 3),
                                Text(
                                  'Aplicado',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: kVrAccent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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
