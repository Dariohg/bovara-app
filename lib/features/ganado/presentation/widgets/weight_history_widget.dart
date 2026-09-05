import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/database/app_database.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../../core/services/app_logger.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';

class WeightHistoryWidget extends ConsumerStatefulWidget {
  final int ganadoId;
  final List<Pesaje> pesajes;
  final bool isEditable;

  const WeightHistoryWidget({
    super.key,
    required this.ganadoId,
    required this.pesajes,
    this.isEditable = true,
  });

  @override
  ConsumerState<WeightHistoryWidget> createState() =>
      _WeightHistoryWidgetState();
}

class _WeightHistoryWidgetState extends ConsumerState<WeightHistoryWidget> {
  static const int _pageSize = 24;
  int _visibleCount = _pageSize;

  @override
  Widget build(BuildContext context) {
    final total = widget.pesajes.length;
    final visibleCount = total < _visibleCount ? total : _visibleCount;
    final visiblePesajes = widget.pesajes
        .take(visibleCount)
        .toList(growable: false);
    final hasMore = total > visibleCount;
    final canCollapse = visibleCount > _pageSize && total > _pageSize;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Control de Peso',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            Row(
              children: [
                if (widget.pesajes.length >= 2)
                  TextButton.icon(
                    onPressed: () =>
                        context.push(Routes.buildWeightChart(widget.ganadoId)),
                    icon: const Icon(Icons.show_chart_rounded, size: 16),
                    label: const Text('Gráfica'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.accent,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                if (widget.isEditable)
                  TextButton.icon(
                    onPressed: () => _showAddWeightDialog(context, ref),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Nuevo'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.accent,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (widget.pesajes.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text(
              'No hay registros de peso.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          )
        else
          SizedBox(
            height: 130,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: visiblePesajes.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemBuilder: (context, index) {
                final current = visiblePesajes[index];
                double? diff;
                if (index < widget.pesajes.length - 1) {
                  diff = current.peso - widget.pesajes[index + 1].peso;
                }

                return Stack(
                  children: [
                    Container(
                      width: 108,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat('dd MMM yy', 'es_MX').format(current.fecha),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${current.peso} kg',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (diff != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: diff > 0
                                    ? const Color(
                                        0xFF2E7D32,
                                      ).withValues(alpha: 0.08)
                                    : diff < 0
                                    ? Colors.red.withValues(alpha: 0.08)
                                    : Colors.grey.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    diff > 0
                                        ? Icons.arrow_upward_rounded
                                        : diff < 0
                                        ? Icons.arrow_downward_rounded
                                        : Icons.remove_rounded,
                                    size: 10,
                                    color: diff > 0
                                        ? AppColors.accent
                                        : diff < 0
                                        ? AppColors.danger
                                        : Colors.grey,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    NumberFormat('#,##0.0', 'es_MX').format(diff.abs()),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: diff > 0
                                          ? AppColors.accent
                                          : diff < 0
                                          ? AppColors.danger
                                          : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            const Text(
                              '--',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (widget.isEditable)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: InkWell(
                          onTap: () => _confirmDelete(context, ref, current.id),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.close_rounded,
                              size: 14,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        if (widget.pesajes.isNotEmpty && (hasMore || canCollapse))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                if (hasMore)
                  TextButton(
                    onPressed: () => setState(() => _visibleCount += _pageSize),
                    child: Text(
                      'Mostrar ${_pageSize.clamp(1, total - visibleCount)} más',
                    ),
                  ),
                if (canCollapse)
                  TextButton(
                    onPressed: () => setState(() => _visibleCount = _pageSize),
                    child: const Text('Ver menos'),
                  ),
                const Spacer(),
                Text(
                  'Mostrando $visibleCount de $total',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _showAddWeightDialog(BuildContext context, WidgetRef ref) {
    final pesoCtrl = TextEditingController();
    final notaCtrl = TextEditingController();
    DateTime selectedDate = DateTime.now();
    String? pesoError;
    var saving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Registrar Peso'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: pesoCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Peso (Kg)',
                    suffixText: 'Kg',
                    border: const OutlineInputBorder(),
                    errorText: pesoError,
                  ),
                  autofocus: true,
                  onChanged: (v) {
                    final n = double.tryParse(v);
                    setState(
                      () => pesoError = (n == null || n <= 0 || n > 2000)
                          ? 'Peso inválido (1-2000 kg)'
                          : null,
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.s16),
                InkWell(
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (d != null) setState(() => selectedDate = d);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Fecha',
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(DateFormat('dd/MM/yyyy', 'es_MX').format(selectedDate)),
                        const Icon(Icons.calendar_today_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                TextField(
                  controller: notaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Notas (Opcional)',
                    hintText: 'Ej. Cambio de dieta',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: saving ? null : () async {
                  final peso = double.tryParse(pesoCtrl.text);
                  if (peso == null || peso <= 0 || peso > 2000) {
                    setState(() => pesoError = 'Peso inválido (1-2000 kg)');
                    return;
                  }

                  setState(() => saving = true);
                  try {
                    await ref
                        .read(ganadoRepositoryProvider)
                        .agregarPesaje(
                          ganadoId: widget.ganadoId,
                          peso: peso,
                          fecha: selectedDate,
                          notas: notaCtrl.text.isEmpty ? null : notaCtrl.text,
                        );

                    if (context.mounted) {
                      Navigator.pop(ctx);
                      SnackbarUtils.showSuccess(context, 'Pesaje registrado');
                    }
                  } catch (_) {
                    setState(() => saving = false);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar registro'),
        content: const Text('¿Eliminar este pesaje?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(ganadoRepositoryProvider).eliminarPesaje(id);
              } catch (e, st) {
                AppLogger.error(e, st, 'Pesaje.eliminar');
                if (context.mounted) {
                  SnackbarUtils.showError(context, 'Error al eliminar');
                }
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
