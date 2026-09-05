import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../providers/lotes_providers.dart';

class AddEditLoteScreen extends ConsumerStatefulWidget {
  /// If non-null, we are editing an existing lote loaded by ID.
  final int? loteId;

  const AddEditLoteScreen({super.key, this.loteId});

  @override
  ConsumerState<AddEditLoteScreen> createState() => _AddEditLoteScreenState();
}

class _AddEditLoteScreenState extends ConsumerState<AddEditLoteScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _notasCtrl;

  String _proposito = 'otro';
  String _selectedColor = 'FF4CAF50';
  int? _potreroId;
  bool _saving = false;
  bool _loading = true;
  Lote? _lote;

  bool get _isEditing => _lote != null;

  static const _presetColors = [
    'FF4CAF50', // Green
    'FF2196F3', // Blue
    'FFFF9800', // Orange
    'FFE91E63', // Pink
    'FF9C27B0', // Purple
    'FF00BCD4', // Cyan
    'FFFF5722', // Deep Orange
    'FF795548', // Brown
  ];

  static const _propositoOptions = [
    ('engorda', 'Engorda', Icons.restaurant_rounded),
    ('cria', 'Cria', Icons.child_care_rounded),
    ('ordena', 'Ordena', Icons.water_drop_rounded),
    ('cuarentena', 'Cuarentena', Icons.shield_rounded),
    ('otro', 'Otro', Icons.more_horiz_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController();
    _notasCtrl = TextEditingController();
    _loadLote();
  }

  Future<void> _loadLote() async {
    if (widget.loteId != null) {
      final repository = ref.read(lotesRepositoryProvider);
      final lote = await repository.getLoteById(widget.loteId!);
      if (lote != null && mounted) {
        setState(() {
          _lote = lote;
          _nombreCtrl.text = lote.nombre;
          _notasCtrl.text = lote.notas ?? '';
          _proposito = lote.proposito;
          _selectedColor = lote.color;
          _potreroId = lote.potreroId;
        });
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final repository = ref.read(lotesRepositoryProvider);
      final nombre = _nombreCtrl.text.trim();
      final notas = _notasCtrl.text.trim();

      if (_isEditing) {
        await repository.updateLote(LotesCompanion(
          id: drift.Value(_lote!.id),
          nombre: drift.Value(nombre),
          proposito: drift.Value(_proposito),
          color: drift.Value(_selectedColor),
          potreroId: drift.Value(_potreroId),
          notas: drift.Value(notas.isEmpty ? null : notas),
          fechaCreacion: drift.Value(_lote!.fechaCreacion),
        ));
      } else {
        await repository.insertLote(LotesCompanion(
          nombre: drift.Value(nombre),
          proposito: drift.Value(_proposito),
          color: drift.Value(_selectedColor),
          potreroId: drift.Value(_potreroId),
          notas: drift.Value(notas.isEmpty ? null : notas),
        ));
      }

      if (mounted) {
        context.pop();
        SnackbarUtils.showSuccess(
          context,
          _isEditing ? 'Lote actualizado' : 'Lote creado exitosamente',
        );
      }
    } catch (e) {
      if (mounted) {
        SnackbarUtils.showError(context, 'Error al guardar el lote');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  bool _isDirty() {
    if (_isEditing) {
      return _nombreCtrl.text.trim() != _lote!.nombre ||
          _proposito != _lote!.proposito ||
          _selectedColor != _lote!.color ||
          _potreroId != _lote!.potreroId ||
          _notasCtrl.text.trim() != (_lote!.notas ?? '');
    }
    return _nombreCtrl.text.trim().isNotEmpty ||
        _notasCtrl.text.trim().isNotEmpty ||
        _proposito != 'otro' ||
        _potreroId != null;
  }

  Future<void> _handleClose() async {
    if (!_isDirty()) {
      if (mounted) context.pop();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xxl)),
        backgroundColor: Colors.white,
        title: const Text(
          'Descartar cambios?',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        content: const Text(
          'Los datos ingresados se perderan si sales ahora.',
          style: TextStyle(fontSize: 14, color: AppColors.textTertiary),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            style:
                TextButton.styleFrom(foregroundColor: AppColors.textTertiary),
            child: const Text('Seguir editando',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Descartar',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final potrerosAsync = ref.watch(allPotrerosProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleClose();
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.bg,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(
            _isEditing ? 'Editar Lote' : 'Nuevo Lote',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.close_rounded,
                color: AppColors.textPrimary),
            onPressed: _handleClose,
          ),
          actions: [
            if (_saving)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: Semantics(
                      label: 'Cargando',
                      child: CircularProgressIndicator(
                        color: AppColors.accent,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextButton(
                  onPressed: _nombreCtrl.text.trim().isNotEmpty
                      ? _handleSave
                      : null,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    disabledForegroundColor: AppColors.textDisabled,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text(
                    'Guardar',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ),
          ],
        ),
        body: _loading
          ? Center(child: Semantics(label: 'Cargando', child: CircularProgressIndicator(color: AppColors.accent)))
          : SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Nombre ─────────────────────────────────────────────────
                const _SectionLabel(text: 'Nombre del lote'),
                const SizedBox(height: AppSpacing.s8),
                TextFormField(
                  controller: _nombreCtrl,
                  onChanged: (_) => setState(() {}),
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(
                      fontSize: 15, color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Ej: Lote de engorda 1',
                    hintStyle:
                        TextStyle(color: AppColors.textMuted, fontSize: 14),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                ),
                const SizedBox(height: AppSpacing.s24),

                // ── Proposito ──────────────────────────────────────────────
                const _SectionLabel(text: 'Proposito'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _propositoOptions.map((opt) {
                    final (value, label, icon) = opt;
                    final isSelected = _proposito == value;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _proposito = value);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.accent.withValues(alpha: 0.1)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.accent
                                : AppColors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              icon,
                              size: 16,
                              color: isSelected
                                  ? AppColors.accent
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 13,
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
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.s24),

                // ── Color ──────────────────────────────────────────────────
                const _SectionLabel(text: 'Color identificador'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _presetColors.map((hex) {
                    final color = Color(int.parse(hex, radix: 16));
                    final isSelected = _selectedColor == hex;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedColor = hex);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.textPrimary
                                : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check_rounded,
                                color: Colors.white, size: 20)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.s24),

                // ── Potrero ────────────────────────────────────────────────
                const _SectionLabel(text: 'Potrero (opcional)'),
                const SizedBox(height: AppSpacing.s8),
                potrerosAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) => const Text('Error al cargar potreros'),
                  data: (potreros) {
                    return Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius:
                            BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.border),
                      ),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 14),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int?>(
                          value: _potreroId,
                          isExpanded: true,
                          hint: const Text(
                            'Sin potrero asignado',
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 14),
                          ),
                          icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.textMuted),
                          style: const TextStyle(
                              fontSize: 14, color: AppColors.textPrimary),
                          dropdownColor: Colors.white,
                          borderRadius:
                              BorderRadius.circular(AppRadius.md),
                          items: [
                            const DropdownMenuItem<int?>(
                              child: Text('Sin potrero',
                                  style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 14)),
                            ),
                            ...potreros.map((p) => DropdownMenuItem<int?>(
                                  value: p.id,
                                  child: Text(p.nombre,
                                      style: const TextStyle(
                                          fontSize: 14,
                                          color: AppColors.textPrimary)),
                                )),
                          ],
                          onChanged: (v) => setState(() => _potreroId = v),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.s24),

                // ── Notas ──────────────────────────────────────────────────
                const _SectionLabel(text: 'Notas (opcional)'),
                const SizedBox(height: AppSpacing.s8),
                TextFormField(
                  controller: _notasCtrl,
                  maxLines: 4,
                  minLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Observaciones sobre este lote...',
                    hintStyle:
                        TextStyle(color: AppColors.textMuted, fontSize: 14),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.s32),

                // ── Save button ────────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _nombreCtrl.text.trim().isNotEmpty && !_saving
                        ? _handleSave
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.border,
                      disabledForegroundColor: AppColors.textMuted,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                      ),
                    ),
                    child: _saving
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: Semantics(
                              label: 'Cargando',
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                          )
                        : Text(
                            _isEditing ? 'Guardar cambios' : 'Crear lote',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section label
// ─────────────────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textTertiary,
        letterSpacing: 0.4,
      ),
    );
  }
}
