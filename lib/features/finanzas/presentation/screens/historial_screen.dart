import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../domain/finanzas_constants.dart';
import '../providers/finanzas_providers.dart';

class HistorialScreen extends ConsumerWidget {
  const HistorialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtro = ref.watch(finanzasFiltroHistorialProvider);
    final items = ref.watch(finanzasHistorialFiltradoProvider);
    final movAsync = ref.watch(finanzasMovimientosProvider);
    final ventasAsync = ref.watch(finanzasVentasProvider);

    final isLoading = movAsync.isLoading || ventasAsync.isLoading;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Historial Financiero',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        leading: IconButton(
          tooltip: 'Regresar',
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: Column(
        children: [
          // ── Filter chips ──────────────────────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Row(
              children: [
                _FilterChip(
                  label: 'Todos',
                  isSelected: filtro == 'todos',
                  onTap: () => ref
                      .read(finanzasFiltroHistorialProvider.notifier)
                      .state = 'todos',
                ),
                const SizedBox(width: AppSpacing.s8),
                _FilterChip(
                  label: 'Ingresos',
                  isSelected: filtro == 'ingresos',
                  color: AppColors.accent,
                  onTap: () => ref
                      .read(finanzasFiltroHistorialProvider.notifier)
                      .state = 'ingresos',
                ),
                const SizedBox(width: AppSpacing.s8),
                _FilterChip(
                  label: 'Gastos',
                  isSelected: filtro == 'gastos',
                  color: AppColors.danger,
                  onTap: () => ref
                      .read(finanzasFiltroHistorialProvider.notifier)
                      .state = 'gastos',
                ),
              ],
            ),
          ),

          // ── Period selector (for context) ─────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: const _PeriodoRow(),
          ),

          // ── List ──────────────────────────────────────────────────────
          Expanded(
            child: isLoading
                ? Center(child: Semantics(label: 'Cargando', child: CircularProgressIndicator()))
                : items.isEmpty
                    ? _buildEmpty()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s8),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return _HistorialTile(
                            item: item,
                            onTap: item.esVenta
                                ? null
                                : () => _editMovimiento(context, ref, item),
                            onDelete: item.esVenta
                                ? null
                                : () => _confirmDelete(context, ref, item),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          context.push(Routes.finanzasAgregar);
        },
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
        elevation: 0,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppRadius.xxl),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: AppColors.accent,
              size: 30,
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          const Text(
            'Sin movimientos',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          const Text(
            'No hay movimientos registrados en este periodo',
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _editMovimiento(
    BuildContext context,
    WidgetRef ref,
    FinanzasHistorialItem item,
  ) async {
    final repo = ref.read(finanzasRepositoryProvider);
    final mov = await repo.getById(item.id);
    if (mov != null && context.mounted) {
      context.push(Routes.finanzasAgregar, extra: mov);
    }
  }

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    FinanzasHistorialItem item,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar movimiento'),
        content: const Text(
          'Esta accion no se puede deshacer. ¿Deseas eliminar este movimiento?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final repo = ref.read(finanzasRepositoryProvider);
                await repo.deleteMovimiento(item.id);
                if (context.mounted) {
                  SnackbarUtils.showSuccess(context, 'Movimiento eliminado');
                }
              } catch (e) {
                if (context.mounted) {
                  SnackbarUtils.showError(context, 'Error al eliminar: $e');
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Periodo row (mirrors dashboard selector, but inline)
// ─────────────────────────────────────────────────────────────────────────────

class _PeriodoRow extends ConsumerWidget {
  const _PeriodoRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(finanzasPeriodoProvider);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: FinanzasPeriodo.values.map((p) {
          final isSelected = p == selected;
          final label = switch (p) {
            FinanzasPeriodo.mes => 'Mes',
            FinanzasPeriodo.trimestre => 'Trimestre',
            FinanzasPeriodo.anio => 'Anio',
            FinanzasPeriodo.todo => 'Todo',
          };
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                ref.read(finanzasPeriodoProvider.notifier).state = p;
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.accent.withValues(alpha: 0.1)
                      : AppColors.bg,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                    color: isSelected ? AppColors.accent : AppColors.border,
                  ),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppColors.accent
                        : AppColors.textTertiary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Filter chip
// ─────────────────────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppColors.accent;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? chipColor : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? chipColor : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Historial tile (with swipe-to-delete)
// ─────────────────────────────────────────────────────────────────────────────

class _HistorialTile extends StatelessWidget {
  final FinanzasHistorialItem item;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const _HistorialTile({
    required this.item,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIngreso = item.tipo == 'ingreso';
    final color = isIngreso ? AppColors.accent : AppColors.danger;
    final sign = isIngreso ? '+' : '-';
    final icon = iconoCategoria(item.categoria);
    final catColor = colorCategoria(item.categoria);
    final dateStr = DateFormat('dd/MM/yyyy', 'es_MX').format(item.fecha);

    Widget tile = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: catColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, size: 20, color: catColor),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.descripcion,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      nombreCategoria(item.categoria),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.circle,
                      size: 3,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      dateStr,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                    if (item.esVenta) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Venta',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Text(
            '$sign${currencyFull.format(item.monto)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      tile = GestureDetector(
        onTap: onTap,
        child: tile,
      );
    }

    // Swipe to delete (only for manual movimientos)
    if (onDelete != null) {
      return Dismissible(
        key: ValueKey('mov_${item.id}_${item.esVenta}'),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) async {
          onDelete!();
          return false; // Dialog handles actual deletion
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: AppColors.danger.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: const Icon(
            Icons.delete_outline_rounded,
            color: AppColors.danger,
            size: 24,
          ),
        ),
        child: tile,
      );
    }

    return tile;
  }
}
