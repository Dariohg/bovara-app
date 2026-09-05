import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/app_database.dart';
import '../providers/add_ganado_provider.dart';
import '../widgets/image_picker_field.dart';
import '../widgets/add_ganado_basic_fields.dart';
import '../widgets/add_ganado_parent_fields.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';

class AddGanadoScreen extends ConsumerStatefulWidget {
  final GanadoData? madrePreseleccionada;

  const AddGanadoScreen({super.key, this.madrePreseleccionada});

  @override
  ConsumerState<AddGanadoScreen> createState() => _AddGanadoScreenState();
}

class _AddGanadoScreenState extends ConsumerState<AddGanadoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _padreNombreCtrl;
  late final TextEditingController _razaCtrl;

  @override
  void initState() {
    super.initState();
    final s = ref.read(addGanadoProvider);
    _padreNombreCtrl = TextEditingController(text: s.padreNombreExterno);
    _razaCtrl = TextEditingController(text: s.raza);
    if (widget.madrePreseleccionada != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(addGanadoProvider.notifier)
            .selectMadre(widget.madrePreseleccionada);
      });
    }
  }

  @override
  void dispose() {
    _padreNombreCtrl.dispose();
    _razaCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    final notifier = ref.read(addGanadoProvider.notifier);
    await notifier.saveGanado();
  }

  bool _isDirty() {
    final s = ref.read(addGanadoProvider);
    return s.canSave ||
        s.sexo.isNotEmpty ||
        s.imagenPath != null ||
        s.madreSeleccionada != null ||
        s.padreSeleccionado != null ||
        s.fechaNacimiento != null ||
        _padreNombreCtrl.text.isNotEmpty;
  }

  Future<void> _handleClose() async {
    if (!_isDirty()) {
      if (mounted) context.pop();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xxl)),
        backgroundColor: Colors.white,
        title: const Text(
          '¿Descartar cambios?',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        content: const Text(
          'Los datos ingresados se perderán si sales ahora.',
          style: TextStyle(fontSize: 14, color: AppColors.textTertiary),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textTertiary,
            ),
            child: const Text(
              'Seguir editando',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.danger,
            ),
            child: const Text(
              'Descartar',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addGanadoProvider);
    final notifier = ref.read(addGanadoProvider.notifier);

    ref.listen(addGanadoProvider, (prev, next) {
      if (next.saveSuccess) {
        context.pop();
        SnackbarUtils.showSuccess(context, 'Ganado registrado exitosamente');
      }
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        SnackbarUtils.showError(context, next.errorMessage!);
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleClose();
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          title: const Text(
            'Registrar Animal',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          elevation: 0,
          backgroundColor: AppColors.bg,
          surfaceTintColor: Colors.transparent,
          foregroundColor: AppColors.textPrimary,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: _handleClose,
          ),
          actions: [
            if (state.isLoading)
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
                  onPressed: state.canSave ? _handleSave : null,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    disabledForegroundColor: AppColors.textDisabled,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text(
                    'Guardar',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Foto ──────────────────────────────────────────────────────────
                ImagePickerField(
                  imagePath: state.imagenPath,
                  onImageSelected: notifier.updateImagen,
                ),
                const SizedBox(height: AppSpacing.s20),

                // ── Campos básicos (arete, sexo, tipo, color, raza, fecha, apodo) ─
                AddGanadoBasicFields(
                  state: state,
                  notifier: notifier,
                  razaCtrl: _razaCtrl,
                ),
                const SizedBox(height: AppSpacing.s16),

                // ── Genealogía (madre, padre, padre externo) ──────────────────────
                AddGanadoParentFields(
                  state: state,
                  notifier: notifier,
                  padreNombreCtrl: _padreNombreCtrl,
                  madrePreseleccionada: widget.madrePreseleccionada,
                ),
                const SizedBox(height: 28),

                // ── Botón Guardar ─────────────────────────────────────────────────
                _SaveButton(
                  enabled: state.canSave && !state.isLoading,
                  isLoading: state.isLoading,
                  onTap: _handleSave,
                ),
                const SizedBox(height: AppSpacing.s16),
              ],
            ),
          ),
        ),
      ),
    ); // PopScope + Scaffold
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Save button with spring animation
// ─────────────────────────────────────────────────────────────────────────────

class _SaveButton extends StatefulWidget {
  final bool enabled;
  final bool isLoading;
  final VoidCallback onTap;

  const _SaveButton({
    required this.enabled,
    required this.isLoading,
    required this.onTap,
  });

  @override
  State<_SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<_SaveButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  static const _spring = SpringDescription(
    mass: 1.0,
    stiffness: 200,
    damping: 18,
  );

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, value: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) =>
          Transform.scale(scale: 1.0 - (_ctrl.value * 0.02), child: child),
      child: GestureDetector(
        onTapDown: widget.enabled
            ? (_) {
                HapticFeedback.mediumImpact();
                _ctrl.animateWith(SpringSimulation(_spring, 0, 1, 8));
              }
            : null,
        onTapUp: widget.enabled
            ? (_) {
                _ctrl.animateWith(SpringSimulation(_spring, 1, 0, -4));
                widget.onTap();
              }
            : null,
        onTapCancel: () =>
            _ctrl.animateWith(SpringSimulation(_spring, 1, 0, 0)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: widget.enabled
                ? AppColors.accent
                : AppColors.border,
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          alignment: Alignment.center,
          child: widget.isLoading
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
                  'Guardar animal',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: widget.enabled
                        ? Colors.white
                        : AppColors.textMuted,
                    letterSpacing: -0.2,
                  ),
                ),
        ),
      ),
    );
  }
}
