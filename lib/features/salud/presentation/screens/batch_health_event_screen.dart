import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/database/app_database.dart';
import '../providers/salud_provider.dart';
import '../../../ganado/presentation/widgets/ganado_image.dart';
import '../../../ganado/domain/ganado_extensions.dart';
import '../widgets/medicamento_selector_widget.dart';
import '../../../../core/services/app_logger.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_theme.dart';

// ─── Provider local ───────────────────────────────────────────────────────────
final _batchSelectionProvider =
    StateNotifierProvider<_BatchSelectionNotifier, Set<int>>(
      (ref) => _BatchSelectionNotifier(),
    );

class _BatchSelectionNotifier extends StateNotifier<Set<int>> {
  _BatchSelectionNotifier() : super(const {});
  void toggle(int id) => state = state.contains(id)
      ? (Set<int>.from(state)..remove(id))
      : (Set<int>.from(state)..add(id));
  void addAll(Iterable<int> ids) => state = Set<int>.from(state)..addAll(ids);
  void removeAll(Iterable<int> ids) =>
      state = Set<int>.from(state)..removeAll(ids);
  void clear() => state = const {};
}

// ─── Tipo chip ───────────────────────────────────────────────────────────────
const _tipoColors = {
  'Vacuna': AppColors.saludVacuna,
  'Desparasitación': AppColors.saludDesparasitacion,
  'Vitamina': AppColors.saludVitamina,
  'Tratamiento': AppColors.saludTratamiento,
};

// ─── Screen ──────────────────────────────────────────────────────────────────
class BatchHealthEventScreen extends ConsumerStatefulWidget {
  const BatchHealthEventScreen({super.key});

  @override
  ConsumerState<BatchHealthEventScreen> createState() =>
      _BatchHealthEventScreenState();
}

