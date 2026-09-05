import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../providers/add_ganado_provider.dart';
import '../providers/ganado_detail_provider.dart';
import '../../domain/ganado_extensions.dart';
import '../widgets/selection_option.dart';
import '../widgets/image_picker_field.dart';
import '../../../../core/utils/form_validators.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../widgets/ear_tag_selector.dart';
import '../../../../core/theme/app_theme.dart';

InputDecoration _field(
  String label, {
  Widget? prefix,
  String? hint,
  String? errorText,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: prefix,
    errorText: errorText,
    labelStyle: const TextStyle(color: AppColors.textTertiary, fontSize: 14),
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
    fillColor: AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );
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
        color: AppColors.surface,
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

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: AppColors.border)),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'o padre externo',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textTertiary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(child: Container(height: 1, color: AppColors.border)),
      ],
    );
  }
}

// ─── Screen ──────────────────────────────────────────────────────────────────
class EditGanadoScreen extends ConsumerStatefulWidget {
  final int ganadoId;
  const EditGanadoScreen({super.key, required this.ganadoId});

  @override
  ConsumerState<EditGanadoScreen> createState() => _EditGanadoScreenState();
}

class _EditGanadoScreenState extends ConsumerState<EditGanadoScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isDataLoaded = false;
  late final AnimationController _saveCtrl;
  late final Animation<double> _saveScale;

  @override
  void initState() {
    super.initState();
    _saveCtrl = AnimationController(
      vsync: this,
    );
    _saveScale = _saveCtrl.drive(Tween(begin: 1.0, end: 0.90));
  }

  @override
  void dispose() {
    _saveCtrl.dispose();
    super.dispose();
  }

  void _pressSave(VoidCallback onSave) {
    if (!_formKey.currentState!.validate()) return;
    _saveCtrl.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 0.8, stiffness: 300, damping: 20),
        0,
        1,
        0,
      ),
    );
    HapticFeedback.mediumImpact();
    Future.delayed(const Duration(milliseconds: 120), () {
      _saveCtrl.animateWith(
        SpringSimulation(
          const SpringDescription(mass: 0.8, stiffness: 300, damping: 20),
          1,
          0,
          0,
        ),
      );
      onSave();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ganadoAsync = ref.watch(ganadoDetailProvider(widget.ganadoId));
    final state = ref.watch(addGanadoProvider);
    final notifier = ref.read(addGanadoProvider.notifier);

    ref.listen(addGanadoProvider, (prev, next) {
      if (next.saveSuccess) {
        context.pop();
        SnackbarUtils.showSuccess(context, 'Datos actualizados correctamente');
      }
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        SnackbarUtils.showError(context, next.errorMessage!);
      }
    });

    return ganadoAsync.when(
      loading: () => Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(child: Semantics(label: 'Cargando', child: CircularProgressIndicator(color: AppColors.accent))),
      ),
      error: (_, __) => const Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(child: Text('Ocurrió un error. Intenta de nuevo.')),
      ),
      data: (ganado) {
        if (ganado == null) {
          return const Scaffold(
            backgroundColor: AppColors.bg,
            body: Center(child: Text('Animal no encontrado')),
          );
        }

        if (!_isDataLoaded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            notifier.loadForEdit(ganado);
          });
          _isDataLoaded = true;
        }

        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: const Text(
              'Editar Animal',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            leading: IconButton(
              tooltip: 'Regresar',
              icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
              onPressed: () => context.pop(),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: state.isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: Semantics(
                          label: 'Cargando',
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.accent,
                          ),
                        ),
                      )
                    : ScaleTransition(
                        scale: _saveScale,
                        child: GestureDetector(
                          onTap: state.canSave
                              ? () => _pressSave(notifier.saveGanado)
                              : null,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: state.canSave
                                  ? AppColors.accent
                                  : AppColors.border,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Text(
                              'Guardar',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: state.canSave ? Colors.white : AppColors.textTertiary,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: AppColors.border),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
            child: Form(
              key: _formKey,
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Foto ──────────────────────────────────────────────────
                ImagePickerField(
                  imagePath: state.imagenPath,
                  onImageSelected: notifier.updateImagen,
                ),
                const SizedBox(height: AppSpacing.s24),

                // ── Identificación ────────────────────────────────────────
                const _SectionLabel('Identificación'),
                const SizedBox(height: AppSpacing.s12),
                _FormGroup(
                  child: Column(
                    children: [
                      TextFormField(
                        key: ValueKey(state.id),
                        initialValue: state.numeroArete,
                        onChanged: notifier.updateNumeroArete,
                        keyboardType: TextInputType.number,
                        decoration: _field(
                          state.tipo.contains('becerr')
                              ? 'Arete (Opcional)'
                              : 'Número de Arete*',
                          prefix: const Icon(
                            Icons.tag_rounded,
                            size: 18,
                            color: AppColors.textTertiary,
                          ),
                          errorText: state.numeroAreteError,
                        ),
                        validator: FormValidators.numeric,
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      TextFormField(
                        key: ValueKey('apodo_${state.id}'),
                        initialValue: state.apodo,
                        onChanged: notifier.updateApodo,
                        textCapitalization: TextCapitalization.words,
                        decoration: _field(
                          'Apodo (Opcional)',
                          prefix: const Icon(
                            Icons.pets_rounded,
                            size: 18,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      EarTagSelector(
                        hasBoton: state.tieneAreteBoton,
                        hasBandera: state.tieneAreteBandera,
                        onToggleBoton: notifier.toggleAreteBoton,
                        onToggleBandera: notifier.toggleAreteBandera,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s24),

                // ── Sexo ──────────────────────────────────────────────────
                const _SectionLabel('Sexo*'),
                const SizedBox(height: AppSpacing.s12),
                Row(
                  children: [
                    Expanded(
                      child: SelectionOption(
                        title: 'Macho',
                        icon: Icons.male_rounded,
                        isSelected: state.sexo == 'macho',
                        onTap: () => notifier.updateSexo('macho'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: SelectionOption(
                        title: 'Hembra',
                        icon: Icons.female_rounded,
                        isSelected: state.sexo == 'hembra',
                        onTap: () => notifier.updateSexo('hembra'),
                      ),
                    ),
                  ],
                ),
                if (state.sexoError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      state.sexoError!,
                      style: const TextStyle(color: AppColors.danger, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: AppSpacing.s24),

                // ── Tipo ──────────────────────────────────────────────────
                if (state.sexo.isNotEmpty) ...[
                  const _SectionLabel('Tipo*'),
                  const SizedBox(height: AppSpacing.s12),
                  Row(
                    children: [
                      if (state.sexo == 'macho') ...[
                        Expanded(
                          child: SelectionOption(
                            title: 'Toro',
                            isSelected: state.tipo == 'toro',
                            onTap: () => notifier.updateTipo('toro'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: SelectionOption(
                            title: 'Torito',
                            isSelected: state.tipo == 'torito',
                            onTap: () => notifier.updateTipo('torito'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: SelectionOption(
                            title: 'Becerro',
                            isSelected: state.tipo == 'becerro',
                            onTap: () => notifier.updateTipo('becerro'),
                          ),
                        ),
                      ] else ...[
                        Expanded(
                          child: SelectionOption(
                            title: 'Vaca',
                            isSelected: state.tipo == 'vaca',
                            onTap: () => notifier.updateTipo('vaca'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: SelectionOption(
                            title: 'Becerra',
                            isSelected: state.tipo == 'becerra',
                            onTap: () => notifier.updateTipo('becerra'),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s24),
                ],

                // ── Datos Físicos ─────────────────────────────────────────
                const _SectionLabel('Datos Físicos'),
                const SizedBox(height: AppSpacing.s12),
                _FormGroup(
                  child: Column(
                    children: [
                      TextFormField(
                        key: ValueKey('color_${state.id}'),
                        initialValue: state.color,
                        onChanged: notifier.updateColor,
                        decoration: _field(
                          'Color*',
                          prefix: const Icon(
                            Icons.palette_outlined,
                            size: 18,
                            color: AppColors.textTertiary,
                          ),
                          errorText: state.colorError,
                        ),
                        validator: (value) =>
                            FormValidators.required(value, 'Color'),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate:
                                state.fechaNacimiento ?? DateTime.now(),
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
                            'Fecha de Nacimiento (Opcional)',
                            prefix: const Icon(
                              Icons.calendar_month_outlined,
                              size: 18,
                              color: AppColors.textTertiary,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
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
                                      : AppColors.textTertiary,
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
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s24),

                // ── Genealogía ────────────────────────────────────────────
                const _SectionLabel('Genealogía (Opcional)'),
                const SizedBox(height: AppSpacing.s12),
                _FormGroup(
                  child: Column(
                    children: [
                      DropdownButtonFormField(
                        initialValue: state.madreSeleccionada,
                        isExpanded: true,
                        decoration: _field(
                          'Madre (Vaca del Sistema)',
                          prefix: const Icon(
                            Icons.female_rounded,
                            size: 18,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(
                            child: Text('Sin madre seleccionada'),
                          ),
                          ...state.vacasDisponibles.map(
                            (vaca) => DropdownMenuItem(
                              value: vaca,
                              child: Text(
                                "${vaca.nombre ?? 'Sin nombre'} (${vaca.areteLegible})",
                              ),
                            ),
                          ),
                        ],
                        onChanged: (val) =>
                            notifier.selectMadre(val as dynamic),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      DropdownButtonFormField(
                        initialValue: state.padreSeleccionado,
                        isExpanded: true,
                        decoration: _field(
                          'Padre (Toro del Sistema)',
                          prefix: const Icon(
                            Icons.male_rounded,
                            size: 18,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(
                            child: Text('Sin padre seleccionado'),
                          ),
                          ...state.torosDisponibles.map(
                            (toro) => DropdownMenuItem(
                              value: toro,
                              child: Text(
                                "${toro.nombre ?? 'Sin nombre'} (${toro.areteLegible})",
                              ),
                            ),
                          ),
                        ],
                        onChanged: (val) =>
                            notifier.selectPadre(val as dynamic),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      const _OrDivider(),
                      const SizedBox(height: AppSpacing.s16),
                      TextFormField(
                        initialValue: state.padreNombreExterno,
                        onChanged: notifier.updatePadreNombreExterno,
                        decoration: _field(
                          'Nombre Padre Externo / IA',
                          hint: 'Ej. Semental 504 o Inseminación',
                          prefix: const Icon(
                            Icons.edit_note_rounded,
                            size: 18,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s24),

                // ── Estado (solo si no es activo) ─────────────────────────
                if (state.estado != 'activo') ...[
                  const _SectionLabel('Estado Actual'),
                  const SizedBox(height: AppSpacing.s12),
                  _EstadoCard(
                    estado: state.estado,
                    onReactivar: () => notifier.updateEstado('activo'),
                  ),
                  const SizedBox(height: AppSpacing.s24),
                ],
              ],
            ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Estado card ─────────────────────────────────────────────────────────────
class _EstadoCard extends StatelessWidget {
  final String estado;
  final VoidCallback onReactivar;
  const _EstadoCard({required this.estado, required this.onReactivar});

  @override
  Widget build(BuildContext context) {
    final isVendido = estado == 'vendido';
    final color = isVendido ? AppColors.warning : AppColors.danger;
    final bgColor = isVendido
        ? const Color(0xFFFFFBEB)
        : const Color(0xFFFEF2F2);
    final label = isVendido ? 'VENDIDO' : 'MUERTO / DECESO';
    final icon = isVendido
        ? Icons.monetization_on_outlined
        : Icons.heart_broken_outlined;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: AppSpacing.s12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          const Text(
            'Si esto fue un error, puedes reactivar el animal. Esto lo devolverá al inventario activo.',
            style: TextStyle(fontSize: 13, color: AppColors.textTertiary, height: 1.4),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onReactivar,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.accent,
                side: const BorderSide(color: AppColors.accent),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              icon: const Icon(Icons.restore_from_trash_rounded, size: 18),
              label: const Text(
                'Reactivar Animal',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
