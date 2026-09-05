import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../ganado/domain/ganado_extensions.dart';
import '../../../ganado/presentation/providers/ganado_providers.dart';
import '../providers/lotes_providers.dart';

class LoteDetailScreen extends ConsumerStatefulWidget {
  final int loteId;
  const LoteDetailScreen({super.key, required this.loteId});

  @override
  ConsumerState<LoteDetailScreen> createState() => _LoteDetailScreenState();
}

class _LoteDetailScreenState extends ConsumerState<LoteDetailScreen> {
  Lote? _lote;

  @override
  Widget build(BuildContext context) {
    final lotesAsync = ref.watch(allLotesProvider);
    final animalesAsync = ref.watch(animalesByLoteProvider(widget.loteId));
    final potrerosAsync = ref.watch(allPotrerosProvider);

    // Find the lote from the stream
    final lote = lotesAsync.whenData((lotes) {
      try {
        return lotes.firstWhere((l) => l.id == widget.loteId);
      } catch (_) {
        return null;
      }
    });

    final loteData = lote.valueOrNull;
    if (loteData != null) _lote = loteData;
    final displayLote = _lote;

    final potrerosMap = {
      for (final p in (potrerosAsync.valueOrNull ?? [])) p.id: p,
    };

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          displayLote?.nombre ?? 'Detalle del Lote',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        leading: IconButton(
          tooltip: 'Regresar',
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.more_vert_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md)),
            onSelected: (value) {
              if (value == 'edit' && displayLote != null) {
                context.push(Routes.buildEditLote(displayLote.id));
              } else if (value == 'delete') {
                _confirmDelete(context);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_rounded,
                        size: 20, color: AppColors.textSecondary),
                    SizedBox(width: 10),
                    Text('Editar',
                        style: TextStyle(
                            fontWeight: FontWeight.w500, fontSize: 14)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded,
                        size: 20, color: AppColors.danger),
                    SizedBox(width: 10),
                    Text('Eliminar',
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            color: AppColors.danger)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.s8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: lote.isLoading
          ? const SafeArea(child: SkeletonList(count: 4))
          : lote.hasError
              ? ErrorRetryWidget(
                  message: 'No se pudo cargar el lote.',
                  onRetry: () => ref.invalidate(allLotesProvider),
                )
              : displayLote == null
                  ? const Center(
                      child: Text('Lote no encontrado',
                          style: TextStyle(color: AppColors.textMuted)))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Info section ──────────────────────────────────
                          _InfoSection(
                            lote: displayLote,
                            potrero: displayLote.potreroId != null
                                ? potrerosMap[displayLote.potreroId]
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.s24),
                          const Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.border),
                          const SizedBox(height: AppSpacing.s20),

