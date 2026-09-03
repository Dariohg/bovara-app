import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/reproduccion_provider.dart';
import '../../../../core/services/app_logger.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/services/notification_service.dart';

// ─── Tokens ──────────────────────────────────────────────────────────────────
const _kBg      = Color(0xFFF8F9FA);
const _kSurface = Colors.white;
const _kBorder  = Color(0xFFE8ECEF);
const _kPrimary = Color(0xFF111827);
const _kSec     = Color(0xFF6B7280);
const _kAccent  = Color(0xFF2E7D32);
const _kPurple  = Color(0xFF7B1FA2);

InputDecoration _field(String label, {Widget? prefix, String? hint}) =>
    InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefix,
      labelStyle: const TextStyle(color: _kSec, fontSize: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _kBorder)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _kBorder)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _kAccent, width: 1.5)),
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
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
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
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _kPrimary, letterSpacing: -0.3),
      );
}

// ─── Screen ──────────────────────────────────────────────────────────────────
class AddReproduccionEventScreen extends ConsumerStatefulWidget {
  final int ganadoId;
  const AddReproduccionEventScreen({super.key, required this.ganadoId});

  @override
  ConsumerState<AddReproduccionEventScreen> createState() => _AddReproduccionEventScreenState();
}

class _AddReproduccionEventScreenState extends ConsumerState<AddReproduccionEventScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  String    _tipoEvento        = 'celo';
  DateTime  _fechaEvento       = DateTime.now();
  String?   _resultado;
  DateTime? _fechaProbableParto;
  final     _observacionesCtrl = TextEditingController();
  bool      _isLoading         = false;

  late final AnimationController _btnCtrl;
  late final Animation<double>   _btnScale;

  final _tipos     = const ['celo', 'monta', 'inseminacion', 'palpacion', 'parto', 'aborto'];
  final _resultados = const ['preñada', 'vacia', 'pendiente'];

  // Colores por tipo para los chips
  static const _tipoColors = {
    'celo':        Color(0xFFAD1457),
    'monta':       Color(0xFF6A1B9A),
    'inseminacion': Color(0xFF6A1B9A),
    'palpacion':   Color(0xFF1565C0),
    'parto':       Color(0xFF2E7D32),
    'aborto':      Color(0xFFB91C1C),
  };

  static const _tipoLabels = {
    'celo':        'Celo',
    'monta':       'Monta',
    'inseminacion': 'Inseminación',
    'palpacion':   'Palpación',
    'parto':       'Parto',
    'aborto':      'Aborto',
  };

  @override
  void initState() {
    super.initState();
    _btnCtrl  = AnimationController(vsync: this);
    _btnScale = _btnCtrl.drive(Tween(begin: 1.0, end: 0.96));
  }

  @override
  void dispose() {
    _observacionesCtrl.dispose();
    _btnCtrl.dispose();
    super.dispose();
  }

  void _calcularFechaParto() {
    if (_tipoEvento == 'monta' || _tipoEvento == 'inseminacion') {
      setState(() => _fechaProbableParto = _fechaEvento.add(const Duration(days: 283)));
    } else {
      setState(() => _fechaProbableParto = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showResultado = ['monta', 'inseminacion', 'palpacion'].contains(_tipoEvento);

    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Registro Reproductivo',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _kPrimary)),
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

              // 1. TIPO DE EVENTO
              const _SectionLabel('Tipo de Evento'),
              const SizedBox(height: 12),
              _FormGroup(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _tipos.map((t) {
                    final selected = _tipoEvento == t;
                    final color    = _tipoColors[t] ?? _kSec;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _tipoEvento = t;
                          if (t == 'monta' || t == 'inseminacion') {
                            _resultado = 'pendiente';
                          } else if (t == 'palpacion') {
                            _resultado = 'preñada';
                          } else {
                            _resultado = null;
                          }
                        });
                        _calcularFechaParto();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? color.withValues(alpha: 0.1) : const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected ? color.withValues(alpha: 0.5) : _kBorder,
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Text(
                          _tipoLabels[t] ?? t,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected ? color : _kSec,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // 2. FECHA Y RESULTADO
              const _SectionLabel('Fecha y Resultado'),
              const SizedBox(height: 12),
              _FormGroup(
                child: Column(
                  children: [
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _fechaEvento,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() => _fechaEvento = picked);
                          _calcularFechaParto();
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: InputDecorator(
                        decoration: _field('Fecha del Evento',
                            prefix: const Icon(Icons.calendar_today_rounded, size: 18, color: _kSec)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(DateFormat('dd/MM/yyyy').format(_fechaEvento),
                                style: const TextStyle(fontSize: 14, color: _kPrimary)),
                            const Icon(Icons.arrow_drop_down_rounded, color: _kSec),
                          ],
                        ),
                      ),
                    ),

                    if (showResultado) ...[
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: _resultado,
                        decoration: _field('Diagnóstico / Resultado',
                            prefix: const Icon(Icons.assignment_turned_in_outlined, size: 18, color: _kSec)),
                        items: _resultados.map((r) => DropdownMenuItem(
                          value: r,
                          child: Text(r[0].toUpperCase() + r.substring(1)),
                        )).toList(),
                        onChanged: (val) => setState(() => _resultado = val),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 3. PARTO ESTIMADO (calculado)
              if (_fechaProbableParto != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _kPurple.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _kPurple.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: _kPurple.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.baby_changing_station_rounded, color: _kPurple, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Parto Estimado (~283 días)',
                              style: TextStyle(color: _kPurple, fontSize: 12, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 2),
                          Text(
                            DateFormat('dd/MM/yyyy').format(_fechaProbableParto!),
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16,
                                color: _kPurple, letterSpacing: -0.3),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // 4. OBSERVACIONES
              const _SectionLabel('Observaciones'),
              const SizedBox(height: 12),
              _FormGroup(
                child: TextFormField(
                  controller: _observacionesCtrl,
                  maxLines: 3,
                  decoration: _field('Notas adicionales',
                      prefix: const Icon(Icons.note_alt_outlined, size: 18, color: _kSec)),
                ),
              ),
              const SizedBox(height: 32),

              // BOTÓN GUARDAR
              GestureDetector(
                onTapDown: _isLoading ? null : (_) {
                  _btnCtrl.animateWith(SpringSimulation(
                      const SpringDescription(mass: 0.8, stiffness: 300, damping: 20), 0, 1, 0));
                  HapticFeedback.mediumImpact();
                },
                onTapUp: _isLoading ? null : (_) {
                  _btnCtrl.animateWith(SpringSimulation(
                      const SpringDescription(mass: 0.8, stiffness: 300, damping: 20), 1, 0, 0));
                  _guardar();
                },
                onTapCancel: () => _btnCtrl.animateWith(
                    SpringSimulation(const SpringDescription(mass: 0.8, stiffness: 300, damping: 20), 1, 0, 0)),
                child: ScaleTransition(
                  scale: _btnScale,
                  child: Container(
                    width: double.infinity, height: 56,
                    decoration: BoxDecoration(
                      color: _isLoading ? _kAccent.withValues(alpha: 0.5) : _kAccent,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: _isLoading ? [] : [
                        BoxShadow(color: _kAccent.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))
                      ],
                    ),
                    child: _isLoading
                        ? const Center(child: SizedBox(width: 22, height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)))
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 20),
                              SizedBox(width: 8),
                              Text('Guardar Evento',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
                                      color: Colors.white, letterSpacing: -0.2)),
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
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(reproduccionRepositoryProvider).saveEvento(
        ganadoId: widget.ganadoId,
        tipoEvento: _tipoEvento,
        fechaEvento: _fechaEvento,
        resultado: _resultado,
        fechaProbableParto: _fechaProbableParto,
        observaciones: _observacionesCtrl.text,
      );

      if (_fechaProbableParto != null && mounted) {
        final now   = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final aviso7Dias = _fechaProbableParto!.subtract(const Duration(days: 7));
        if (aviso7Dias.isAfter(today)) {
          await NotificationService.programar(
            id: widget.ganadoId * 1000 + 100,
            titulo: 'Parto próximo en 7 días',
            cuerpo: 'Prepara el área — parto estimado el ${DateFormat('dd/MM/yyyy').format(_fechaProbableParto!)}',
            fecha: aviso7Dias,
          );
        }
        if (_fechaProbableParto!.isAfter(today)) {
          await NotificationService.programar(
            id: widget.ganadoId * 1000 + 101,
            titulo: 'Parto programado para hoy',
            cuerpo: 'Fecha estimada de parto — revisa al animal',
            fecha: _fechaProbableParto!,
          );
        }
      }

      if (mounted) {
        SnackbarUtils.showSuccess(context, 'Evento registrado');
        context.pop();
      }
    } catch (e, st) {
      AppLogger.error(e, st, 'Reproduccion.registrarEvento');
      if (mounted) SnackbarUtils.showError(context, 'Ocurrió un error. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
