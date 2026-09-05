import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/app_logger.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../domain/finanzas_constants.dart';
import '../providers/finanzas_providers.dart';

class AddMovimientoScreen extends ConsumerStatefulWidget {
  final MovimientosFinanciero? movimiento;

  const AddMovimientoScreen({super.key, this.movimiento});

  @override
  ConsumerState<AddMovimientoScreen> createState() =>
      _AddMovimientoScreenState();
}

class _AddMovimientoScreenState extends ConsumerState<AddMovimientoScreen> {
  final _formKey = GlobalKey<FormState>();

  late String _tipo; // 'ingreso' | 'gasto'
  late String _categoria;
  late DateTime _fecha;
  final _montoCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();
  final _proveedorCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();

  int? _ganadoId;
  String? _ganadoLabel;
  bool _isSaving = false;

  bool get _isEditing => widget.movimiento != null;

  @override
  void initState() {
    super.initState();
    final m = widget.movimiento;
    if (m != null) {
      _tipo = m.tipo;
      _categoria = m.categoria;
      _fecha = m.fecha;
      _montoCtrl.text = m.monto.toStringAsFixed(2);
      _descripcionCtrl.text = m.descripcion;
      _proveedorCtrl.text = m.proveedorComprador ?? '';
      _notasCtrl.text = m.notas ?? '';
      _ganadoId = m.ganadoId;
    } else {
      _tipo = 'gasto';
      _categoria = categoriasGastoKeys.first;
      _fecha = DateTime.now();
    }
  }

