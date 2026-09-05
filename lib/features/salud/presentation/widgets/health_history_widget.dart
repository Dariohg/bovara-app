import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/services/app_logger.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../providers/salud_provider.dart';

// ─── Event type config ───────────────────────────────────────────────────────
class _EventConfig {
  final Color color;
  final IconData icon;
  const _EventConfig(this.color, this.icon);
}

_EventConfig _configForTipo(String tipo) {
  switch (tipo) {
    case 'Vacuna':
      return const _EventConfig(AppColors.saludVacuna, Icons.vaccines_outlined);
    case 'Desparasitación':
      return const _EventConfig(AppColors.saludDesparasitacion, Icons.bug_report_outlined);
    case 'Vitamina':
      return const _EventConfig(AppColors.saludVitamina, Icons.bolt_outlined);
    default:
      return const _EventConfig(
        AppColors.saludTratamiento,
        Icons.medical_services_outlined,
      );
  }
}

// ─── Widget ──────────────────────────────────────────────────────────────────
class HealthHistoryWidget extends ConsumerStatefulWidget {
  final int ganadoId;
  final List<EventosSanitario> eventos;
  final bool isEditable;
  final String title;

  const HealthHistoryWidget({
    super.key,
    required this.ganadoId,
    required this.eventos,
    this.isEditable = true,
    this.title = 'Carnet Sanitario',
  });

  @override
  ConsumerState<HealthHistoryWidget> createState() =>
      _HealthHistoryWidgetState();
}

class _HealthHistoryWidgetState extends ConsumerState<HealthHistoryWidget> {
  static const int _pageSize = 20;
  int _visibleCount = _pageSize;

  @override
  Widget build(BuildContext context) {
    final total = widget.eventos.length;
    final visibleCount = total < _visibleCount ? total : _visibleCount;
    final visibleEventos = widget.eventos
        .take(visibleCount)
        .toList(growable: false);
    final hasMore = total > visibleCount;
    final canCollapse = visibleCount > _pageSize && total > _pageSize;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            if (widget.isEditable)
              TextButton.icon(
                onPressed: () =>
                    context.push(Routes.buildAddHealthEvent(widget.ganadoId)),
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
        const SizedBox(height: 10),

        // Empty state
        if (widget.eventos.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text(
              'Sin registros sanitarios.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          )
        else
          ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => const LinearGradient(
              stops: [0.0, 0.78, 1.0],
              colors: [Colors.white, Colors.white, Colors.transparent],
            ).createShader(bounds),
            child: SizedBox(
              height: 148,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: visibleEventos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                padding: const EdgeInsets.symmetric(vertical: 2),
                itemBuilder: (context, index) {
                  final evento = visibleEventos[index];
                  final canDelete = widget.isEditable && !evento.esLote;
                  final cfg = _configForTipo(evento.tipo);

                  return _HealthCard(
                    evento: evento,
                    cfg: cfg,
                    canDelete: canDelete,
                    esLote: evento.esLote,
                    onDelete: () => _confirmDelete(context, ref, evento.id),
                  );
                },
              ),
            ),
          ), // ShaderMask
        if (widget.eventos.isNotEmpty && (hasMore || canCollapse))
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

  void _confirmDelete(BuildContext context, WidgetRef ref, int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar evento'),
        content: const Text('¿Deseas borrar este registro de salud?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(saludRepositoryProvider).eliminarEvento(id);
              } catch (e, st) {
                AppLogger.error(e, st, 'Salud.eliminarEvento');
                if (context.mounted) {
                  SnackbarUtils.showError(context, 'Error al eliminar');
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

// ─── Card ────────────────────────────────────────────────────────────────────
class _HealthCard extends StatelessWidget {
  final EventosSanitario evento;
  final _EventConfig cfg;
  final bool canDelete;
  final bool esLote;
  final VoidCallback onDelete;

  const _HealthCard({
    required this.evento,
    required this.cfg,
    required this.canDelete,
    required this.esLote,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 152,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Fila superior: icono + badges + X ─────────────────
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: cfg.color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(cfg.icon, color: cfg.color, size: 15),
              ),
              const SizedBox(width: 6),
              if (esLote)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.saludDesparasitacion.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: AppColors.saludDesparasitacion.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Text(
                    'Lote',
                    style: TextStyle(
                      fontSize: 9,
                      color: AppColors.saludDesparasitacion,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const Spacer(),
              if (canDelete)
                GestureDetector(
                  onTap: onDelete,
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: AppColors.textDisabled,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),

          // ── Producto ───────────────────────────────────────────
          Text(
            evento.producto,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: AppColors.textPrimary,
              height: 1.25,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          if (evento.dosis != null) ...[
            const SizedBox(height: 3),
            Text(
              evento.dosis!,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textTertiary,
                height: 1.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          const SizedBox(height: AppSpacing.s8),

          // ── Tipo badge ─────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: cfg.color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              evento.tipo,
              style: TextStyle(
                fontSize: 10,
                color: cfg.color,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          const SizedBox(height: 5),

          // ── Fecha ──────────────────────────────────────────────
          Text(
            DateFormat('d MMM yyyy', 'es_MX').format(evento.fecha),
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
