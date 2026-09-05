import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/form_validators.dart';
import '../providers/add_ganado_provider.dart';
import 'selection_option.dart';
import 'ear_tag_selector.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Campos básicos del formulario de registro de ganado:
//   Identificación, Sexo, Tipo, Datos adicionales (color, raza, fecha), Apodo
// ─────────────────────────────────────────────────────────────────────────────

class AddGanadoBasicFields extends StatelessWidget {
  final AddGanadoState state;
  final AddGanadoNotifier notifier;
  final TextEditingController razaCtrl;

  const AddGanadoBasicFields({
    super.key,
    required this.state,
    required this.notifier,
    required this.razaCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Identificación ────────────────────────────────────────────────
        const _SectionLabel('Identificación'),
        _FormGroup(
          child: Column(
            children: [
              TextFormField(
                onChanged: notifier.updateNumeroArete,
                keyboardType: TextInputType.number,
                maxLength: 10,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
                decoration: _field(
                  'Número de Arete',
                  hint: 'Ej: 1234567890',
                  icon: Icons.tag_rounded,
                ),
                validator: FormValidators.numeric,
              ),
              const SizedBox(height: AppSpacing.s12),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: state.numeroArete.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: EarTagSelector(
                          hasBoton: state.tieneAreteBoton,
                          hasBandera: state.tieneAreteBandera,
                          onToggleBoton: notifier.toggleAreteBoton,
                          onToggleBandera: notifier.toggleAreteBandera,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s16),

        // ── Sexo ──────────────────────────────────────────────────────────
        const _SectionLabel('Sexo *'),
        _FormGroup(
          child: Column(
            children: [
              Row(
                children: [
                  SelectionOption(
                    title: 'Macho',
                    icon: Icons.male_rounded,
                    isSelected: state.sexo == 'macho',
                    onTap: () => notifier.updateSexo('macho'),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  SelectionOption(
                    title: 'Hembra',
                    icon: Icons.female_rounded,
                    isSelected: state.sexo == 'hembra',
                    onTap: () => notifier.updateSexo('hembra'),
                  ),
                ],
              ),
              if (state.sexoError != null) ...[
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    state.sexoError!,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s16),

        // ── Tipo ──────────────────────────────────────────────────────────
        if (state.sexo.isNotEmpty) ...[
          const _SectionLabel('Tipo *'),
          _FormGroup(
            child: Row(
              children: [
                if (state.sexo == 'macho') ...[
                  SelectionOption(
                    title: 'Toro',
                    isSelected: state.tipo == 'toro',
                    onTap: () => notifier.updateTipo('toro'),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  SelectionOption(
                    title: 'Torito',
                    isSelected: state.tipo == 'torito',
                    onTap: () => notifier.updateTipo('torito'),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  SelectionOption(
                    title: 'Becerro',
                    isSelected: state.tipo == 'becerro',
                    onTap: () => notifier.updateTipo('becerro'),
                  ),
                ] else ...[
                  SelectionOption(
                    title: 'Vaca',
                    isSelected: state.tipo == 'vaca',
                    onTap: () => notifier.updateTipo('vaca'),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  SelectionOption(
                    title: 'Becerra',
                    isSelected: state.tipo == 'becerra',
                    onTap: () => notifier.updateTipo('becerra'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
        ],

        // ── Datos adicionales ─────────────────────────────────────────────
        const _SectionLabel('Datos adicionales'),
        _FormGroup(
          child: Column(
            children: [
              _ColorPicker(
                currentValue: state.color,
                error: state.colorError,
                onChanged: notifier.updateColor,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: razaCtrl,
                onChanged: notifier.updateRaza,
                textCapitalization: TextCapitalization.words,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
                decoration: _field(
                  'Raza (opcional)',
                  hint: 'Ej: Brahman, Charolais, Hereford…',
                  icon: Icons.biotech_rounded,
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    notifier.updateFechaNacimiento(picked);
                  }
                },
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: InputDecorator(
                  decoration: _field(
                    'Fecha de Nacimiento (opcional)',
                    icon: Icons.calendar_month_rounded,
                  ),
                  child: Text(
                    state.fechaNacimiento != null
                        ? DateFormat(
                            'dd/MM/yyyy',
                            'es_MX',
                          ).format(state.fechaNacimiento!)
                        : 'Seleccionar fecha',
                    style: TextStyle(
                      fontSize: 14,
                      color: state.fechaNacimiento != null
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s16),

        // ── Apodo ─────────────────────────────────────────────────────────
        const _SectionLabel('Apodo'),
        _FormGroup(
          child: TextFormField(
            onChanged: notifier.updateApodo,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
            decoration: _field(
              'Nombre o apodo (opcional)',
              icon: Icons.pets_rounded,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers de InputDecoration (compartido)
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
// Color picker — chips predefinidos + opción "Otro"
// ─────────────────────────────────────────────────────────────────────────────

class _ColorPicker extends StatefulWidget {
  final String currentValue;
  final String? error;
  final ValueChanged<String> onChanged;

  const _ColorPicker({
    required this.currentValue,
    this.error,
    required this.onChanged,
  });

  @override
  State<_ColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<_ColorPicker> {
  static const _names = [
    'Negro',
    'Café',
    'Blanco',
    'Bayo',
    'Rojo',
    'Manchado',
    'Crema',
  ];
  static const _dots = [
    Color(0xFF1C1C1C), // Negro
    Color(0xFF7B4F27), // Café
    Color(0xFFF5F0E8), // Blanco — blanco marfil
    Color(0xFFD4A044), // Bayo
    Color(0xFF8B3A2A), // Rojo
    Color(0xFF6E4B35), // Manchado — café oscuro representativo
    Color(0xFFF0DBA0), // Crema
  ];

  late String _selected; // nombre del preset, 'otro', o '' (ninguno)
  final _customCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final v = widget.currentValue;
    if (_names.contains(v)) {
      _selected = v;
    } else if (v.isNotEmpty) {
      _selected = 'otro';
      _customCtrl.text = v;
    } else {
      _selected = '';
    }
  }

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  void _pickPreset(String name) {
    setState(() => _selected = name);
    widget.onChanged(name);
  }

  void _pickOtro() {
    setState(() => _selected = 'otro');
    // Si ya hay texto custom, lo propaga; si no, limpia el provider
    widget.onChanged(_customCtrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    const accent = AppColors.accent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Chips en Wrap para adaptarse a cualquier ancho
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ...List.generate(_names.length, (i) {
              final name = _names[i];
              final dot = _dots[i];
              final isSelected = _selected == name;
              return Semantics(
                label: name,
                selected: isSelected,
                button: true,
                child: GestureDetector(
                  onTap: () => _pickPreset(name),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? accent.withValues(alpha: 0.08)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: isSelected ? accent : AppColors.border,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: dot,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.textDisabled,
                              width: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: isSelected ? accent : AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            // Chip "Otro"
            Semantics(
              label: 'Otro',
              selected: _selected == 'otro',
              button: true,
              child: GestureDetector(
                onTap: _pickOtro,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _selected == 'otro'
                        ? accent.withValues(alpha: 0.08)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: _selected == 'otro'
                          ? accent
                          : AppColors.border,
                      width: _selected == 'otro' ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_rounded,
                        size: 12,
                        color: _selected == 'otro'
                            ? accent
                            : AppColors.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Otro',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: _selected == 'otro'
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: _selected == 'otro'
                              ? accent
                              : AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        // Campo de texto custom — solo visible cuando "Otro" está seleccionado
        if (_selected == 'otro') ...[
          const SizedBox(height: 10),
          TextField(
            controller: _customCtrl,
            autofocus: true,
            onChanged: (value) => widget.onChanged(value.trim()),
            style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Ej. Pinto negro con blanco',
              hintStyle: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 14,
              ),
              prefixIcon: const Icon(
                Icons.palette_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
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
                borderSide: const BorderSide(
                  color: AppColors.accent,
                  width: 1.5,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
            ),
          ),
        ],

        // Error
        if (widget.error != null) ...[
          const SizedBox(height: 6),
          Text(
            widget.error!,
            style: const TextStyle(color: AppColors.danger, fontSize: 12),
          ),
        ],
      ],
    );
  }
}
