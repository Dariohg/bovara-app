import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/database/app_database.dart';
import '../providers/salud_provider.dart';
import '../widgets/medicamento_selector_widget.dart';
import '../../../../core/services/app_logger.dart';
import '../../../../core/utils/form_validators.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/services/notification_service.dart';

// ─── Tokens ──────────────────────────────────────────────────────────────────
const _kBg = Color(0xFFF8F9FA);
const _kSurface = Colors.white;
const _kBorder = Color(0xFFE8ECEF);
const _kPrimary = Color(0xFF111827);
const _kSec = Color(0xFF6B7280);
const _kAccent = Color(0xFF2E7D32);

InputDecoration _field(String label, {Widget? prefix, String? hint}) =>
    InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefix,
      labelStyle: const TextStyle(color: _kSec, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _kBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _kBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _kAccent, width: 1.5),
      ),
      filled: true,
      fillColor: _kSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );

class _FormGroup extends StatelessWidget {
  final Widget child;
  const _FormGroup({required this.child});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _kSurface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _kBorder),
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

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: _kPrimary,
      letterSpacing: -0.3,
    ),
  );
}

// ─── Chip de tipo ─────────────────────────────────────────────────────────────
class _TipoChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _TipoChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.1)
              : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? color.withValues(alpha: 0.5) : _kBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? color : _kSec,
          ),
        ),
      ),
    );
  }
}

// ─── Screen ──────────────────────────────────────────────────────────────────
class AddHealthEventScreen extends ConsumerStatefulWidget {
  final int ganadoId;
  const AddHealthEventScreen({super.key, required this.ganadoId});

  @override
  ConsumerState<AddHealthEventScreen> createState() =>
      _AddHealthEventScreenState();
}

