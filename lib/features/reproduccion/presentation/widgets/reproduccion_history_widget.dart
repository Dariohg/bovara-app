import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/services/app_logger.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../domain/reproductive_timeline.dart';
import '../providers/reproduccion_provider.dart';

class ReproduccionHistoryWidget extends ConsumerWidget {
  final int ganadoId;
  final List<EventosReproductivo> eventos;
  final List<GanadoData> crias;
  final bool isEditable;

  const ReproduccionHistoryWidget({
    super.key,
    required this.ganadoId,
    required this.eventos,
    required this.crias,
    this.isEditable = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeline = buildReproductiveTimeline(eventos: eventos, crias: crias);
    final procesoActual = timeline.procesoActual;
    final cerrados = timeline.ciclos.where((c) => c.cerrado).toList();
    final preview = cerrados.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Text(
              'Reproduccion',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _CurrentStatusCard(status: timeline.estadoActual),
        const SizedBox(height: AppSpacing.s8),
        if (procesoActual == null)
          _NoActiveProcessCard(
            canStart: timeline.puedeIniciarNuevoProceso,
            bloqueoHasta: timeline.bloqueoHasta,
            onStart: isEditable
                ? () => _showStartProcessSheet(context, ref)
                : null,
          )
        else
          _ActiveProcessCard(
            proceso: procesoActual,
            pending: timeline.preguntaPendiente,
            isEditable: isEditable,
            onAction: (actionId) => _applyAction(context, ref, actionId),
            onCloseManual: () => _closeManual(context, ref),
            onOpenDetail: () => _openProcessDetail(context, procesoActual),
          ),
        const SizedBox(height: AppSpacing.s12),
        if (preview.isNotEmpty) ...[
          const Text(
            'Historial reciente',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          ...preview.map(
            (p) => _ClosedProcessRow(
              proceso: p,
              onTap: () => _openProcessDetail(context, p),
            ),
          ),
          if (cerrados.length > preview.length)
            TextButton(
              onPressed: () =>
                  context.push(Routes.buildReproduccionProcesos(ganadoId)),
              child: Text('Ver historial completo (${cerrados.length})'),
            ),
        ] else
          const Text(
            'Sin procesos cerrados.',
            style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
          ),
      ],
    );
  }

  Future<void> _showStartProcessSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.favorite_outline_rounded, semanticLabel: ''),
              title: const Text('Iniciar en celo'),
              onTap: () async {
                Navigator.pop(ctx);
                await _startProcess(context, ref, 'celo');
              },
            ),
            ListTile(
              leading: const Icon(Icons.male_rounded, semanticLabel: ''),
              title: const Text('Iniciar con monta'),
              onTap: () async {
                Navigator.pop(ctx);
                await _startProcess(context, ref, 'monta');
              },
            ),
            ListTile(
              leading: const Icon(Icons.science_outlined, semanticLabel: ''),
              title: const Text('Iniciar con inseminacion'),
              onTap: () async {
                Navigator.pop(ctx);
                await _startProcess(context, ref, 'inseminacion');
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startProcess(
    BuildContext context,
    WidgetRef ref,
    String tipo,
  ) async {
    final input = await _pickInput(context, title: 'Fecha de inicio');
    if (input == null) return;
    try {
      await ref
          .read(reproduccionRepositoryProvider)
          .iniciarProceso(
            ganadoId: ganadoId,
            eventoInicial: tipo,
            fechaEvento: input.$1,
            observaciones: input.$2,
          );
      if (context.mounted) {
        SnackbarUtils.showSuccess(context, 'Proceso iniciado');
      }
    } catch (e, st) {
      AppLogger.error(e, st, 'Reproduccion.iniciarProceso');
      if (context.mounted) {
        SnackbarUtils.showError(context, 'Error al iniciar proceso: $e');
      }
    }
  }

  Future<void> _applyAction(
    BuildContext context,
    WidgetRef ref,
    String actionId,
  ) async {
    final input = await _pickInput(context, title: 'Fecha del evento');
    if (input == null) return;
    try {
      await ref
          .read(reproduccionRepositoryProvider)
          .aplicarAccionGuiada(
            ganadoId: ganadoId,
            actionId: actionId,
            fecha: input.$1,
            observaciones: input.$2,
          );
      if (context.mounted) {
        SnackbarUtils.showSuccess(context, 'Evento registrado');
      }
    } catch (e, st) {
      AppLogger.error(e, st, 'Reproduccion.aplicarAccion');
      if (context.mounted) {
        SnackbarUtils.showError(context, 'Error al registrar evento: $e');
      }
    }
  }

  Future<void> _closeManual(BuildContext context, WidgetRef ref) async {
    final input = await _pickInput(
      context,
      title: 'Fecha de cierre manual',
      noteLabel: 'Motivo de cierre',
    );
    if (input == null) return;

    try {
      await ref
          .read(reproduccionRepositoryProvider)
          .cerrarProcesoManual(
            ganadoId: ganadoId,
            fecha: input.$1,
            observaciones: input.$2,
          );
      if (context.mounted) {
        SnackbarUtils.showSuccess(context, 'Proceso cerrado manualmente');
      }
    } catch (e, st) {
      AppLogger.error(e, st, 'Reproduccion.cerrarProceso');
      if (context.mounted) {
        SnackbarUtils.showError(context, 'Error al cerrar proceso: $e');
      }
    }
  }

  Future<(DateTime, String?)?> _pickInput(
    BuildContext context, {
    required String title,
    String noteLabel = 'Nota (opcional)',
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: now,
      helpText: title,
    );
    if (picked == null) return null;
    if (!context.mounted) return null;

    final ctrl = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Agregar nota'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: InputDecoration(hintText: noteLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (accepted != true) {
      ctrl.dispose();
      return null;
    }
    final note = ctrl.text.trim().isEmpty ? null : ctrl.text.trim();
    ctrl.dispose();
    return (picked, note);
  }

  void _openProcessDetail(BuildContext context, ReproCycle proceso) {
    if (proceso.eventoIds.isEmpty) {
      SnackbarUtils.showError(
        context,
        'Este proceso no tiene eventos para mostrar detalle.',
      );
      return;
    }
    final eventoId = proceso.eventoIds.first;
    context.push(Routes.buildReproduccionProceso(ganadoId, eventoId));
  }
}

