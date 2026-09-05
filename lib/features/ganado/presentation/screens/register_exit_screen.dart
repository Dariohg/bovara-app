import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../providers/register_exit_provider.dart';
import '../../domain/ganado_domain_constants.dart';
import '../widgets/selection_option.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/theme/app_theme.dart';

InputDecoration _field(
  String label, {
  Widget? prefix,
  String? suffix,
  String? hint,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: prefix,
    suffixText: suffix,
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

// ─── Screen ──────────────────────────────────────────────────────────────────
class RegisterExitScreen extends ConsumerWidget {
  final int ganadoId;
  const RegisterExitScreen({super.key, required this.ganadoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registerExitProvider);
    final notifier = ref.read(registerExitProvider.notifier);

    ref.listen(registerExitProvider, (prev, next) {
      if (next.isSuccess) {
        context.pop();
        SnackbarUtils.showSuccess(context, 'Salida registrada correctamente');
      }
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        SnackbarUtils.showError(context, next.errorMessage!);
      }
    });

    final currencyFormat = NumberFormat.currency(
      symbol: '\$',
      decimalDigits: 2,
    );
    final isVenta = state.tipoEvento == SalidaTipoEvento.venta;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Registrar Salida',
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. TIPO DE EVENTO
            const _SectionLabel('Motivo de la Salida'),
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: [
                Expanded(
                  child: SelectionOption(
                    title: 'Venta',
                    icon: Icons.monetization_on_outlined,
                    isSelected: isVenta,
                    onTap: () => notifier.setTipoEvento(SalidaTipoEvento.venta),
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: SelectionOption(
                    title: 'Muerte',
                    icon: Icons.heart_broken_outlined,
                    isSelected: !isVenta,
                    selectedColor: AppColors.danger,
                    onTap: () =>
                        notifier.setTipoEvento(SalidaTipoEvento.muerte),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s24),

            // 2. DETALLES DE VENTA
            if (isVenta) ...[
              const _SectionLabel('Detalles de Venta'),
              const SizedBox(height: AppSpacing.s12),
              _FormGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RadioGroup<String>(
                      groupValue: state.tipoVenta,
                      onChanged: (v) => notifier.setTipoVenta(v!),
                      child: const Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              title: Text(
                                'Por Bulto',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                'Precio fijo',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                              value: 'bulto',
                              activeColor: AppColors.accent,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<String>(
                              title: Text(
                                'Por Peso',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                'Precio × Kg',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                              value: 'kilo',
                              activeColor: AppColors.accent,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),

                    if (state.tipoVenta == 'kilo') ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: _field('Peso Final', suffix: 'Kg'),
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: (v) {
                                final n = double.tryParse(v ?? '');
                                if (n == null || n <= 0 || n > 2000) {
                                  return 'Inválido (1-2000 kg)';
                                }
                                return null;
                              },
                              onChanged: notifier.updatePeso,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: TextFormField(
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: _field(
                                'Precio / Kg',
                                prefix: const Icon(
                                  Icons.attach_money_rounded,
                                  size: 18,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: (v) {
                                final n = double.tryParse(v ?? '');
                                if (n == null || n <= 0 || n > 9999999) {
                                  return 'Precio inválido';
                                }
                                return null;
                              },
                              onChanged: notifier.updatePrecioKilo,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Calculado',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              currencyFormat.format(state.precioTotal ?? 0),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.accent,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      TextFormField(
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: _field(
                          'Precio Total de Venta',
                          prefix: const Icon(
                            Icons.attach_money_rounded,
                            size: 18,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) {
                          final n = double.tryParse(v ?? '');
                          if (n == null || n <= 0 || n > 9999999) {
                            return 'Precio inválido';
                          }
                          return null;
                        },
                        onChanged: notifier.updatePrecioTotalDirecto,
                      ),
                    ],

                    const SizedBox(height: AppSpacing.s16),
                    TextFormField(
                      textCapitalization: TextCapitalization.words,
                      decoration: _field(
                        'Comprador (Opcional)',
                        prefix: const Icon(
                          Icons.person_outline_rounded,
                          size: 18,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      onChanged: notifier.setComprador,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
            ],

            // 3. DETALLES DE MUERTE
            if (!isVenta) ...[
              const _SectionLabel('Detalles del Deceso'),
              const SizedBox(height: AppSpacing.s12),
              _FormGroup(
                child: DropdownButtonFormField<String>(
                  initialValue: state.causaMuerte,
                  decoration: _field(
                    'Causa de Muerte',
                    prefix: const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'enfermedad',
                      child: Text('Enfermedad'),
                    ),
                    DropdownMenuItem(
                      value: 'accidente',
                      child: Text('Accidente'),
                    ),
                    DropdownMenuItem(
                      value: 'desconocido',
                      child: Text('Desconocido'),
                    ),
                    DropdownMenuItem(value: 'otro', child: Text('Otro')),
                  ],
                  onChanged: (v) { if (v != null) notifier.setCausaMuerte(v); },
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
            ],

            // 4. FECHA Y NOTAS
            const _SectionLabel('Fecha y Observaciones'),
            const SizedBox(height: AppSpacing.s12),
            _FormGroup(
              child: Column(
                children: [
                  InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: state.fechaEvento,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (!context.mounted) return;
                      if (date != null) notifier.setFechaEvento(date);
                    },
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: InputDecorator(
                      decoration: _field(
                        'Fecha del Evento',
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
                            DateFormat('dd/MM/yyyy', 'es_MX').format(state.fechaEvento),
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
                  const SizedBox(height: AppSpacing.s16),
                  TextFormField(
                    maxLines: 3,
                    maxLength: 500,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _field('Observaciones Generales').copyWith(counterText: ''),
                    onChanged: notifier.setObservaciones,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s32),

            // 5. BOTÓN CONFIRMAR
            _ConfirmButton(
              isLoading: state.isLoading,
              isVenta: isVenta,
              onPressed: () => notifier.registrar(ganadoId),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Confirm button with spring physics ──────────────────────────────────────
class _ConfirmButton extends StatefulWidget {
  final bool isLoading;
  final bool isVenta;
  final VoidCallback onPressed;

  const _ConfirmButton({
    required this.isLoading,
    required this.isVenta,
    required this.onPressed,
  });

  @override
  State<_ConfirmButton> createState() => _ConfirmButtonState();
}

class _ConfirmButtonState extends State<_ConfirmButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
    );
    _scale = _ctrl.drive(Tween(begin: 1.0, end: 0.96));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _press() {
    _ctrl.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 0.8, stiffness: 300, damping: 20),
        0,
        1,
        0,
      ),
    );
    HapticFeedback.mediumImpact();
  }

  void _release() {
    _ctrl.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 0.8, stiffness: 300, damping: 20),
        1,
        0,
        0,
      ),
    );
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isVenta ? AppColors.accent : AppColors.danger;

    return GestureDetector(
      onTapDown: widget.isLoading ? null : (_) => _press(),
      onTapUp: widget.isLoading ? null : (_) => _release(),
      onTapCancel: () => _ctrl.animateWith(
        SpringSimulation(
          const SpringDescription(mass: 0.8, stiffness: 300, damping: 20),
          1,
          0,
          0,
        ),
      ),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: widget.isLoading ? color.withValues(alpha: 0.5) : color,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: widget.isLoading
                ? []
                : [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: widget.isLoading
              ? Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: Semantics(
                      label: 'Cargando',
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    ),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      widget.isVenta
                          ? Icons.check_circle_outline_rounded
                          : Icons.warning_amber_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Text(
                      widget.isVenta ? 'Confirmar Venta' : 'Confirmar Baja',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