class _BatchHealthEventScreenState
    extends ConsumerState<BatchHealthEventScreen> {
  int _step = 1;
  Medicamento? _selectedMedicamento;
  String _tipo = 'Vacuna';
  final _productoCtrl = TextEditingController();
  final _dosisCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  DateTime _fecha = DateTime.now();
  DateTime? _proximaDosis;
  bool _isLoading = false;
  String _searchQuery = '';

  static const _tipos = [
    'Vacuna',
    'Desparasitación',
    'Vitamina',
    'Tratamiento',
  ];

  @override
  void initState() {
    super.initState();
    ref.read(_batchSelectionProvider.notifier).clear();
  }

  @override
  void dispose() {
    ref.read(_batchSelectionProvider.notifier).clear();
    _productoCtrl.dispose();
    _dosisCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Seleccionar Animales',
      'Seleccionar Medicamento',
      'Datos de Aplicación',
    ];

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          titles[_step - 1],
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        leading: IconButton(
          tooltip: _step == 1 ? 'Cerrar' : 'Regresar',
          icon: Icon(
            _step == 1 ? Icons.close_rounded : Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () =>
              _step == 1 ? context.pop() : setState(() => _step -= 1),
        ),
        bottom: _step == 1
            ? PreferredSize(
                preferredSize: const Size.fromHeight(57),
                child: Column(
                  children: [
                    Container(height: 1, color: AppColors.border),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Buscar por arete o nombre...',
                          hintStyle: const TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 14,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.textTertiary,
                            size: 20,
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                          contentPadding: EdgeInsets.zero,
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
                        ),
                        onChanged: (val) =>
                            setState(() => _searchQuery = val.toLowerCase()),
                      ),
                    ),
                  ],
                ),
              )
            : PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: AppColors.border),
              ),
      ),
      body: _step == 1
          ? _buildGridSelection()
          : _step == 2
          ? _buildMedicamentoStep()
          : _buildFormStep(),
      bottomNavigationBar: _step == 2
          ? null
          : _BatchBottomBar(
              step: _step,
              isLoading: _isLoading,
              onContinue: () => setState(() => _step = 2),
              onSave: _guardarLote,
              onBack: _step == 3 ? () => setState(() => _step = 2) : null,
            ),
    );
  }

  Widget _buildGridSelection() {
    final allGroups = ref.watch(ganadoAgrupadoBatchProvider);
    final groups = _searchQuery.isEmpty
        ? allGroups
        : allGroups.map(
            (key, list) => MapEntry(
              key,
              list.where((g) => g.searchText.contains(_searchQuery)).toList(),
            ),
          );

    return CustomScrollView(
      slivers: [
        for (var entry in groups.entries)
          if (entry.value.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Text(
                        '${entry.value.length}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        final ids = entry.value.map((e) => e.id).toSet();
                        final current = ref.read(_batchSelectionProvider);
                        final allSel = ids.every((id) => current.contains(id));
                        final notifier = ref.read(
                          _batchSelectionProvider.notifier,
                        );
                        allSel ? notifier.removeAll(ids) : notifier.addAll(ids);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.accent,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Todos',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.8,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _AnimalCard(
                    key: ValueKey(entry.value[index].id),
                    animal: entry.value[index],
                  ),
                  childCount: entry.value.length,
                ),
              ),
            ),
          ],
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildMedicamentoStep() {
    return MedicamentoSelectorInline(
      onSelected: (medicamento) => setState(() {
        _selectedMedicamento = medicamento;
        _productoCtrl.text = medicamento.nombre;
        _step = 3;
      }),
    );
  }

  Widget _buildFormStep() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Medicamento seleccionado
          if (_selectedMedicamento != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(
                      Icons.medication_outlined,
                      color: AppColors.accent,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Text(
                      _selectedMedicamento!.nombre,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _step = 2;
                      _selectedMedicamento = null;
                      _productoCtrl.clear();
                    }),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.accent,
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text('Cambiar'),
                  ),
                ],
              ),
            ),

          // Tipo de evento
          const Text(
            'Tipo de Evento',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _tipos.map((t) {
              final selected = _tipo == t;
              final color = _tipoColors[t] ?? AppColors.textTertiary;
              return GestureDetector(
                onTap: () => setState(() => _tipo = t),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? color.withValues(alpha: 0.1)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: selected ? color.withValues(alpha: 0.5) : AppColors.border,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Text(
                    t,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? color : AppColors.textTertiary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.s20),

          // Dosis
          Container(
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
                  validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
                  decoration: InputDecoration(
                    labelText: 'Dosis',
                    prefixIcon: const Icon(
                      Icons.science_outlined,
                      size: 18,
                      color: AppColors.textTertiary,
                    ),
                    hintText: 'Ej. 5',
                    suffixText: 'ml',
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
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 430;

                    final fechaAplicacionField = InkWell(
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _fecha,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                          locale: const Locale('es', 'ES'),
                        );
                        if (d != null) setState(() => _fecha = d);
                      },
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Fecha de aplicación',
                          prefixIcon: const Icon(
                            Icons.calendar_today_rounded,
                            size: 18,
                            color: AppColors.textTertiary,
                          ),
                          labelStyle: const TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                DateFormat('dd/MM/yyyy', 'es_MX').format(_fecha),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.arrow_drop_down_rounded,
                              color: AppColors.textTertiary,
                            ),
                          ],
                        ),
                      ),
                    );

                    final proximaDosisField = InkWell(
                      onTap: () async {
                        final firstReminderDate = DateTime(
                          _fecha.year,
                          _fecha.month,
                          _fecha.day,
                        );
                        final initialReminderDate =
                            _proximaDosis ??
                            firstReminderDate.add(const Duration(days: 30));
                        final d = await showDatePicker(
                          context: context,
                          initialDate:
                              initialReminderDate.isBefore(firstReminderDate)
                              ? firstReminderDate
                              : initialReminderDate,
                          firstDate: firstReminderDate,
                          lastDate: DateTime(2030),
                          locale: const Locale('es', 'ES'),
                        );
                        if (d != null) setState(() => _proximaDosis = d);
                      },
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Próxima dosis',
                          prefixIcon: const Icon(
                            Icons.alarm_add_rounded,
                            size: 18,
                            color: AppColors.textTertiary,
                          ),
                          labelStyle: const TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _proximaDosis != null
                                    ? DateFormat(
                                        'dd/MM/yyyy',
                                        'es_MX',
                                      ).format(_proximaDosis!)
                                    : 'Sin recordatorio',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: _proximaDosis != null
                                      ? AppColors.textPrimary
                                      : AppColors.textTertiary,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.arrow_drop_down_rounded,
                              color: AppColors.textTertiary,
                            ),
                          ],
                        ),
                      ),
                    );

                    if (isNarrow) {
                      return Column(
                        children: [
                          fechaAplicacionField,
                          const SizedBox(height: AppSpacing.s12),
                          proximaDosisField,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: fechaAplicacionField),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(child: proximaDosisField),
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
                        foregroundColor: AppColors.textTertiary,
                        padding: const EdgeInsets.only(top: 4),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.s16),

                TextFormField(
                  controller: _obsCtrl,
                  decoration: InputDecoration(
                    labelText: 'Notas / Lote',
                    prefixIcon: const Icon(
                      Icons.note_alt_outlined,
                      size: 18,
                      color: AppColors.textTertiary,
                    ),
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
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }

  Future<void> _guardarLote() async {
    if (_isLoading) return;
    if (!(_formKey.currentState?.validate() ?? true)) return;
    if (_productoCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un medicamento')),
      );
      return;
    }
    final selectedIds = ref.read(_batchSelectionProvider);
    if (selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona al menos un animal')),
      );
      return;
    }
    if (_proximaDosis != null) {
      final firstReminderDate = DateTime(_fecha.year, _fecha.month, _fecha.day);
      if (_proximaDosis!.isBefore(firstReminderDate)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'La próxima dosis no puede ser antes de la aplicación',
            ),
          ),
        );
        return;
      }
    }
    setState(() => _isLoading = true);
    try {
      final eventoIds = await ref
          .read(saludRepositoryProvider)
          .registrarEventoLote(
            ganadoIds: selectedIds.toList(),
            fecha: _fecha,
            tipo: _tipo,
            producto: _productoCtrl.text,
            medicamentoId: _selectedMedicamento?.id,
            dosis: _dosisCtrl.text.isEmpty ? null : _dosisCtrl.text,
            observaciones: _obsCtrl.text.isEmpty ? null : _obsCtrl.text,
            proximaDosis: _proximaDosis,
          );

      if (_proximaDosis != null && mounted) {
        var programadoAlMenosUno = false;
        for (final eventoId in eventoIds) {
          final ok = await NotificationService.programar(
            id: eventoId,
            titulo: 'Recordatorio: ${_productoCtrl.text}',
            cuerpo: 'Aplicación programada para hoy',
            fecha: _proximaDosis!,
          );
          if (ok) {
            programadoAlMenosUno = true;
          }
        }
        if (!programadoAlMenosUno && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Aplicación registrada (la fecha ya pasó, sin recordatorio)',
              ),
            ),
          );
        }
      }

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Aplicado a ${selectedIds.length} animales')),
        );
      }
    } catch (e, st) {
      AppLogger.error(e, st, 'Salud.registrarLote');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ocurrió un error. Intenta de nuevo.')),
        );
      }
    }
  }
}