  @override
  void dispose() {
    _montoCtrl.dispose();
    _descripcionCtrl.dispose();
    _proveedorCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  List<String> get _categorias =>
      _tipo == 'ingreso' ? categoriasIngresoKeys : categoriasGastoKeys;

  @override
  Widget build(BuildContext context) {
    final isIngreso = _tipo == 'ingreso';

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          _isEditing ? 'Editar Movimiento' : 'Nuevo Movimiento',
          style: const TextStyle(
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
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Tipo toggle ──────────────────────────────────────────
              const _SectionLabel('Tipo de Movimiento'),
              const SizedBox(height: AppSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: _TypeOption(
                      title: 'Ingreso',
                      icon: Icons.trending_up_rounded,
                      isSelected: isIngreso,
                      color: AppColors.accent,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _tipo = 'ingreso';
                          _categoria = categoriasIngresoKeys.first;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: _TypeOption(
                      title: 'Gasto',
                      icon: Icons.trending_down_rounded,
                      isSelected: !isIngreso,
                      color: AppColors.danger,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _tipo = 'gasto';
                          _categoria = categoriasGastoKeys.first;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s24),

              // ── Categoría ────────────────────────────────────────────
              const _SectionLabel('Categoria'),
              const SizedBox(height: AppSpacing.s12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categorias.map((cat) {
                  final selected = _categoria == cat;
                  final catCol = colorCategoria(cat);
                  return ChoiceChip(
                    label: Text(nombreCategoria(cat)),
                    selected: selected,
                    onSelected: (_) {
                      HapticFeedback.lightImpact();
                      setState(() => _categoria = cat);
                    },
                    avatar: Icon(
                      iconoCategoria(cat),
                      size: 16,
                      color: selected ? Colors.white : catCol,
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppColors.textSecondary,
                    ),
                    selectedColor: catCol,
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    side: BorderSide(
                      color: selected ? catCol : AppColors.border,
                    ),
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.s24),

              // ── Monto ────────────────────────────────────────────────
              const _SectionLabel('Monto'),
              const SizedBox(height: AppSpacing.s12),
              _FormGroup(
                child: TextFormField(
                  controller: _montoCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: _fieldDecor(
                    'Monto',
                    prefix: const Padding(
                      padding: EdgeInsets.only(left: 14, right: 4),
                      child: Text(
                        '\$',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  validator: (v) {
                    final n = double.tryParse(v ?? '');
                    if (n == null || n <= 0) return 'Ingresa un monto valido';
                    return null;
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.s24),

              // ── Fecha ────────────────────────────────────────────────
              const _SectionLabel('Fecha'),
              const SizedBox(height: AppSpacing.s12),
              _FormGroup(
                child: InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: InputDecorator(
                    decoration: _fieldDecor(
                      'Fecha',
                      prefix: const Icon(
                        Icons.calendar_today_rounded,
                        size: 18,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('dd/MM/yyyy', 'es_MX').format(_fecha),
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_drop_down_rounded,
                          color: AppColors.textTertiary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s24),

              // ── Descripción ──────────────────────────────────────────
              const _SectionLabel('Descripcion'),
              const SizedBox(height: AppSpacing.s12),
              _FormGroup(
                child: TextFormField(
                  controller: _descripcionCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _fieldDecor('Descripcion del movimiento'),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Ingresa una descripcion';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.s24),

              // ── Animal (opcional) ────────────────────────────────────
              const _SectionLabel('Animal (opcional)'),
              const SizedBox(height: AppSpacing.s12),
              _FormGroup(
                child: InkWell(
                  onTap: _pickAnimal,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: InputDecorator(
                    decoration: _fieldDecor(
                      'Vincular a un animal',
                      prefix: const Icon(
                        Icons.pets_rounded,
                        size: 18,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _ganadoLabel ?? 'Ninguno seleccionado',
                            style: TextStyle(
                              fontSize: 14,
                              color: _ganadoLabel != null
                                  ? AppColors.textPrimary
                                  : AppColors.textMuted,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_ganadoId != null)
                          GestureDetector(
                            onTap: () => setState(() {
                              _ganadoId = null;
                              _ganadoLabel = null;
                            }),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                          )
                        else
                          const Icon(
                            Icons.arrow_drop_down_rounded,
                            color: AppColors.textTertiary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s24),

              // ── Proveedor / Comprador ────────────────────────────────
              _SectionLabel(isIngreso ? 'Comprador (opcional)' : 'Proveedor (opcional)'),
              const SizedBox(height: AppSpacing.s12),
              _FormGroup(
                child: TextFormField(
                  controller: _proveedorCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: _fieldDecor(
                    isIngreso ? 'Nombre del comprador' : 'Nombre del proveedor',
                    prefix: const Icon(
                      Icons.person_outline_rounded,
                      size: 18,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s24),

              // ── Notas ────────────────────────────────────────────────
              const _SectionLabel('Notas (opcional)'),
              const SizedBox(height: AppSpacing.s12),
              _FormGroup(
                child: TextFormField(
                  controller: _notasCtrl,
                  maxLines: 3,
                  maxLength: 500,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _fieldDecor('Notas adicionales').copyWith(counterText: ''),
                ),
              ),
              const SizedBox(height: AppSpacing.s32),

              // ── Botón guardar ────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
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
                      : const Icon(Icons.save_rounded, size: 20),
                  label: Text(
                    _isEditing ? 'Actualizar Movimiento' : 'Guardar Movimiento',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null) setState(() => _fecha = date);
  }

  Future<void> _pickAnimal() async {
    final db = ref.read(appDatabaseProvider);
    final animales = await db.ganadoDao.getAllGanado();

    if (!mounted) return;

    String search = '';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            final filtered = search.isEmpty
                ? animales
                : animales.where((a) {
                    final q = search.toLowerCase();
                    return (a.nombre ?? '').toLowerCase().contains(q) ||
                        (a.numeroArete ?? '').toLowerCase().contains(q);
                  }).toList();

            return DraggableScrollableSheet(
              initialChildSize: 0.6,
              minChildSize: 0.3,
              maxChildSize: 0.85,
              expand: false,
              builder: (_, scrollCtrl) {
                return SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Seleccionar Animal',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              onChanged: (v) => setModal(() => search = v),
                              decoration: InputDecoration(
                                hintText: 'Buscar por nombre o arete...',
                                prefixIcon: const Icon(Icons.search, size: 20),
                                isDense: true,
                                filled: true,
                                fillColor: AppColors.bg,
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
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                  borderSide: const BorderSide(
                                    color: AppColors.accent,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: filtered.isEmpty
                            ? const Center(
                                child: Text(
                                  'Sin resultados',
                                  style: TextStyle(color: AppColors.textMuted),
                                ),
                              )
                            : ListView.separated(
                                controller: scrollCtrl,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1),
                                itemBuilder: (_, i) {
                                  final a = filtered[i];
                                  final name = a.nombre ?? 'Sin nombre';
                                  final arete = a.numeroArete ?? '';
                                  return ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor:
                                          AppColors.accent.withValues(alpha: 0.1),
                                      child: const Icon(
                                        Icons.pets_rounded,
                                        size: 18,
                                        color: AppColors.accent,
                                      ),
                                    ),
                                    title: Text(
                                      name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    subtitle: arete.isNotEmpty
                                        ? Text(
                                            'Arete: $arete',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textTertiary,
                                            ),
                                          )
                                        : null,
                                    contentPadding: EdgeInsets.zero,
                                    onTap: () {
                                      setState(() {
                                        _ganadoId = a.id;
                                        _ganadoLabel = arete.isNotEmpty
                                            ? '$name ($arete)'
                                            : name;
                                      });
                                      Navigator.pop(ctx);
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final repo = ref.read(finanzasRepositoryProvider);
      final monto = double.tryParse(_montoCtrl.text.replaceAll(',', '.'));
      if (monto == null || monto <= 0) return;

      final companion = MovimientosFinancierosCompanion(
        id: _isEditing
            ? drift.Value(widget.movimiento!.id)
            : const drift.Value.absent(),
        tipo: drift.Value(_tipo),
        monto: drift.Value(monto),
        fecha: drift.Value(_fecha),
        categoria: drift.Value(_categoria),
        descripcion: drift.Value(_descripcionCtrl.text.trim()),
        ganadoId: drift.Value(_ganadoId),
        proveedorComprador: drift.Value(
          _proveedorCtrl.text.trim().isEmpty
              ? null
              : _proveedorCtrl.text.trim(),
        ),
        notas: drift.Value(
          _notasCtrl.text.trim().isEmpty ? null : _notasCtrl.text.trim(),
        ),
      );

      if (_isEditing) {
        await repo.updateMovimiento(companion);
      } else {
        await repo.insertMovimiento(companion);
      }

      if (mounted) {
        context.pop();
        SnackbarUtils.showSuccess(
          context,
          _isEditing ? 'Movimiento actualizado' : 'Movimiento registrado',
        );
      }
    } catch (e, st) {
      AppLogger.error(e, st, 'AddMovimiento.guardar');
      if (mounted) {
        SnackbarUtils.showError(context, 'Error al guardar el movimiento');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  InputDecoration _fieldDecor(String label, {Widget? prefix}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.textTertiary, fontSize: 14),
      prefixIcon: prefix,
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
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared private widgets
// ─────────────────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
      ),
    );
  }
}

class _FormGroup extends StatelessWidget {
  final Widget child;
  const _FormGroup({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _TypeOption extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _TypeOption({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? color : AppColors.border,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? color : AppColors.textMuted,
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 14,
                color: isSelected ? color : AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
