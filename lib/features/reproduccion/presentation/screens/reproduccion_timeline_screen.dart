import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/app_logger.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../ganado/presentation/providers/ganado_detail_provider.dart';
import '../../domain/reproductive_timeline.dart';
import '../providers/reproduccion_provider.dart';

class ReproduccionTimelineScreen extends ConsumerStatefulWidget {
  final int ganadoId;
  final int? focusEventoId;

  const ReproduccionTimelineScreen({
    super.key,
    required this.ganadoId,
    this.focusEventoId,
  });

  @override
  ConsumerState<ReproduccionTimelineScreen> createState() =>
      _ReproduccionTimelineScreenState();
}

class _ReproduccionTimelineScreenState
    extends ConsumerState<ReproduccionTimelineScreen> {
  static const int _pageSize = 8;
  int _visibleCount = _pageSize;

  @override
  void didUpdateWidget(covariant ReproduccionTimelineScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ganadoId != widget.ganadoId ||
        oldWidget.focusEventoId != widget.focusEventoId) {
      _visibleCount = _pageSize;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ganadoId = widget.ganadoId;
    final focusEventoId = widget.focusEventoId;
    final eventosAsync = ref.watch(reproduccionHistorialProvider(ganadoId));
    final criasAsync = ref.watch(criasProvider(ganadoId));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          focusEventoId == null
              ? 'Historial reproductivo'
              : 'Detalle del proceso',
        ),
      ),
      body: eventosAsync.when(
        loading: () => Center(child: Semantics(label: 'Cargando', child: CircularProgressIndicator())),
        error: (_, __) =>
            const Center(child: Text('Error al cargar historial')),
        data: (eventos) {
          return criasAsync.when(
            loading: () => Center(child: Semantics(label: 'Cargando', child: CircularProgressIndicator())),
            error: (_, __) =>
                const Center(child: Text('Error al cargar crias')),
            data: (crias) {
              final timeline = buildReproductiveTimeline(
                eventos: eventos,
                crias: crias,
              );
              final eventosMap = {for (final e in eventos) e.id: e};

              if (timeline.ciclos.isEmpty) {
                return const Center(child: Text('Sin procesos reproductivos.'));
              }

              if (focusEventoId != null) {
                ReproCycle? proceso;
                for (final c in timeline.ciclos) {
                  if (c.eventoIds.contains(focusEventoId)) {
                    proceso = c;
                    break;
                  }
                }
                if (proceso == null) {
                  return const Center(
                    child: Text('No se encontro el proceso seleccionado.'),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _ProcessCard(
                      ganadoId: ganadoId,
                      proceso: proceso,
                      eventosMap: eventosMap,
                    ),
                  ],
                );
              }

              final total = timeline.ciclos.length;
              final visibleCount = total < _visibleCount
                  ? total
                  : _visibleCount;
              final visibleCycles = timeline.ciclos
                  .take(visibleCount)
                  .toList(growable: false);
              final hasMore = total > visibleCount;
              final canCollapse = visibleCount > _pageSize && total > _pageSize;

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (var i = 0; i < visibleCycles.length; i++) ...[
                    _ProcessCard(
                      ganadoId: ganadoId,
                      proceso: visibleCycles[i],
                      eventosMap: eventosMap,
                    ),
                    if (i != visibleCycles.length - 1)
                      const SizedBox(height: 10),
                  ],
                  if (hasMore || canCollapse) ...[
                    const SizedBox(height: AppSpacing.s8),
                    Row(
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
                            color: AppColors.textTertiary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ProcessCard extends ConsumerWidget {
  final int ganadoId;
  final ReproCycle proceso;
  final Map<int, EventosReproductivo> eventosMap;

  const _ProcessCard({
    required this.ganadoId,
    required this.proceso,
    required this.eventosMap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (icon, bg, fg, tag) = _visual(proceso.outcome);
    final rango = proceso.fin == null
        ? 'Inicio: ${DateFormat('dd/MM/yyyy', 'es_MX').format(proceso.inicio)}'
        : '${DateFormat('dd/MM/yyyy', 'es_MX').format(proceso.inicio)} - ${DateFormat('dd/MM/yyyy', 'es_MX').format(proceso.fin!)}';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        buildProcessLabel(proceso),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(
                      color: fg,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v == 'delete') {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Eliminar proceso'),
                          content: const Text(
                            'Se eliminaran todos los eventos de este proceso. Las crias NO se borran. ¿Continuar?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancelar'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Eliminar'),
                            ),
                          ],
                        ),
                      );
                      if (ok == true) {
                        await ref
                            .read(reproduccionRepositoryProvider)
                            .deleteProceso(
                              ganadoId: ganadoId,
                              eventoIds: proceso.eventoIds,
                            );
                        if (context.mounted) {
                          SnackbarUtils.showSuccess(
                            context,
                            'Proceso eliminado',
                          );
                        }
                      }
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Eliminar proceso'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s8),
            ...List.generate(proceso.fases.length, (idx) {
              final phase = proceso.fases[idx];
              final isLast = idx == proceso.fases.length - 1;
              final editableEvent = phase.eventoId != null
                  ? eventosMap[phase.eventoId!]
                  : null;
              return _TimelinePhaseRow(
                phase: phase,
                isLast: isLast,
                editableEvent: editableEvent,
                onEdit: editableEvent == null
                    ? null
                    : () => _editEvent(context, ref, editableEvent),
                onDelete: editableEvent == null
                    ? null
                    : () => _deleteEvent(context, ref, editableEvent),
              );
            }),
            if (proceso.outcome == ReproCycleOutcome.partoExitoso) ...[
              const SizedBox(height: AppSpacing.s8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: proceso.criasNacimiento
                    .map(
                      (c) => Chip(
                        label: Text(c.nombre ?? c.numeroArete ?? 'Cria'),
                      ),
                    )
                    .toList(),
              ),
            ],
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

  Future<void> _editEvent(
    BuildContext context,
    WidgetRef ref,
    EventosReproductivo evento,
  ) async {
    final noteCtrl = TextEditingController(text: evento.observaciones ?? '');
    String? resultado = evento.resultado;
    var fecha = evento.fechaEvento;

    final tipoLabel = _tipoLabel(evento.tipoEvento);
    final hasResultado = evento.tipoEvento == 'palpacion' ||
        evento.tipoEvento == 'monta' ||
        evento.tipoEvento == 'inseminacion';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Editar: $tipoLabel'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
              if (hasResultado) ...[
                const SizedBox(height: AppSpacing.s12),
                DropdownButtonFormField<String>(
                  initialValue: resultado,
                  decoration: const InputDecoration(
                    labelText: 'Resultado',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'preñada', child: Text('Preñada')),
                    DropdownMenuItem(value: 'vacia', child: Text('Vacía')),
                    DropdownMenuItem(
                      value: 'pendiente',
                      child: Text('Pendiente'),
                    ),
                  ],
                  onChanged: (v) => setLocal(() => resultado = v),
                ),
              ],
              const SizedBox(height: AppSpacing.s12),
              TextField(
                controller: noteCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Observaciones',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    if (ok != true) {
      noteCtrl.dispose();
      return;
    }

    try {
      await ref
          .read(reproduccionRepositoryProvider)
          .saveEvento(
            id: evento.id,
            ganadoId: evento.ganadoId,
            tipoEvento: evento.tipoEvento,
            fechaEvento: fecha,
            resultado: resultado,
            fechaProbableParto:
                (evento.tipoEvento == 'monta' ||
                    evento.tipoEvento == 'inseminacion')
                ? fecha.add(const Duration(days: 283))
                : evento.fechaProbableParto,
            observaciones: noteCtrl.text.trim().isEmpty
                ? null
                : noteCtrl.text.trim(),
          );
      if (context.mounted) {
        SnackbarUtils.showSuccess(context, 'Evento actualizado');
      }
    } catch (e, st) {
      AppLogger.error(e, st, 'Reproduccion.editarEvento');
      if (context.mounted) {
        SnackbarUtils.showError(context, 'Error al editar evento: $e');
      }
    } finally {
      noteCtrl.dispose();
    }
  }

  Future<void> _deleteEvent(
    BuildContext context,
    WidgetRef ref,
    EventosReproductivo evento,
  ) async {
    final tipoLabel = _tipoLabel(evento.tipoEvento);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar evento'),
        content: Text(
          '¿Eliminar "$tipoLabel" del ${DateFormat('dd/MM/yyyy', 'es_MX').format(evento.fechaEvento)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(reproduccionRepositoryProvider).deleteEvento(evento.id);
      if (context.mounted) {
        SnackbarUtils.showSuccess(context, 'Evento eliminado');
      }
    } catch (e, st) {
      AppLogger.error(e, st, 'Reproduccion.eliminarEvento');
      if (context.mounted) {
        SnackbarUtils.showError(context, 'Error al eliminar evento');
      }
    }
  }

  String _tipoLabel(String tipo) {
    return switch (tipo.toLowerCase()) {
      'celo' => 'Celo',
      'monta' => 'Monta',
      'inseminacion' || 'inseminación' => 'Inseminación',
      'palpacion' || 'palpación' => 'Palpación',
      'parto' => 'Parto',
      'aborto' => 'Aborto',
      _ => tipo,
    };
  }
}

class _TimelinePhaseRow extends StatelessWidget {
  final ReproTimelinePhase phase;
  final bool isLast;
  final EventosReproductivo? editableEvent;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _TimelinePhaseRow({
    required this.phase,
    required this.isLast,
    this.editableEvent,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                const SizedBox(height: 5),
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.reproServicio,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      color: AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          phase.titulo,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          DateFormat('dd/MM/yyyy', 'es_MX').format(phase.fecha),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ),
                      if (onEdit != null || onDelete != null)
                        PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'edit') onEdit?.call();
                            if (v == 'delete') onDelete?.call();
                          },
                          icon: const Icon(
                            Icons.more_vert_rounded,
                            size: 18,
                            color: AppColors.textTertiary,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 28,
                            minHeight: 28,
                          ),
                          itemBuilder: (_) => [
                            if (onEdit != null)
                              const PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit_outlined, size: 18),
                                    SizedBox(width: AppSpacing.s8),
                                    Text('Editar'),
                                  ],
                                ),
                              ),
                            if (onDelete != null)
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete_outline_rounded,
                                        size: 18, color: Colors.red),
                                    SizedBox(width: AppSpacing.s8),
                                    Text('Eliminar',
                                        style: TextStyle(color: Colors.red)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                  if ((phase.detalle ?? '').trim().isNotEmpty)
                    Text(
                      phase.detalle!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  if (phase.sintetico)
                    const Text(
                      'Registro agregado automaticamente',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