                          // ── Animals section ──────────────────────────────
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Animales en este lote',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  _showAddAnimalesSheet(context);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.accent
                                        .withValues(alpha: 0.1),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.add_rounded,
                                          size: 16,
                                          color: AppColors.accent),
                                      SizedBox(width: AppSpacing.s4),
                                      Text(
                                        'Agregar',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          animalesAsync.when(
                            loading: () =>
                                const SkeletonList(count: 3),
                            error: (_, __) => ErrorRetryWidget(
                              message:
                                  'Error al cargar animales.',
                              onRetry: () => ref.invalidate(
                                  animalesByLoteProvider(
                                      widget.loteId)),
                            ),
                            data: (animales) {
                              if (animales.isEmpty) {
                                return Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius:
                                        BorderRadius.circular(
                                            AppRadius.lg),
                                    border: Border.all(
                                        color: AppColors.border),
                                  ),
                                  child: const Column(
                                    children: [
                                      Icon(Icons.pets_rounded,
                                          size: 32,
                                          color:
                                              AppColors.textDisabled),
                                      SizedBox(height: AppSpacing.s8),
                                      Text(
                                        'No hay animales asignados',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color:
                                              AppColors.textTertiary,
                                        ),
                                      ),
                                      SizedBox(height: AppSpacing.s4),
                                      Text(
                                        'Toca "Agregar" para asignar animales a este lote.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color:
                                              AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return Column(
                                children: animales
                                    .map((animal) =>
                                        _AnimalTile(
                                          animal: animal,
                                          loteId: widget.loteId,
                                          onTap: () {
                                            HapticFeedback
                                                .lightImpact();
                                            context.push(Routes
                                                .buildGanadoDetail(
                                                    animal.id));
                                          },
                                          onRemove: () =>
                                              _confirmRemoveAnimal(
                                                  context,
                                                  animal),
                                        ))
                                    .toList(),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xxl)),
        backgroundColor: Colors.white,
        title: const Text(
          'Eliminar lote',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        content: const Text(
          'Se eliminara este lote y se desasignaran todos los animales. Esta accion no se puede deshacer.',
          style: TextStyle(fontSize: 14, color: AppColors.textTertiary),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style:
                TextButton.styleFrom(foregroundColor: AppColors.textTertiary),
            child: const Text('Cancelar',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final repository = ref.read(lotesRepositoryProvider);
              await repository.deleteLote(widget.loteId);
              if (context.mounted) {
                SnackbarUtils.showSuccess(context, 'Lote eliminado');
                context.pop();
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Eliminar',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _confirmRemoveAnimal(BuildContext context, GanadoData animal) {
    final title = animal.nombre ?? animal.numeroArete ?? 'este animal';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xxl)),
        backgroundColor: Colors.white,
        title: const Text(
          'Quitar del lote',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        content: Text(
          'Se quitara a "$title" de este lote. El animal no sera eliminado del inventario.',
          style: const TextStyle(fontSize: 14, color: AppColors.textTertiary),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style:
                TextButton.styleFrom(foregroundColor: AppColors.textTertiary),
            child: const Text('Cancelar',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final repository = ref.read(lotesRepositoryProvider);
              await repository
                  .removeAnimalFromLote(animal.id, widget.loteId);
              if (context.mounted) {
                SnackbarUtils.showSuccess(context, 'Animal quitado del lote');
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Quitar',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showAddAnimalesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AnimalSelectorSheet(loteId: widget.loteId),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Info section
// ─────────────────────────────────────────────────────────────────────────────

class _InfoSection extends StatelessWidget {
  final Lote lote;
  final Potrero? potrero;

  const _InfoSection({required this.lote, this.potrero});

  Color _parseLoteColor() {
    try {
      return Color(int.parse(lote.color, radix: 16));
    } catch (_) {
      return AppColors.accent;
    }
  }

  String _propositoLabel(String proposito) {
    switch (proposito.toLowerCase()) {
      case 'engorda':
        return 'Engorda';
      case 'cria':
        return 'Cria';
      case 'ordena':
        return 'Ordena';
      case 'cuarentena':
        return 'Cuarentena';
      case 'otro':
        return 'Otro';
      default:
        return proposito;
    }
  }

  @override
  Widget build(BuildContext context) {
    final loteColor = _parseLoteColor();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: loteColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: loteColor.withValues(alpha: 0.4),
                    width: 2,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  lote.nombre,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _InfoRow(
            icon: Icons.flag_rounded,
            label: 'Proposito',
            value: _propositoLabel(lote.proposito),
          ),
          const SizedBox(height: AppSpacing.s8),
          _InfoRow(
            icon: Icons.fence_rounded,
            label: 'Potrero',
            value: potrero?.nombre ?? 'Sin asignar',
          ),
          const SizedBox(height: AppSpacing.s8),
          _InfoRow(
            icon: Icons.calendar_today_rounded,
            label: 'Creacion',
            value: DateFormat('dd/MM/yyyy', 'es_MX').format(lote.fechaCreacion),
          ),
          if (lote.notas != null && lote.notas!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s8),
            _InfoRow(
              icon: Icons.notes_rounded,
              label: 'Notas',
              value: lote.notas!,
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),
        const SizedBox(width: AppSpacing.s8),
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textTertiary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animal tile with swipe-to-remove
// ─────────────────────────────────────────────────────────────────────────────

class _AnimalTile extends StatelessWidget {
  final GanadoData animal;
  final int loteId;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _AnimalTile({
    required this.animal,
    required this.loteId,
    required this.onTap,
    required this.onRemove,
  });

  Color _tipoColor(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'toro':
        return AppColors.tipoToro;
      case 'vaca':
        return AppColors.tipoVaca;
      case 'becerro':
      case 'torito':
        return AppColors.tipoBecerro;
      case 'becerra':
        return AppColors.tipoBecerra;
      default:
        return AppColors.textTertiary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = animal.displayTitle();
    final subtitle = animal.displaySubtitle;
    final tipoColor = _tipoColor(animal.tipo);

    return Dismissible(
      key: ValueKey('lote_${loteId}_animal_${animal.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onRemove();
        return false; // dialog handles actual removal
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: const Icon(
          Icons.remove_circle_outline_rounded,
          color: AppColors.danger,
          size: 22,
        ),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: tipoColor.withValues(alpha: 0.1),
                            borderRadius:
                                BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Text(
                            animal.tipoLegible,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: tipoColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animal multi-selector bottom sheet
// ─────────────────────────────────────────────────────────────────────────────

class _AnimalSelectorSheet extends ConsumerStatefulWidget {
  final int loteId;
  const _AnimalSelectorSheet({required this.loteId});

  @override
  ConsumerState<_AnimalSelectorSheet> createState() =>
      _AnimalSelectorSheetState();
}

class _AnimalSelectorSheetState extends ConsumerState<_AnimalSelectorSheet> {
  final Set<int> _selected = {};
  String _search = '';
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final allGanadoAsync = ref.watch(allGanadoProvider);
    final currentAnimalsAsync =
        ref.watch(animalesByLoteProvider(widget.loteId));

    final currentIds =
        currentAnimalsAsync.valueOrNull?.map((a) => a.id).toSet() ?? {};

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      child: Column(
        children: [
          // Handle
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),

          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Seleccionar animales',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                if (_selected.isNotEmpty)
                  Text(
                    '${_selected.length} seleccionados',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s12),

          // Search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                style: const TextStyle(
                    fontSize: 14, color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Buscar por nombre o arete...',
                  hintStyle:
                      TextStyle(color: AppColors.textMuted, fontSize: 14),
                  prefixIcon: Icon(Icons.search_rounded,
                      color: AppColors.textMuted, size: 20),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s12),

          // List
          Expanded(
            child: allGanadoAsync.when(
              loading: () => const SkeletonList(count: 5),
              error: (_, __) => const Center(
                  child: Text('Error al cargar animales')),
              data: (allAnimals) {
                // Filter to only active animals not already in lote
                var available = allAnimals
                    .where((a) =>
                        a.estado == 'activo' && !currentIds.contains(a.id))
                    .toList();

                if (_search.isNotEmpty) {
                  final q = _search.toLowerCase();
                  available = available
                      .where((a) =>
                          (a.nombre?.toLowerCase().contains(q) ?? false) ||
                          (a.numeroArete?.toLowerCase().contains(q) ??
                              false))
                      .toList();
                }

                if (available.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off_rounded,
                            size: 36, color: AppColors.textDisabled),
                        const SizedBox(height: AppSpacing.s8),
                        Text(
                          _search.isNotEmpty
                              ? 'Sin resultados'
                              : 'Todos los animales ya estan asignados',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: available.length,
                  itemBuilder: (_, index) {
                    final animal = available[index];
                    final isSelected = _selected.contains(animal.id);
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          if (isSelected) {
                            _selected.remove(animal.id);
                          } else {
                            _selected.add(animal.id);
                          }
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.accent.withValues(alpha: 0.06)
                              : AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.accent.withValues(alpha: 0.3)
                                : AppColors.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration:
                                  const Duration(milliseconds: 150),
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.accent
                                    : Colors.transparent,
                                borderRadius:
                                    BorderRadius.circular(6),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.accent
                                      : AppColors.border,
                                  width: 2,
                                ),
                              ),
                              child: isSelected
                                  ? const Icon(Icons.check_rounded,
                                      size: 14, color: Colors.white)
                                  : null,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    animal.displayTitle(),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow:
                                        TextOverflow.ellipsis,
                                  ),
                                  if (animal.displaySubtitle !=
                                      null)
                                    Text(
                                      animal.displaySubtitle!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color:
                                            AppColors.textTertiary,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              animal.tipoLegible,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Save button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            decoration: const BoxDecoration(
              border: Border(
                  top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _selected.isEmpty || _saving
                      ? null
                      : () async {
                          setState(() => _saving = true);
                          final repository = ref.read(lotesRepositoryProvider);
                          await repository.assignAnimalsToLote(
                              _selected.toList(), widget.loteId);
                          if (context.mounted) {
                            Navigator.pop(context);
                            SnackbarUtils.showSuccess(context,
                                '${_selected.length} animal${_selected.length == 1 ? '' : 'es'} agregado${_selected.length == 1 ? '' : 's'}');
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.border,
                    disabledForegroundColor: AppColors.textMuted,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppRadius.md),
                    ),
                    elevation: 0,
                  ),
                  child: _saving
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: Semantics(
                            label: 'Cargando',
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                        )
                      : Text(
                          _selected.isEmpty
                              ? 'Selecciona animales'
                              : 'Agregar ${_selected.length} animal${_selected.length == 1 ? '' : 'es'}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
