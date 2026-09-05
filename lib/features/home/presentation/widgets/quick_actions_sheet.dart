import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../bitacora/presentation/providers/bitacora_provider.dart';
import '../providers/home_providers.dart';

// ---------------------------------------------------------------------------
// Show quick-actions bottom sheet (entry point called from the FAB)
// ---------------------------------------------------------------------------

void showQuickActionsSheet(BuildContext context, WidgetRef ref) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            height: 4,
            width: 36,
            decoration: BoxDecoration(
              color: AppColors.textDisabled,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'Accion Rapida',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          // Options
          _QuickActionTile(
            icon: Icons.add_rounded,
            color: AppColors.accent,
            label: 'Agregar Animal',
            onTap: () {
              Navigator.pop(ctx);
              context.push(Routes.addGanado);
            },
          ),
          _QuickActionTile(
            icon: Icons.scale_rounded,
            color: const Color(0xFF795548),
            label: 'Registrar Peso',
            subtitle: 'Buscar animal y registrar peso rapido',
            onTap: () {
              Navigator.pop(ctx);
              _showQuickPesoSheet(context, ref);
            },
          ),
          _QuickActionTile(
            icon: Icons.vaccines_rounded,
            color: AppColors.tipoVaca,
            label: 'Registrar Vacuna',
            subtitle: 'Buscar animal y agregar evento sanitario',
            onTap: () {
              Navigator.pop(ctx);
              _showAnimalPickerThen(context, ref, (ganadoId) {
                context.push(Routes.buildAddHealthEvent(ganadoId));
              });
            },
          ),
          _QuickActionTile(
            icon: Icons.favorite_rounded,
            color: const Color(0xFFEC4899),
            label: 'Evento Reproductivo',
            subtitle: 'Buscar animal y registrar evento',
            onTap: () {
              Navigator.pop(ctx);
              _showAnimalPickerThen(context, ref, (ganadoId) {
                context.push(Routes.buildAddReproduccion(ganadoId));
              });
            },
          ),
          _QuickActionTile(
            icon: Icons.note_add_rounded,
            color: AppColors.saludVitamina,
            label: 'Nota Rapida',
            subtitle: 'Agregar entrada a la bitacora',
            onTap: () {
              Navigator.pop(ctx);
              _showQuickNotaSheet(context, ref);
            },
          ),
          const SizedBox(height: AppSpacing.s8),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// _QuickActionTile — matches _SheetTile from detail_options_modal.dart
// ---------------------------------------------------------------------------

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textDisabled,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Quick Peso — inline weight registration with animal search
// ---------------------------------------------------------------------------

void _showQuickPesoSheet(BuildContext context, WidgetRef ref) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: _QuickPesoContent(parentContext: context),
    ),
  );
}

class _QuickPesoContent extends ConsumerStatefulWidget {
  final BuildContext parentContext;
  const _QuickPesoContent({required this.parentContext});

  @override
  ConsumerState<_QuickPesoContent> createState() => _QuickPesoContentState();
}

class _QuickPesoContentState extends ConsumerState<_QuickPesoContent> {
  final _searchCtrl = TextEditingController();
  final _pesoCtrl = TextEditingController();
  GanadoData? _selectedAnimal;
  String _searchQuery = '';
  bool _isSaving = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _pesoCtrl.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _selectedAnimal != null &&
      _pesoCtrl.text.isNotEmpty &&
      (double.tryParse(_pesoCtrl.text) ?? 0) > 0;

