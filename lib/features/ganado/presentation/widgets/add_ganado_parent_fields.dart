import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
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
              const SizedBox(height: 12),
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
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 1,
                      color: const Color(0xFFE8ECEF),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'o padre externo',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9CA3AF),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: const Color(0xFFE8ECEF),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: padreNombreCtrl,
                onChanged: notifier.updatePadreNombreExterno,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF111827),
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
        ? Icon(icon, size: 20, color: const Color(0xFF9CA3AF))
        : null,
    labelStyle: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
    hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE8ECEF)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE8ECEF)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFB91C1C)),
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
          color: Color(0xFF111827),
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
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8ECEF)),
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
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasSelection
                ? const Color(0xFF2E7D32)
                : const Color(0xFFE8ECEF),
            width: hasSelection ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: hasSelection
                  ? const Color(0xFF2E7D32)
                  : const Color(0xFF9CA3AF),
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
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    displayName,
                    style: TextStyle(
                      fontSize: 14,
                      color: hasSelection
                          ? const Color(0xFF111827)
                          : const Color(0xFF9CA3AF),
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
                  ? const Color(0xFF2E7D32)
                  : const Color(0xFFD1D5DB),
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE8ECEF),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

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
                    color: Color(0xFF111827),
                    letterSpacing: -0.3,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: Color(0xFF6B7280),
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
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE8ECEF)),
              ),
              child: TextField(
                controller: _searchCtrl,
                onChanged: _onSearch,
                style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
                decoration: const InputDecoration(
                  hintText: 'Buscar por nombre o arete…',
                  hintStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: Color(0xFF9CA3AF),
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
          const SizedBox(height: 8),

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
                  iconColor: const Color(0xFF9CA3AF),
                  name: 'Sin selección',
                  subtitle: 'Quitar el registro actual',
                  isSelected: widget.selected == null,
                  onTap: () =>
                      Navigator.of(context).pop(const _PickerResult(null)),
                ),
                const SizedBox(height: 4),

                if (_filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Sin resultados',
                        style: TextStyle(
                          color: Color(0xFF9CA3AF),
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
                            ? const Color(0xFF1565C0)
                            : const Color(0xFF7B1FA2),
                        name: animal.nombre ?? 'Sin nombre',
                        subtitle: animal.areteConHash,
                        isSelected: isSelected,
                        onTap: () =>
                            Navigator.of(context).pop(_PickerResult(animal)),
                      ),
                    );
                  }),

                const SizedBox(height: 8),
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
              ? const Color(0xFF2E7D32).withValues(alpha: 0.06)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF2E7D32).withValues(alpha: 0.35)
                : const Color(0xFFE8ECEF),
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
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                size: 20,
                color: Color(0xFF2E7D32),
              )
            else
              const Icon(
                Icons.radio_button_unchecked,
                size: 20,
                color: Color(0xFFE8ECEF),
              ),
          ],
        ),
      ),
    );
  }
}