// ─── Animal card ─────────────────────────────────────────────────────────────
class _AnimalCard extends ConsumerWidget {
  const _AnimalCard({required super.key, required this.animal});
  final GanadoData animal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSelected = ref.watch(
      _batchSelectionProvider.select((set) => set.contains(animal.id)),
    );

    return GestureDetector(
      onTap: () => ref.read(_batchSelectionProvider.notifier).toggle(animal.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isSelected ? 0.06 : 0.03),
              blurRadius: isSelected ? 12 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GanadoImage(
                      imagenUrl: animal.imagenUrl,
                      sexo: animal.sexo,
                      isCircle: false,
                      size: 200,
                    ),
                    if (isSelected)
                      ColoredBox(
                        color: AppColors.accent.withValues(alpha: 0.25),
                        child: const Center(
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            radius: 18,
                            child: Icon(
                              Icons.check_rounded,
                              color: AppColors.accent,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                color: isSelected
                    ? AppColors.accent.withValues(alpha: 0.06)
                    : AppColors.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      animal.numeroArete ?? 'Sin Arete',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      animal.nombre ?? animal.tipo,
                      style: const TextStyle(fontSize: 12, color: AppColors.textTertiary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Bottom bar ───────────────────────────────────────────────────────────────
class _BatchBottomBar extends ConsumerWidget {
  const _BatchBottomBar({
    required this.step,
    required this.isLoading,
    required this.onContinue,
    required this.onSave,
    this.onBack,
  });

  final int step;
  final bool isLoading;
  final VoidCallback onContinue;
  final VoidCallback onSave;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(_batchSelectionProvider.select((s) => s.length));
    final enabled = count > 0 && !isLoading;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: onBack,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textTertiary,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                child: const Text(
                  'Atrás',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
          ],
          Expanded(
            child: SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: enabled ? (step == 1 ? onContinue : onSave) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.border,
                  disabledForegroundColor: AppColors.textTertiary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                child: isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: Semantics(
                          label: 'Cargando',
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        ),
                      )
                    : Text(
                        step == 1
                            ? 'Continuar ($count seleccionados)'
                            : 'Aplicar a $count Animales',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
