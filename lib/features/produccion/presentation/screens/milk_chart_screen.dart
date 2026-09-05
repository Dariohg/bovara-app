import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../providers/produccion_provider.dart';
import '../../../ganado/presentation/providers/ganado_detail_provider.dart';
import '../../../ganado/presentation/widgets/charts/milk_chart_widget.dart';

class MilkChartScreen extends ConsumerWidget {
  final int ganadoId;
  final int? lactanciaId;
  const MilkChartScreen({super.key, required this.ganadoId, this.lactanciaId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lactanciaAsync = ref.watch(
      lactanciaDataProvider((ganadoId: ganadoId, lactanciaId: lactanciaId)),
    );
    final ganadoAsync = ref.watch(ganadoDetailProvider(ganadoId));

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Curva de Lactancia',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        leading: IconButton(
          tooltip: 'Regresar',
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOrde(context, ref),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
        elevation: 0,
        child: const Icon(Icons.add_rounded),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Animal header
            ganadoAsync.when(
              data: (ganado) {
                if (ganado == null) return const SizedBox.shrink();
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.tipoToro.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: const Icon(
                          Icons.water_drop_outlined,
                          color: AppColors.tipoToro,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ganado.nombre ?? 'Sin nombre',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '#${ganado.numeroArete}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: AppSpacing.s16),

            // Gráfica
            Expanded(
              child: lactanciaAsync.when(
                data: (lactanciaData) {
                  if (lactanciaData.registrosCiclo.length < 2) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF1565C0,
                              ).withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(AppRadius.xl),
                            ),
                            child: const Icon(
                              Icons.show_chart_rounded,
                              color: AppColors.tipoToro,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          const Text(
                            'Se necesitan al menos 2 registros en este ciclo.',
                            style: TextStyle(
                              color: AppColors.textTertiary,
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }
                  return MilkChartWidget(
                    registros: lactanciaData.registrosCiclo,
                  );
                },
                loading: () => Center(
                  child: Semantics(
                    label: 'Cargando',
                    child: CircularProgressIndicator(
                      color: AppColors.tipoToro,
                      strokeWidth: 2,
                    ),
                  ),
                ),
                error: (_, __) => const Center(
                  child: Text('Ocurrió un error. Intenta de nuevo.'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddOrde(BuildContext context, WidgetRef ref) {
    final litrosCtrl = TextEditingController();
    var fecha = DateTime.now();
    var saving = false;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Registrar Ordeña'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: litrosCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Litros',
                  hintText: 'Ej. 8.5',
                  suffixText: 'L',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              ),
              const SizedBox(height: AppSpacing.s16),
              InkWell(
                onTap: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: fecha,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                    locale: const Locale('es', 'ES'),
                  );
                  if (d != null) setLocal(() => fecha = d);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha',
                    border: OutlineInputBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(DateFormat('dd/MM/yyyy', 'es_MX').format(fecha)),
                      const Icon(Icons.calendar_today_rounded, size: 18),
                    ],
                  ),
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
                final litros = double.tryParse(
                  litrosCtrl.text.replaceAll(',', '.'),
                );
                if (litros == null || litros <= 0 || litros > 100) {
                  SnackbarUtils.showError(ctx, 'Litros inválidos (0.1 - 100)');
                  return;
                }
                setLocal(() => saving = true);
                try {
                  await ref
                      .read(produccionRepositoryProvider)
                      .registrarOrde(ganadoId, litros, fecha);
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    SnackbarUtils.showSuccess(context, 'Ordeña registrada');
                  }
                } catch (_) {
                  setLocal(() => saving = false);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