class _AddHealthEventScreenState extends ConsumerState<AddHealthEventScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  String _tipo = 'Vacuna';
  final _productoCtrl = TextEditingController();
  Medicamento? _selectedMedicamento;
  final _dosisCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();
  DateTime _fecha = DateTime.now();
  DateTime? _proximaDosis;
  bool _isLoading = false;

  late final AnimationController _btnCtrl;
  late final Animation<double> _btnScale;

  static const _tipos = [
    'Vacuna',
    'Desparasitación',
    'Vitamina',
    'Tratamiento',
  ];
  static const _tipoColors = {
    'Vacuna': Color(0xFF1565C0),
    'Desparasitación': Color(0xFF6A1B9A),
    'Vitamina': Color(0xFFE65100),
    'Tratamiento': Color(0xFFB91C1C),
  };

  @override
  void initState() {
    super.initState();
    _btnCtrl = AnimationController(
      vsync: this,
    );
    _btnScale = _btnCtrl.drive(Tween(begin: 1.0, end: 0.96));
  }

  @override
  void dispose() {
    _productoCtrl.dispose();
    _dosisCtrl.dispose();
    _obsCtrl.dispose();
    _btnCtrl.dispose();
    super.dispose();
  }

  void _pressBtn() {
    _btnCtrl.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 0.8, stiffness: 300, damping: 20),
        0,
        1,
        0,
      ),
    );
    HapticFeedback.mediumImpact();
  }

  void _releaseBtn() {
    _btnCtrl.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 0.8, stiffness: 300, damping: 20),
        1,
        0,
        0,
      ),
    );
    _guardar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Nuevo Evento Sanitario',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: _kPrimary,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _kPrimary),
          onPressed: () => context.pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _kBorder),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TIPO
              const _SectionLabel('Tipo de Aplicación'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _tipos
                    .map(
                      (t) => _TipoChip(
                        label: t,
                        selected: _tipo == t,
                        color: _tipoColors[t] ?? _kAccent,
                        onTap: () => setState(() => _tipo = t),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 24),

              // 2. MEDICAMENTO
              const _SectionLabel('Producto / Medicamento'),
              const SizedBox(height: 12),
              _productoCtrl.text.isEmpty
                  ? _FormGroup(
                      child: InkWell(
                        onTap: () async {
                          final nombre = await showMedicamentoSelector(
                            context,
                            ref,
                          );
                          if (nombre != null) {
                            setState(() {
                              _selectedMedicamento = nombre;
                              _productoCtrl.text = nombre.nombre;
                            });
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.medication_outlined,
                                color: _kSec,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Seleccionar medicamento',
                                style: TextStyle(
                                  color: _kSec,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : _FormGroup(
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: _kAccent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.medication_outlined,
                              color: _kAccent,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _productoCtrl.text,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: _kPrimary,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              final nombre = await showMedicamentoSelector(
                                context,
                                ref,
                              );
                              if (nombre != null) {
                                setState(() {
                                  _selectedMedicamento = nombre;
                                  _productoCtrl.text = nombre.nombre;
                                });
                              }
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: _kAccent,
                              padding: EdgeInsets.zero,
                            ),
                            child: const Text('Cambiar'),
                          ),
                        ],
                      ),
                    ),
              const SizedBox(height: 24),

              // 3. DOSIS Y FECHAS
              const _SectionLabel('Dosis y Fechas'),
              const SizedBox(height: 12),
              _FormGroup(
                child: Column(
                  children: [
                    TextFormField(
                      controller: _dosisCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      decoration: _field(
                        'Dosis',
                        prefix: const Icon(
                          Icons.science_outlined,
                          size: 18,
                          color: _kSec,
                        ),
                        hint: 'Ej. 5',
                      ).copyWith(suffixText: 'ml'),
                      validator: FormValidators.positiveNumber,
                    ),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isNarrow = constraints.maxWidth < 430;
                        final children = [
                          InkWell(
                            onTap: () async {
                              final d = await showDatePicker(
                                context: context,
                                initialDate: _fecha,
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now(),
                              );
                              if (d != null) setState(() => _fecha = d);
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: InputDecorator(
                              decoration: _field(
                                'Fecha de aplicación',
                                prefix: const Icon(
                                  Icons.calendar_today_rounded,
                                  size: 18,
                                  color: _kSec,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      DateFormat('dd/MM/yyyy').format(_fecha),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: _kPrimary,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_drop_down_rounded,
                                    color: _kSec,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () async {
                              final firstReminderDate = DateTime(
                                _fecha.year,
                                _fecha.month,
                                _fecha.day,
                              );
                              final initialReminderDate =
                                  (_proximaDosis ??
                                          _fecha.add(const Duration(days: 30)))
                                      .isBefore(firstReminderDate)
                                  ? firstReminderDate
                                  : (_proximaDosis ??
                                        _fecha.add(const Duration(days: 30)));
                              final d = await showDatePicker(
                                context: context,
                                initialDate: initialReminderDate,
                                firstDate: firstReminderDate,
                                lastDate: DateTime(2030),
                              );
                              if (d != null) setState(() => _proximaDosis = d);
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: InputDecorator(
                              decoration: _field(
                                'Próxima dosis',
                                prefix: const Icon(
                                  Icons.alarm_add_rounded,
                                  size: 18,
                                  color: _kSec,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _proximaDosis != null
                                          ? DateFormat(
                                              'dd/MM/yyyy',
                                            ).format(_proximaDosis!)
                                          : 'Sin recordatorio',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: _proximaDosis != null
                                            ? _kPrimary
                                            : _kSec,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_drop_down_rounded,
                                    color: _kSec,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ];

                        if (isNarrow) {
                          return Column(
                            children: [
                              children[0],
                              const SizedBox(height: 12),
                              children[1],
                            ],
                          );
                        }

                        return Row(
                          children: [
                            Expanded(child: children[0]),
                            const SizedBox(width: 12),
                            Expanded(child: children[1]),
                          ],
                        );
                      },
                    ),
                    if (_proximaDosis != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => setState(() => _proximaDosis = null),
                          icon: const Icon(Icons.clear_rounded, size: 16),
                          label: const Text('Quitar recordatorio'),
                          style: TextButton.styleFrom(
                            foregroundColor: _kSec,
                            padding: const EdgeInsets.only(top: 4),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 4. OBSERVACIONES
              const _SectionLabel('Observaciones'),
              const SizedBox(height: 12),
              _FormGroup(
                child: TextFormField(
                  controller: _obsCtrl,
                  decoration: _field(
                    'Notas, Lote, etc.',
                    prefix: const Icon(
                      Icons.note_alt_outlined,
                      size: 18,
                      color: _kSec,
                    ),
                  ),
                  maxLines: 3,
                ),
              ),
              const SizedBox(height: 32),

              // BOTÓN GUARDAR
              GestureDetector(
                onTapDown: _isLoading ? null : (_) => _pressBtn(),
                onTapUp: _isLoading ? null : (_) => _releaseBtn(),
                onTapCancel: () => _btnCtrl.animateWith(
                  SpringSimulation(
                    const SpringDescription(
                      mass: 0.8,
                      stiffness: 300,
                      damping: 20,
                    ),
                    1,
                    0,
                    0,
                  ),
                ),
                child: ScaleTransition(
                  scale: _btnScale,
                  child: Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      color: _isLoading
                          ? _kAccent.withValues(alpha: 0.5)
                          : _kAccent,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: _isLoading
                          ? []
                          : [
                              BoxShadow(
                                color: _kAccent.withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                    ),
                    child: _isLoading
                        ? const Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Guardar Aplicación',
                                style: TextStyle(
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;
    if (_productoCtrl.text.isEmpty) {
      SnackbarUtils.showError(context, 'Selecciona un medicamento');
      return;
    }
    if (_proximaDosis != null) {
      final firstReminderDate = DateTime(_fecha.year, _fecha.month, _fecha.day);
      if (_proximaDosis!.isBefore(firstReminderDate)) {
        SnackbarUtils.showError(
          context,
          'La próxima dosis no puede ser antes de la aplicación',
        );
        return;
      }
    }
    setState(() => _isLoading = true);
    try {
      final eventoId = await ref
          .read(saludRepositoryProvider)
          .registrarEvento(
            ganadoId: widget.ganadoId,
            fecha: _fecha,
            tipo: _tipo,
            producto: _productoCtrl.text,
            medicamentoId: _selectedMedicamento?.id,
            dosis: _dosisCtrl.text.isEmpty ? null : _dosisCtrl.text,
            observaciones: _obsCtrl.text.isEmpty ? null : _obsCtrl.text,
            proximaDosis: _proximaDosis,
          );

      if (_proximaDosis != null && mounted) {
        final programado = await NotificationService.programar(
          id: eventoId,
          titulo: 'Recordatorio: ${_productoCtrl.text}',
          cuerpo: 'Aplicación programada para hoy',
          fecha: _proximaDosis!,
        );
        if (!programado && mounted) {
          SnackbarUtils.showSuccess(
            context,
            'Evento registrado (la fecha ya pasó, sin recordatorio)',
          );
        }
      }

      if (mounted) {
        SnackbarUtils.showSuccess(context, 'Evento registrado correctamente');
        context.pop();
      }
    } catch (e, st) {
      AppLogger.error(e, st, 'Salud.registrarEvento');
      if (mounted) {
        SnackbarUtils.showError(context, 'Ocurrió un error. Intenta de nuevo.');
        setState(() => _isLoading = false);
      }
    }
  }
}
