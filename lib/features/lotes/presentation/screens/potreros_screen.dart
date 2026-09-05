import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../providers/lotes_providers.dart';

class PotrerosScreen extends ConsumerWidget {
  const PotrerosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final potrerosAsync = ref.watch(allPotrerosProvider);
    final lotesAsync = ref.watch(allLotesProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Potreros',
          style: TextStyle(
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: potrerosAsync.when(
        loading: () => const SkeletonList(count: 5),
        error: (err, _) => ErrorRetryWidget(
          message: 'No se pudieron cargar los potreros.',
          onRetry: () => ref.invalidate(allPotrerosProvider),
        ),
        data: (potreros) {
          // Build a map: potreroId -> number of lotes assigned
          final allLotes = lotesAsync.valueOrNull ?? [];
          final lotesPerPotrero = <int, int>{};
          for (final lote in allLotes) {
            if (lote.potreroId != null) {
              lotesPerPotrero[lote.potreroId!] =
                  (lotesPerPotrero[lote.potreroId!] ?? 0) + 1;
            }
          }

          if (potreros.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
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
                        Icons.fence_rounded,
                        color: AppColors.accent,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    const Text(
                      'Sin potreros creados',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Agrega potreros para organizar tus lotes en el rancho.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding:
                const EdgeInsets.only(top: 12, bottom: 100, left: 16, right: 16),
            itemCount: potreros.length,
            itemBuilder: (context, index) {
              final potrero = potreros[index];
              final lotesCount = lotesPerPotrero[potrero.id] ?? 0;

              return _PotreroCard(
                potrero: potrero,
                lotesCount: lotesCount,
                onTap: () {
                  HapticFeedback.lightImpact();
                  _showPotreroSheet(context, ref, potrero: potrero);
                },
                onDelete: () => _confirmDelete(context, ref, potrero),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          _showPotreroSheet(context, ref);
        },
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
        elevation: 0,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showPotreroSheet(BuildContext context, WidgetRef ref,
      {Potrero? potrero}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddEditPotreroSheet(potrero: potrero),
    );
  }

  void _confirmDelete(
      BuildContext context, WidgetRef ref, Potrero potrero) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xxl)),
        backgroundColor: Colors.white,
        title: const Text(
          'Eliminar potrero',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        content: Text(
          'Se eliminara "${potrero.nombre}". Los lotes asignados quedaran sin potrero.',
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
              await repository.deletePotrero(potrero.id);
              if (context.mounted) {
                SnackbarUtils.showSuccess(context, 'Potrero eliminado');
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
}

// ─────────────────────────────────────────────────────────────────────────────
// Potrero card
// ─────────────────────────────────────────────────────────────────────────────

class _PotreroCard extends StatelessWidget {
  final Potrero potrero;
  final int lotesCount;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PotreroCard({
    required this.potrero,
    required this.lotesCount,
    required this.onTap,
    required this.onDelete,
  });

  String _tipoLabel(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'potrero':
        return 'Potrero';
      case 'corral':
        return 'Corral';
      case 'establo':
        return 'Establo';
      default:
        return tipo;
    }
  }

  Color _tipoColor(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'potrero':
        return AppColors.accent;
      case 'corral':
        return AppColors.saludVitamina;
      case 'establo':
        return AppColors.info;
      default:
        return AppColors.textTertiary;
    }
  }

  IconData _tipoIcon(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'potrero':
        return Icons.grass_rounded;
      case 'corral':
        return Icons.fence_rounded;
      case 'establo':
        return Icons.home_rounded;
      default:
        return Icons.place_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tipoColor = _tipoColor(potrero.tipo);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tipoColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(
                _tipoIcon(potrero.tipo),
                size: 20,
                color: tipoColor,
              ),
            ),
            const SizedBox(width: AppSpacing.s12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          potrero.nombre,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.2,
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
                          _tipoLabel(potrero.tipo),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: tipoColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Row(
                    children: [
                      if (potrero.superficie != null) ...[
                        const Icon(Icons.square_foot_rounded,
                            size: 13, color: AppColors.textMuted),
                        const SizedBox(width: 3),
                        Text(
                          '${potrero.superficie} ha',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                      ],
                      if (potrero.capacidad != null) ...[
                        const Icon(Icons.pets_rounded,
                            size: 13, color: AppColors.textMuted),
                        const SizedBox(width: 3),
                        Text(
                          'Cap. ${potrero.capacidad}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                      ],
                      const Icon(Icons.inventory_2_outlined,
                          size: 13, color: AppColors.textMuted),
                      const SizedBox(width: 3),
                      Text(
                        '$lotesCount lote${lotesCount == 1 ? '' : 's'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Delete button
            IconButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                onDelete();
              },
              icon: const Icon(Icons.delete_outline_rounded,
                  size: 20, color: AppColors.textMuted),
              tooltip: 'Eliminar',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                  minWidth: 36, minHeight: 36),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Add/Edit Potrero bottom sheet
// ─────────────────────────────────────────────────────────────────────────────

class _AddEditPotreroSheet extends ConsumerStatefulWidget {
  final Potrero? potrero;
  const _AddEditPotreroSheet({this.potrero});

  @override
  ConsumerState<_AddEditPotreroSheet> createState() =>
      _AddEditPotreroSheetState();
}

class _AddEditPotreroSheetState extends ConsumerState<_AddEditPotreroSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _superficieCtrl;
  late final TextEditingController _capacidadCtrl;
  late final TextEditingController _notasCtrl;

  String _tipo = 'potrero';
  bool _saving = false;

  bool get _isEditing => widget.potrero != null;

  static const _tipoOptions = [
    ('potrero', 'Potrero', Icons.grass_rounded),
    ('corral', 'Corral', Icons.fence_rounded),
    ('establo', 'Establo', Icons.home_rounded),
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.potrero;
    _nombreCtrl = TextEditingController(text: p?.nombre ?? '');
    _superficieCtrl = TextEditingController(
      text: p?.superficie?.toString() ?? '',
    );
    _capacidadCtrl = TextEditingController(
      text: p?.capacidad?.toString() ?? '',
    );
    _notasCtrl = TextEditingController(text: p?.notas ?? '');
    if (p != null) _tipo = p.tipo;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _superficieCtrl.dispose();
    _capacidadCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final repository = ref.read(lotesRepositoryProvider);
      final nombre = _nombreCtrl.text.trim();
      final superficie = double.tryParse(_superficieCtrl.text.trim());
      final capacidad = int.tryParse(_capacidadCtrl.text.trim());
      final notas = _notasCtrl.text.trim();

      if (_isEditing) {
        await repository.updatePotrero(PotrerosCompanion(
          id: drift.Value(widget.potrero!.id),
          nombre: drift.Value(nombre),
          tipo: drift.Value(_tipo),
          superficie: drift.Value(superficie),
          capacidad: drift.Value(capacidad),
          notas: drift.Value(notas.isEmpty ? null : notas),
          croquisX: drift.Value(widget.potrero!.croquisX),
          croquisY: drift.Value(widget.potrero!.croquisY),
          croquisW: drift.Value(widget.potrero!.croquisW),
          croquisH: drift.Value(widget.potrero!.croquisH),
          croquisColor: drift.Value(widget.potrero!.croquisColor),
          fechaCreacion: drift.Value(widget.potrero!.fechaCreacion),
        ));
      } else {
        await repository.insertPotrero(PotrerosCompanion(
          nombre: drift.Value(nombre),
          tipo: drift.Value(_tipo),
          superficie: drift.Value(superficie),
          capacidad: drift.Value(capacidad),
          notas: drift.Value(notas.isEmpty ? null : notas),
        ));
      }

      if (mounted) {
        Navigator.pop(context);
        SnackbarUtils.showSuccess(
          context,
          _isEditing ? 'Potrero actualizado' : 'Potrero creado',
        );
      }
    } catch (e) {
      if (mounted) {
        SnackbarUtils.showError(context, 'Error al guardar');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.only(bottom: bottomPadding),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s20),

              // Title
              Text(
                _isEditing ? 'Editar Potrero' : 'Nuevo Potrero',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: AppSpacing.s20),

              // Nombre
              TextFormField(
                controller: _nombreCtrl,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(
                    fontSize: 15, color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'Ej: Potrero norte',
                  hintStyle:
                      TextStyle(color: AppColors.textMuted, fontSize: 14),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: AppSpacing.s16),

              // Tipo
              const Text(
                'Tipo',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textTertiary,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Row(
                children: _tipoOptions.map((opt) {
                  final (value, label, icon) = opt;
                  final isSelected = _tipo == value;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                          right: opt != _tipoOptions.last ? 8 : 0),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _tipo = value);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.accent.withValues(alpha: 0.1)
                                : AppColors.surface,
                            borderRadius:
                                BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.accent
                                  : AppColors.border,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(icon,
                                  size: 20,
                                  color: isSelected
                                      ? AppColors.accent
                                      : AppColors.textMuted),
                              const SizedBox(height: AppSpacing.s4),
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.accent
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.s16),

              // Superficie & Capacidad
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _superficieCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(
                          fontSize: 15, color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        labelText: 'Superficie (ha)',
                        hintText: 'Ej: 5.5',
                        hintStyle: TextStyle(
                            color: AppColors.textMuted, fontSize: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: TextFormField(
                      controller: _capacidadCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly
                      ],
                      style: const TextStyle(
                          fontSize: 15, color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        labelText: 'Capacidad',
                        hintText: 'Ej: 50',
                        hintStyle: TextStyle(
                            color: AppColors.textMuted, fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s16),

              // Notas
              TextFormField(
                controller: _notasCtrl,
                maxLines: 3,
                minLines: 1,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(
                    fontSize: 14, color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Notas (opcional)',
                  hintText: 'Observaciones...',
                  hintStyle:
                      TextStyle(color: AppColors.textMuted, fontSize: 14),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppSpacing.s24),

              // Save
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saving ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.border,
                    disabledForegroundColor: AppColors.textMuted,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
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
                          _isEditing ? 'Guardar cambios' : 'Crear potrero',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        ),
      ),
    );
  }
}
