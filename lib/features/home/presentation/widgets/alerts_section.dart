import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/services/app_logger.dart';
import '../../../ganado/domain/ganado_extensions.dart';
import '../../../salud/data/salud_repository.dart';
import '../../../salud/presentation/providers/salud_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/home_providers.dart';

class AlertsSection extends ConsumerWidget {
  const AlertsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(alertasActivasProvider);

    return alertsAsync.when(
      data: (alertas) {
        if (alertas.isEmpty) return const SizedBox.shrink();
        return _AlertsContent(alertas: alertas);
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _AlertsContent extends ConsumerWidget {
  final List<SaludAlert> alertas;
  const _AlertsContent({required this.alertas});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final urgentes = alertas.where((a) => a.esUrgente).length;
    final proximas = alertas.length - urgentes;
    final hasUrgentes = urgentes > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: hasUrgentes
                  ? const Color(0xFFF3D1D1)
                  : AppColors.border,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: hasUrgentes
                      ? AppColors.danger.withValues(alpha: 0.1)
                      : const Color(0xFF0F766E).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: ExcludeSemantics(
                  child: Icon(
                    hasUrgentes
                        ? Icons.warning_amber_rounded
                        : Icons.notifications_active_outlined,
                    size: 18,
                    color: hasUrgentes
                        ? AppColors.danger
                        : const Color(0xFF0F766E),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recordatorios',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Urgentes: $urgentes • Próximas: $proximas',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  _openInboxSheet(context);
                },
                icon: const Icon(Icons.notifications_none_rounded, size: 16),
                label: Text('Bandeja (${alertas.length})'),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: AppColors.textSecondary,
                  side: const BorderSide(color: AppColors.textDisabled),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: alertas.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final alerta = alertas[index];
              return _AlertPreviewCard(alerta: alerta);
            },
          ),
        ),
        const SizedBox(height: 22),
      ],
    );
  }

  void _openInboxSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.55,
          maxChildSize: 0.94,
          expand: false,
          builder: (context, scrollController) {
            return DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
              ),
              child: SafeArea(
                top: false,
                child: Consumer(
                  builder: (context, ref, _) {
                    final async = ref.watch(alertasActivasProvider);
                    return async.when(
                      loading: () => Center(
                        child: Semantics(
                          label: 'Cargando',
                          child: CircularProgressIndicator(
                            color: AppColors.accent,
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                      error: (_, __) => const Center(
                        child: Text('No se pudieron cargar las alertas.'),
                      ),
                      data: (liveAlerts) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                margin: const EdgeInsets.only(top: 8),
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: AppColors.textDisabled,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                              child: Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Bandeja de recordatorios',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF2E7D32,
                                      ).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${liveAlerts.length} activas',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.accent,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 1),
                            Expanded(
                              child: liveAlerts.isEmpty
                                  ? const Center(
                                      child: Text(
                                        'No hay recordatorios activos.',
                                        style: TextStyle(
                                          color: AppColors.textTertiary,
                                        ),
                                      ),
                                    )
                                  : ListView.separated(
                                      controller: scrollController,
                                      padding: const EdgeInsets.all(12),
                                      itemCount: liveAlerts.length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(height: AppSpacing.s8),
                                      itemBuilder: (context, i) =>
                                          _AlertInboxTile(
                                            alerta: liveAlerts[i],
                                          ),
                                    ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _AlertPreviewCard extends ConsumerWidget {
  final SaludAlert alerta;
  const _AlertPreviewCard({required this.alerta});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meta = _AlertUi.metaFor(alerta);

    return InkWell(
      onTap: () => _AlertActions.openAlert(context, alerta),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        width: 300,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: meta.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: ExcludeSemantics(
                    child: Icon(meta.icon, size: 16, color: meta.accent),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Text(
                    _AlertUi.shortType(alerta),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                _Tag(text: meta.shortDateLabel, color: meta.accent),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              alerta.titulo,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                height: 1.25,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            Text(
              _AlertUi.mainDetail(alerta),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                height: 1.3,
                color: Color(0xFF4B5563),
              ),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                const ExcludeSemantics(
                  child: Icon(
                    Icons.event_outlined,
                    size: 14,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(width: AppSpacing.s4),
                Expanded(
                  child: Text(
                    _AlertUi.fullDateLabel(alerta.fecha),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _AlertActions.openAlert(context, alerta),
                    icon: const Icon(Icons.open_in_new_rounded, size: 15),
                    label: const Text('Abrir'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      foregroundColor: const Color(0xFF1F2937),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Quitar del inicio',
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.textTertiary,
                  ),
                  onPressed: () => _AlertActions.dismiss(context, ref, alerta),
                ),
                if (alerta.dismissible)
                  IconButton(
                    tooltip: 'Marcar como hecho',
                    icon: const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                      color: AppColors.accent,
                    ),
                    onPressed: () =>
                        _AlertActions.markDone(context, ref, alerta),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertInboxTile extends ConsumerWidget {
  final SaludAlert alerta;
  const _AlertInboxTile({required this.alerta});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meta = _AlertUi.metaFor(alerta);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: meta.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: ExcludeSemantics(
                    child: Icon(meta.icon, size: 15, color: meta.accent),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Text(
                    alerta.titulo,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                _Tag(text: meta.shortDateLabel, color: meta.accent),
              ],
            ),
            const SizedBox(height: AppSpacing.s8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _SoftTag(label: _AlertUi.shortType(alerta)),
                _SoftTag(label: _AlertUi.secondaryDetail(alerta)),
                _SoftTag(label: _AlertUi.fullDateLabel(alerta.fecha)),
              ],
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              _AlertUi.mainDetail(alerta),
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF4B5563),
                height: 1.35,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => _AlertActions.openAlert(context, alerta),
                  icon: const Icon(Icons.open_in_new_rounded, size: 15),
                  label: const Text('Abrir'),
                ),
                TextButton.icon(
                  onPressed: () => _AlertActions.dismiss(context, ref, alerta),
                  icon: const Icon(Icons.close_rounded, size: 16),
                  label: const Text('Quitar'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textTertiary,
                  ),
                ),
                if (alerta.dismissible)
                  TextButton.icon(
                    onPressed: () =>
                        _AlertActions.markDone(context, ref, alerta),
                    icon: const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 16,
                    ),
                    label: const Text('Hecho'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.accent,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color color;
  const _Tag({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _SoftTag extends StatelessWidget {
  final String label;
  const _SoftTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceSub,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Color(0xFF4B5563),
        ),
      ),
    );
  }
}

class _AlertMeta {
  final Color accent;
  final IconData icon;
  final String shortDateLabel;

  const _AlertMeta({
    required this.accent,
    required this.icon,
    required this.shortDateLabel,
  });
}

class _AlertUi {
  static _AlertMeta metaFor(SaludAlert alerta) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final alertDate = DateTime(
      alerta.fecha.year,
      alerta.fecha.month,
      alerta.fecha.day,
    );
    final diff = alertDate.difference(today).inDays;

    final typeIcon = _iconForType(alerta.tipo);

    if (diff < 0) {
      return _AlertMeta(
        accent: AppColors.danger,
        icon: Icons.error_outline_rounded,
        shortDateLabel: 'Vencida ${diff.abs()}d',
      );
    }
    if (diff == 0) {
      return const _AlertMeta(
        accent: AppColors.danger,
        icon: Icons.warning_amber_rounded,
        shortDateLabel: 'Hoy',
      );
    }
    if (diff <= 3) {
      return _AlertMeta(
        accent: AppColors.warning,
        icon: Icons.schedule_rounded,
        shortDateLabel: diff == 1 ? 'Mañana' : 'En ${diff}d',
      );
    }
    return _AlertMeta(
      accent: AppColors.info,
      icon: typeIcon,
      shortDateLabel: DateFormat('dd MMM', 'es_MX').format(alerta.fecha),
    );
  }

  static String fullDateLabel(DateTime fecha) {
    return DateFormat('EEE d MMM yyyy', 'es_MX').format(fecha);
  }

  static String shortType(SaludAlert alerta) {
    switch (alerta.tipo) {
      case SaludAlertTipo.vacunaPendiente:
      case SaludAlertTipo.vacunaVencida:
        return alerta.esLote ? 'Vacunación por lote' : 'Vacunación individual';
      case SaludAlertTipo.partoProximo:
        return 'Seguimiento de parto';
      case SaludAlertTipo.seguimientoPostServicio:
        return 'Seguimiento reproductivo';
      case SaludAlertTipo.pesoPendiente:
        return 'Control de peso';
      case SaludAlertTipo.ordenaInactiva:
        return 'Producción de leche';
      case SaludAlertTipo.destete:
        return 'Destete';
      case SaludAlertTipo.sinServicio:
        return 'Dias abiertos';
    }
  }

  static String secondaryDetail(SaludAlert alerta) {
    if (alerta.esLote) {
      return '${alerta.ganadoIds.length} animales';
    }
    if (alerta.ganadoId != null) {
      return 'Animal #${alerta.ganadoId}';
    }
    return 'General';
  }

  static String mainDetail(SaludAlert alerta) {
    final base = alerta.descripcion.trim();
    if (alerta.tipo == SaludAlertTipo.vacunaPendiente ||
        alerta.tipo == SaludAlertTipo.vacunaVencida) {
      final tipo = alerta.tipoSanitario?.trim().isNotEmpty == true
          ? alerta.tipoSanitario!.trim()
          : 'Vacuna';
      final producto = alerta.producto?.trim().isNotEmpty == true
          ? alerta.producto!.trim()
          : 'Sin producto';
      if (alerta.esLote) {
        return '$tipo: $producto • ${alerta.ganadoIds.length} animales por atender.';
      }
      return '$tipo: $producto • $base';
    }
    return base;
  }

  static IconData _iconForType(SaludAlertTipo tipo) {
    switch (tipo) {
      case SaludAlertTipo.vacunaPendiente:
      case SaludAlertTipo.vacunaVencida:
        return Icons.vaccines_outlined;
      case SaludAlertTipo.partoProximo:
        return Icons.pets_outlined;
      case SaludAlertTipo.seguimientoPostServicio:
        return Icons.female_rounded;
      case SaludAlertTipo.pesoPendiente:
        return Icons.monitor_weight_outlined;
      case SaludAlertTipo.ordenaInactiva:
        return Icons.water_drop_outlined;
      case SaludAlertTipo.destete:
        return Icons.child_care_rounded;
      case SaludAlertTipo.sinServicio:
        return Icons.female_rounded;
    }
  }
}

class _AlertActions {
  static void openAlert(BuildContext context, SaludAlert alerta) {
    HapticFeedback.selectionClick();
    final route = _routeForAlert(alerta);
    if (route != null) {
      context.push(route);
    }
  }

  static Future<void> dismiss(
    BuildContext context,
    WidgetRef ref,
    SaludAlert alerta,
  ) async {
    try {
      await ref.read(alertsActionsProvider).dismissFromHome(alerta);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Alerta eliminada del inicio')),
        );
      }
    } catch (e, st) {
      AppLogger.error(e, st, 'Alerts.dismiss');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo eliminar la alerta: $e')),
        );
      }
    }
  }

  static Future<void> markDone(
    BuildContext context,
    WidgetRef ref,
    SaludAlert alerta,
  ) async {
    try {
      List<int>? ganadoIdsOverride;
      if (_esAlertaVacuna(alerta) && alerta.esLote) {
        final all = await ref.read(allGanadoProvider.future);
        final activos = all
            .where((a) => a.estado == 'activo')
            .toList(growable: false);
        if (!context.mounted) return;
        ganadoIdsOverride = await _seleccionarAnimalesLoteDesdeAlerta(
          context: context,
          activos: activos,
          alerta: alerta,
        );
        if (ganadoIdsOverride == null) return;
      }

      await ref
          .read(alertsActionsProvider)
          .markDone(alerta, ganadoIdsOverride: ganadoIdsOverride);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Alerta marcada como realizada')),
        );
      }
    } catch (e, st) {
      AppLogger.error(e, st, 'Alerts.markDone');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo marcar la alerta: $e')),
        );
      }
    }
  }

  static bool _esAlertaVacuna(SaludAlert alerta) {
    return alerta.tipo == SaludAlertTipo.vacunaPendiente ||
        alerta.tipo == SaludAlertTipo.vacunaVencida;
  }

  static Future<List<int>?> _seleccionarAnimalesLoteDesdeAlerta({
    required BuildContext context,
    required List<GanadoData> activos,
    required SaludAlert alerta,
  }) {
    final activosById = {for (final a in activos) a.id: a};
    final preseleccionados = alerta.ganadoIds
        .where(activosById.containsKey)
        .toSet();
    final todosActivosIds = activos.map((a) => a.id).toSet();

    return showModalBottomSheet<List<int>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      builder: (ctx) {
        var seleccionados = Set<int>.from(preseleccionados);
        var search = '';
        return StatefulBuilder(
          builder: (ctx, setStateModal) {
            final filtrados = activos
                .where((a) {
                  if (search.isEmpty) return true;
                  return a.searchText.contains(search);
                })
                .toList(growable: false);
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 12,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: SizedBox(
                  height: MediaQuery.of(ctx).size.height * 0.78,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Confirmar animales del lote',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        'Pendientes de este lote: ${alerta.ganadoIds.length} • Seleccionados: ${seleccionados.length}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      Semantics(
                        label: 'Buscar animal',
                        textField: true,
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Buscar por arete o nombre...',
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 20,
                            ),
                            isDense: true,
                            filled: true,
                            fillColor: AppColors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                          ),
                          onChanged: (v) => setStateModal(
                            () => search = v.toLowerCase().trim(),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Row(
                        children: [
                          TextButton(
                            onPressed: () => setStateModal(
                              () => seleccionados = Set<int>.from(
                                todosActivosIds,
                              ),
                            ),
                            child: const Text('Seleccionar todos'),
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          TextButton(
                            onPressed: () =>
                                setStateModal(() => seleccionados = <int>{}),
                            child: const Text('Limpiar'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Expanded(
                        child: filtrados.isEmpty
                            ? const Center(
                                child: Text(
                                  'No hay animales activos para mostrar',
                                  style: TextStyle(color: AppColors.textTertiary),
                                ),
                              )
                            : ListView.separated(
                                itemCount: filtrados.length,
                                separatorBuilder: (_, _) =>
                                    const Divider(height: 1),
                                itemBuilder: (ctx, i) {
                                  final a = filtrados[i];
                                  final isChecked = seleccionados.contains(
                                    a.id,
                                  );
                                  return CheckboxListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    value: isChecked,
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    title: Text(
                                      a.numeroArete ?? 'Sin arete',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    subtitle: Text(
                                      a.nombre?.trim().isNotEmpty == true
                                          ? a.nombre!.trim()
                                          : a.tipo,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    onChanged: (_) => setStateModal(() {
                                      if (isChecked) {
                                        seleccionados.remove(a.id);
                                      } else {
                                        seleccionados.add(a.id);
                                      }
                                    }),
                                  );
                                },
                              ),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: const Text('Cancelar'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: seleccionados.isEmpty
                                  ? null
                                  : () => Navigator.of(ctx).pop(
                                      seleccionados.toList(growable: false),
                                    ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accent,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Confirmar lote'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  static String? _routeForAlert(SaludAlert alerta) {
    switch (alerta.tipo) {
      case SaludAlertTipo.vacunaPendiente:
      case SaludAlertTipo.vacunaVencida:
        if (alerta.esLote) return Routes.vaccineList;
        if (alerta.ganadoId != null) {
          return Routes.buildGanadoDetail(alerta.ganadoId!);
        }
        return Routes.vaccineList;
      case SaludAlertTipo.partoProximo:
        if (alerta.ganadoId != null) {
          return Routes.buildGanadoDetail(alerta.ganadoId!);
        }
        return null;
      case SaludAlertTipo.seguimientoPostServicio:
        if (alerta.ganadoId != null) {
          return Routes.buildReproduccionProcesos(alerta.ganadoId!);
        }
        return null;
      case SaludAlertTipo.pesoPendiente:
        if (alerta.ganadoId != null) {
          return Routes.buildWeightChart(alerta.ganadoId!);
        }
        return null;
      case SaludAlertTipo.ordenaInactiva:
        if (alerta.ganadoId != null) {
          return Routes.buildMilkChart(alerta.ganadoId!);
        }
        return null;
      case SaludAlertTipo.destete:
        if (alerta.ganadoId != null) {
          return Routes.buildGanadoDetail(alerta.ganadoId!);
        }
        return null;
      case SaludAlertTipo.sinServicio:
        if (alerta.ganadoId != null) {
          return Routes.buildReproduccionProcesos(alerta.ganadoId!);
        }
        return null;
    }
  }
}
