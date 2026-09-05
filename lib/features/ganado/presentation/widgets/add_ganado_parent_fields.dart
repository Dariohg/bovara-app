import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/ganado_extensions.dart';
import '../providers/add_ganado_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Sección de Genealogía: selección de madre, padre y padre externo
// ─────────────────────────────────────────────────────────────────────────────

class AddGanadoParentFields extends StatelessWidget {
  final AddGanadoState state;
  final AddGanadoNotifier notifier;
  final TextEditingController padreNombreCtrl;
  final GanadoData? madrePreseleccionada;

  const AddGanadoParentFields({
    super.key,
    required this.state,
    required this.notifier,
    required this.padreNombreCtrl,
    this.madrePreseleccionada,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('Genealogía'),
        _FormGroup(
          child: Column(
            children: [
              _AnimalPickerField(
                label: 'Madre',
                icon: Icons.female_rounded,
                selected: state.madreSeleccionada,
                placeholder: 'Sin madre seleccionada',
                onTap: () async {
                  // Incluir madre preseleccionada si no está en la lista
                  final lista = [
                    if (madrePreseleccionada != null &&
                        !state.vacasDisponibles.any(
                          (v) => v.id == madrePreseleccionada!.id,
                        ))
                      madrePreseleccionada!,
                    ...state.vacasDisponibles,
                  ];
                  final result = await _showAnimalPicker(
                    context,
                    title: 'Seleccionar Madre',
                    animals: lista,
                    selected: state.madreSeleccionada,
                  );
                  if (result != null) notifier.selectMadre(result.animal);
                },
              ),
              const SizedBox(height: AppSpacing.s12),
              _AnimalPickerField(
                label: 'Padre',
                icon: Icons.male_rounded,
                selected: state.padreSeleccionado,
                placeholder: 'Sin padre seleccionado',
                onTap: () async {
                  final result = await _showAnimalPicker(
                    context,
                    title: 'Seleccionar Padre',
                    animals: state.torosDisponibles,
                    selected: state.padreSeleccionado,
                  );
                  if (result != null) notifier.selectPadre(result.animal);
                },
              ),
              const SizedBox(height: AppSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 1,
                      color: AppColors.border,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'o padre externo',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: AppColors.border,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: padreNombreCtrl,
                onChanged: notifier.updatePadreNombreExterno,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
                decoration: _field(
                  'Nombre padre externo / IA',
                  hint: 'Ej. Semental 504 o Inseminación',
                  icon: Icons.edit_note_rounded,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers de InputDecoration
// ─────────────────────────────────────────────────────────────────────────────

InputDecoration _field(
  String label, {
  String? hint,
  IconData? icon,
  String? error,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    errorText: error,
    prefixIcon: icon != null
        ? Icon(icon, size: 20, color: AppColors.textMuted)
        : null,
    labelStyle: const TextStyle(color: AppColors.textTertiary, fontSize: 14),
    hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
    filled: true,
    fillColor: Colors.white,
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
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    counterText: '',
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Componentes internos
// ─────────────────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String title;
  const _SectionLabel(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: -0.2,
        ),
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animal picker — resultado del sheet
// ─────────────────────────────────────────────────────────────────────────────

class _PickerResult {
  final GanadoData? animal; // null = "Sin selección" elegido
  const _PickerResult(this.animal);
}

Future<_PickerResult?> _showAnimalPicker(
  BuildContext context, {
  required String title,
  required List<GanadoData> animals,
  GanadoData? selected,
}) {
  return showModalBottomSheet<_PickerResult>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) =>
        _AnimalPickerSheet(title: title, animals: animals, selected: selected),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Trigger field — mismo lenguaje visual que los demás inputs
// ─────────────────────────────────────────────────────────────────────────────

class _AnimalPickerField extends StatelessWidget {
  final String label;
  final IconData icon;
  final GanadoData? selected;
  final String placeholder;
  final VoidCallback onTap;

  const _AnimalPickerField({
    required this.label,
    required this.icon,
    required this.selected,
    required this.placeholder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasSelection = selected != null;
    final displayName = hasSelection
        ? '${selected!.nombre ?? 'Sin nombre'} · ${selected!.areteConHash}'
        : placeholder;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: hasSelection
                ? AppColors.accent
                : AppColors.border,
            width: hasSelection ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: hasSelection
                  ? AppColors.accent
                  : AppColors.textMuted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: hasSelection
                          ? AppColors.accent
                          : AppColors.textTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    displayName,
                    style: TextStyle(
                      fontSize: 14,
                      color: hasSelection
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                      fontWeight: hasSelection
                          ? FontWeight.w500
                          : FontWeight.w400,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: hasSelection
                  ? AppColors.accent
                  : AppColors.textDisabled,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bottom sheet con búsqueda
// ─────────────────────────────────────────────────────────────────────────────

class _AnimalPickerSheet extends StatefulWidget {
  final String title;
  final List<GanadoData> animals;
  final GanadoData? selected;

  const _AnimalPickerSheet({
    required this.title,
    required this.animals,
    this.selected,
  });

  @override
  State<_AnimalPickerSheet> createState() => _AnimalPickerSheetState();
}

class _AnimalPickerSheetState extends State<_AnimalPickerSheet> {
  late List<GanadoData> _filtered;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filtered = widget.animals;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    final q = query.toLowerCase().trim();
    setState(() {
      _filtered = q.isEmpty
          ? widget.animals
          : widget.animals.where((a) {
              final name = (a.nombre ?? '').toLowerCase();
              final arete = (a.numeroArete ?? '').toLowerCase();
              return name.contains(q) || arete.contains(q);
            }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          const SizedBox(height: AppSpacing.s12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),

          // Título + cierre
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSub,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Búsqueda
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _searchCtrl,
                onChanged: _onSearch,
                style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Buscar por nombre o arete…',
                  hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 14),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.textMuted,
                    size: 18,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 13,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),

          // Lista
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.45,
            ),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              children: [
                // Opción "Sin selección"
                _SheetItem(
                  icon: Icons.block_rounded,
                  iconColor: AppColors.textMuted,
                  name: 'Sin selección',
                  subtitle: 'Quitar el registro actual',
                  isSelected: widget.selected == null,
                  onTap: () =>
                      Navigator.of(context).pop(const _PickerResult(null)),
                ),
                const SizedBox(height: AppSpacing.s4),

                if (_filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Sin resultados',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                else
                  ...List.generate(_filtered.length, (i) {
                    final animal = _filtered[i];
                    final isSelected = widget.selected?.id == animal.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: _SheetItem(
                        icon: animal.sexo == 'macho'
                            ? Icons.male_rounded
                            : Icons.female_rounded,
                        iconColor: animal.sexo == 'macho'
                            ? AppColors.tipoToro
                            : AppColors.tipoVaca,
                        name: animal.nombre ?? 'Sin nombre',
                        subtitle: animal.areteConHash,
                        isSelected: isSelected,
                        onTap: () =>
                            Navigator.of(context).pop(_PickerResult(animal)),
                      ),
                    );
                  }),

                const SizedBox(height: AppSpacing.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Item dentro del sheet
// ─────────────────────────────────────────────────────────────────────────────

class _SheetItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String name;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _SheetItem({
    required this.icon,
    required this.iconColor,
    required this.name,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accent.withValues(alpha: 0.06)
              : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected
                ? AppColors.accent.withValues(alpha: 0.35)
                : AppColors.border,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                size: 20,
                color: AppColors.accent,
              )
            else
              const Icon(
                Icons.radio_button_unchecked,
                size: 20,
                color: AppColors.border,
              ),
          ],
        ),
      ),
    );
  }
}