class _CurrentStatusCard extends StatelessWidget {
  final ReproCurrentStatus? status;

  const _CurrentStatusCard({required this.status});

  @override
  Widget build(BuildContext context) {
    if (status == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Asi va: ${status!.titulo}',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: AppColors.accentDark,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            status!.detalle,
            style: const TextStyle(fontSize: 12, color: AppColors.accentDark),
          ),
          if (status!.fechaSiguienteSugerida != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Revisar de nuevo: ${DateFormat('dd/MM/yyyy', 'es_MX').format(status!.fechaSiguienteSugerida!)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                  color: AppColors.accentDark,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NoActiveProcessCard extends StatelessWidget {
  final bool canStart;
  final DateTime? bloqueoHasta;
  final VoidCallback? onStart;

  const _NoActiveProcessCard({
    required this.canStart,
    required this.bloqueoHasta,
    this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'No hay proceso activo',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          if (!canStart && bloqueoHasta != null)
            Text(
              'Puedes iniciar nuevo proceso desde el ${DateFormat('dd/MM/yyyy', 'es_MX').format(bloqueoHasta!)} (descanso posparto).',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textTertiary,
              ),
            )
          else
            const Text(
              'Puedes iniciar un proceso nuevo con fecha de hoy o de semanas anteriores.',
              style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
            ),
          if (canStart)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: FilledButton(
                onPressed: onStart,
                child: const Text('Iniciar proceso'),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActiveProcessCard extends StatelessWidget {
  final ReproCycle proceso;
  final ReproPendingQuestion? pending;
  final bool isEditable;
  final ValueChanged<String> onAction;
  final VoidCallback onCloseManual;
  final VoidCallback onOpenDetail;

  const _ActiveProcessCard({
    required this.proceso,
    required this.pending,
    required this.isEditable,
    required this.onAction,
    required this.onCloseManual,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    final (icon, chipBg, chipFg, chipText) = _outcomeVisual(proceso.outcome);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: chipFg),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  buildProcessLabel(proceso),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  chipText,
                  style: TextStyle(
                    color: chipFg,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            'Iniciado: ${DateFormat('dd/MM/yyyy', 'es_MX').format(proceso.inicio)}',
            style: const TextStyle(fontSize: 12, color: AppColors.textTertiary),
          ),
          if (pending != null) ...[
            const SizedBox(height: 10),
            Text(
              pending!.question,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              pending!.helpText,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: pending!.actions
                  .map(
                    (a) => OutlinedButton(
                      onPressed: isEditable ? () => onAction(a.id) : null,
                      child: Text(a.label),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (isEditable)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: onOpenDetail,
                    icon: const Icon(Icons.timeline_outlined),
                    label: const Text('Ver detalle'),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  TextButton.icon(
                    onPressed: onCloseManual,
                    icon: const Icon(
                      Icons.stop_circle_outlined,
                      color: AppColors.danger,
                    ),
                    label: const Text(
                      'Cerrar proceso',
                      style: TextStyle(color: AppColors.danger),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  (IconData, Color, Color, String) _outcomeVisual(ReproCycleOutcome outcome) {
    switch (outcome) {
      case ReproCycleOutcome.abierto:
        return (
          Icons.autorenew_rounded,
          AppColors.info.withValues(alpha: 0.16),
          AppColors.info,
          'Activo',
        );
      case ReproCycleOutcome.retornoCelo:
        return (
          Icons.favorite_outline_rounded,
          AppColors.reproRetornoCelo.withValues(alpha: 0.12),
          AppColors.reproRetornoCelo,
          'Retorno',
        );
      case ReproCycleOutcome.vaciaConfirmada:
        return (
          Icons.highlight_off_rounded,
          AppColors.surfaceSub,
          AppColors.textSecondary,
          'Vacia',
        );
      case ReproCycleOutcome.partoExitoso:
        return (
          Icons.child_friendly_rounded,
          AppColors.reproParto.withValues(alpha: 0.12),
          AppColors.reproParto,
          'Parto',
        );
      case ReproCycleOutcome.aborto:
        return (
          Icons.warning_amber_rounded,
          AppColors.danger.withValues(alpha: 0.12),
          AppColors.danger,
          'Aborto',
        );
      case ReproCycleOutcome.cierreManual:
        return (
          Icons.stop_circle_outlined,
          AppColors.reproCierreManual.withValues(alpha: 0.12),
          AppColors.reproCierreManual,
          'Manual',
        );
    }
  }
}

class _ClosedProcessRow extends StatelessWidget {
  final ReproCycle proceso;
  final VoidCallback onTap;

  const _ClosedProcessRow({required this.proceso, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final (icon, bg, fg, text) = _visual(proceso.outcome);
    final rango = proceso.fin == null
        ? DateFormat('dd/MM/yyyy', 'es_MX').format(proceso.inicio)
        : '${DateFormat('dd/MM/yyyy', 'es_MX').format(proceso.inicio)} - ${DateFormat('dd/MM/yyyy', 'es_MX').format(proceso.fin!)}';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    buildProcessLabel(proceso),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    rango,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                text,
                style: TextStyle(
                  color: fg,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s4),
            const Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }

  (IconData, Color, Color, String) _visual(ReproCycleOutcome outcome) {
    switch (outcome) {
      case ReproCycleOutcome.abierto:
        return (
          Icons.autorenew_rounded,
          AppColors.info.withValues(alpha: 0.16),
          AppColors.info,
          'Activo',
        );
      case ReproCycleOutcome.retornoCelo:
        return (
          Icons.favorite_outline_rounded,
          AppColors.reproRetornoCelo.withValues(alpha: 0.12),
          AppColors.reproRetornoCelo,
          'Retorno',
        );
      case ReproCycleOutcome.vaciaConfirmada:
        return (
          Icons.highlight_off_rounded,
          AppColors.surfaceSub,
          AppColors.textSecondary,
          'Vacia',
        );
      case ReproCycleOutcome.partoExitoso:
        return (
          Icons.child_friendly_rounded,
          AppColors.reproParto.withValues(alpha: 0.12),
          AppColors.reproParto,
          'Parto',
        );
      case ReproCycleOutcome.aborto:
        return (
          Icons.warning_amber_rounded,
          AppColors.danger.withValues(alpha: 0.12),
          AppColors.danger,
          'Aborto',
        );
      case ReproCycleOutcome.cierreManual:
        return (
          Icons.stop_circle_outlined,
          AppColors.reproCierreManual.withValues(alpha: 0.12),
          AppColors.reproCierreManual,
          'Manual',
        );
    }
  }
}