  Future<void> _save() async {
    if (!_isValid || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(ganadoRepositoryProvider).agregarPesaje(
            ganadoId: _selectedAnimal!.id,
            peso: double.parse(_pesoCtrl.text),
            fecha: DateTime.now(),
          );
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);
      if (widget.parentContext.mounted) {
        SnackbarUtils.showSuccess(widget.parentContext, 'Peso registrado');
      }
    } catch (e) {
      if (mounted) {
        SnackbarUtils.showError(context, 'Error al registrar peso');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final allAnimals = ref.watch(allGanadoProvider).value ?? [];
    final query = _searchQuery.toLowerCase();
    final filtered = query.length < 2
        ? <GanadoData>[]
        : allAnimals
            .where((g) =>
                g.estado == 'activo' &&
                '${g.nombre ?? ''} ${g.numeroArete ?? ''}'
                    .toLowerCase()
                    .contains(query))
            .take(5)
            .toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              height: 4,
              width: 36,
              decoration: BoxDecoration(
                color: AppColors.textDisabled,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Title
            const Text(
              'Registrar Peso',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),

            // Animal search or selected chip
            if (_selectedAnimal == null) ...[
              TextField(
                controller: _searchCtrl,
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: 'Buscar animal por nombre o arete...',
                  hintStyle:
                      const TextStyle(color: AppColors.textMuted, fontSize: 14),
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.textMuted, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide:
                        const BorderSide(color: AppColors.accent, width: 1.5),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              if (filtered.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s8),
                ...filtered.map((animal) => InkWell(
                      onTap: () {
                        setState(() {
                          _selectedAnimal = animal;
                          _searchQuery = '';
                          _searchCtrl.clear();
                        });
                      },
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 10),
                        child: Row(
                          children: [
                            const Icon(Icons.pets_rounded,
                                size: 18, color: AppColors.textMuted),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${animal.nombre ?? 'Sin nombre'} — ${animal.numeroArete ?? 'Sin arete'}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              animal.tipo,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
              ],
            ] else ...[
              // Selected animal chip
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.pets_rounded,
                        size: 18, color: AppColors.accent),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: Text(
                        '${_selectedAnimal!.nombre ?? 'Sin nombre'} — ${_selectedAnimal!.numeroArete ?? 'Sin arete'}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _selectedAnimal = null),
                      child: const Icon(Icons.close_rounded,
                          size: 18, color: AppColors.accent),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.s16),

            // Peso input
            TextField(
              controller: _pesoCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: '0',
                hintStyle: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDisabled,
                ),
                suffixText: 'kg',
                suffixStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textTertiary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide:
                      const BorderSide(color: AppColors.accent, width: 1.5),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              ),
            ),

            const SizedBox(height: AppSpacing.s20),

            // Save button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isValid && !_isSaving ? _save : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      AppColors.accent.withValues(alpha: 0.3),
                  disabledForegroundColor: Colors.white70,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  elevation: 0,
                ),
                child: _isSaving
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: Semantics(
                          label: 'Cargando',
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Guardar',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Animal Picker — search & select an animal, then call onSelected(id)
// ---------------------------------------------------------------------------

void _showAnimalPickerThen(
    BuildContext context, WidgetRef ref, void Function(int ganadoId) onSelected) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: _AnimalPickerContent(
        onSelected: (ganadoId) {
          Navigator.pop(ctx);
          onSelected(ganadoId);
        },
      ),
    ),
  );
}

class _AnimalPickerContent extends ConsumerStatefulWidget {
  final void Function(int ganadoId) onSelected;
  const _AnimalPickerContent({required this.onSelected});

  @override
  ConsumerState<_AnimalPickerContent> createState() =>
      _AnimalPickerContentState();
}

class _AnimalPickerContentState extends ConsumerState<_AnimalPickerContent> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allAnimals = ref.watch(allGanadoProvider).value ?? [];
    final query = _searchQuery.toLowerCase();
    final filtered = query.length < 2
        ? <GanadoData>[]
        : allAnimals
            .where((g) =>
                g.estado == 'activo' &&
                '${g.nombre ?? ''} ${g.numeroArete ?? ''}'
                    .toLowerCase()
                    .contains(query))
            .take(8)
            .toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              height: 4,
              width: 36,
              decoration: BoxDecoration(
                color: AppColors.textDisabled,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Title
            const Text(
              'Seleccionar Animal',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),

            // Search field
            TextField(
              controller: _searchCtrl,
              autofocus: true,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o arete...',
                hintStyle:
                    const TextStyle(color: AppColors.textMuted, fontSize: 14),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.textMuted, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide:
                      const BorderSide(color: AppColors.accent, width: 1.5),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),

            if (filtered.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s8),
              ...filtered.map((animal) => InkWell(
                    onTap: () => widget.onSelected(animal.id),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 10),
                      child: Row(
                        children: [
                          const Icon(Icons.pets_rounded,
                              size: 18, color: AppColors.textMuted),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  animal.nombre ?? 'Sin nombre',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if (animal.numeroArete != null)
                                  Text(
                                    animal.numeroArete!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            animal.tipo,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
            ] else if (_searchQuery.length >= 2) ...[
              const SizedBox(height: AppSpacing.s24),
              const Center(
                child: Text(
                  'Sin resultados',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
            ],

            const SizedBox(height: AppSpacing.s8),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Quick Nota — inline bitacora note entry
// ---------------------------------------------------------------------------

void _showQuickNotaSheet(BuildContext context, WidgetRef ref) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: _QuickNotaContent(parentContext: context),
    ),
  );
}

class _QuickNotaContent extends ConsumerStatefulWidget {
  final BuildContext parentContext;
  const _QuickNotaContent({required this.parentContext});

  @override
  ConsumerState<_QuickNotaContent> createState() => _QuickNotaContentState();
}

class _QuickNotaContentState extends ConsumerState<_QuickNotaContent> {
  final _tituloCtrl = TextEditingController();
  final _contenidoCtrl = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _contenidoCtrl.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _tituloCtrl.text.trim().isNotEmpty &&
      _contenidoCtrl.text.trim().isNotEmpty;

  Future<void> _save() async {
    if (!_isValid || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(bitacoraRepoProvider).saveNota(
            BitacoraCompanion(
              titulo: drift.Value(_tituloCtrl.text.trim()),
              contenido: drift.Value(_contenidoCtrl.text.trim()),
              fechaCreacion: drift.Value(DateTime.now()),
            ),
          );
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);
      if (widget.parentContext.mounted) {
        SnackbarUtils.showSuccess(widget.parentContext, 'Nota guardada');
      }
    } catch (e) {
      if (mounted) {
        SnackbarUtils.showError(context, 'Error al guardar nota');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              height: 4,
              width: 36,
              decoration: BoxDecoration(
                color: AppColors.textDisabled,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Title
            const Text(
              'Nota Rapida',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),

            // Titulo field
            TextField(
              controller: _tituloCtrl,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Titulo',
                labelStyle:
                    const TextStyle(color: AppColors.textTertiary, fontSize: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide:
                      const BorderSide(color: AppColors.accent, width: 1.5),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),

            const SizedBox(height: AppSpacing.s12),

            // Contenido field
            TextField(
              controller: _contenidoCtrl,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 4,
              minLines: 3,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Contenido',
                alignLabelWithHint: true,
                labelStyle:
                    const TextStyle(color: AppColors.textTertiary, fontSize: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide:
                      const BorderSide(color: AppColors.accent, width: 1.5),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),

            const SizedBox(height: AppSpacing.s20),

            // Save button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isValid && !_isSaving ? _save : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      AppColors.accent.withValues(alpha: 0.3),
                  disabledForegroundColor: Colors.white70,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  elevation: 0,
                ),
                child: _isSaving
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: Semantics(
                          label: 'Cargando',
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Guardar',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
