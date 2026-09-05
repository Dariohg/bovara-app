import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../domain/produccion_input_utils.dart';
import '../providers/produccion_provider.dart';

class MilkProductionWidget extends ConsumerStatefulWidget {
  final int ganadoId;
  final bool isEditable;

  const MilkProductionWidget({
    super.key,
    required this.ganadoId,
    this.isEditable = true,
  });

  @override
  ConsumerState<MilkProductionWidget> createState() =>
      _MilkProductionWidgetState();
}

class _MilkProductionWidgetState extends ConsumerState<MilkProductionWidget> {
  static const int _pageSize = 30;
  int _visibleCount = _pageSize;
  int? _selectedLactanciaId;

  @override
  void didUpdateWidget(covariant MilkProductionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ganadoId != widget.ganadoId) {
      _visibleCount = _pageSize;
      _selectedLactanciaId = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ganadoId = widget.ganadoId;
    final isEditable = widget.isEditable;
    final lactanciasAsync = ref.watch(lactanciasLecheProvider(ganadoId));
    final criasAsync = ref.watch(criasLactanciaProvider(ganadoId));
    final crias = _sortCriasForUi(
      criasAsync.valueOrNull ?? const <GanadoData>[],
    );
    final lactanciaAsync = ref.watch(
      lactanciaDataProvider((
        ganadoId: ganadoId,
        lactanciaId: _selectedLactanciaId,
      )),
    );
    final canShowChart = lactanciaAsync.maybeWhen(
      data: (data) => data.registrosCiclo.length >= 2,
      orElse: () => false,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 430;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Producción de Leche',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Cada ciclo de lactancia corresponde a una cría.',
                  style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
                ),
                const SizedBox(height: AppSpacing.s8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (canShowChart)
                      _HeaderAction(
                        icon: Icons.show_chart_rounded,
                        label: compact ? 'Ver gráfica' : 'Gráfica',
                        onTap: () => context.push(
                          Routes.buildMilkChart(
                            ganadoId,
                            lactanciaId:
                                lactanciaAsync.valueOrNull?.lactanciaId,
                          ),
                        ),
                      ),
                    if (isEditable)
                      _HeaderAction(
                        icon: Icons.add_rounded,
                        label: compact ? 'Nueva ordeña' : 'Registrar',
                        filled: true,
                        onTap: () => _showAddDialog(context, ref),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s8),
                lactanciasAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (lactancias) {
                    if (lactancias.isEmpty) return const SizedBox.shrink();
                    final selected = _resolveSelectedLactancia(lactancias);
                    final selectedLabel = _lactanciaDisplayLabel(
                      selected,
                      crias,
                    );
                    final inicio = DateFormat(
                      'dd/MM/yyyy',
                      'es_MX',
                    ).format(selected.fechaInicio);
                    final estado = selected.estado == 'activa'
                        ? 'En curso'
                        : 'Cerrado';
                    final fin = selected.fechaFin == null
                        ? null
                        : DateFormat('dd/MM/yyyy', 'es_MX').format(selected.fechaFin!);
                    return InkWell(
                      onTap: () => _openLactanciasSheet(ref, lactancias),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF1565C0,
                                ).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(AppRadius.sm),
                              ),
                              child: const Icon(
                                Icons.history_rounded,
                                size: 16,
                                color: AppColors.tipoToro,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cría: $selectedLabel | Inicio: $inicio',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: AppColors.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    fin == null
                                        ? 'Estado: $estado'
                                        : 'Estado: $estado | Fin: $fin',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textTertiary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeOutCubic,
          child: lactanciaAsync.when(
            loading: () => Center(
              key: const ValueKey('milk_loading'),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Semantics(
                  label: 'Cargando',
                  child: CircularProgressIndicator(
                    color: AppColors.accent,
                    strokeWidth: 2,
                  ),
                ),
              ),
            ),
            error: (_, __) => const Text(
              'Ocurrió un error. Intenta de nuevo.',
              key: ValueKey('milk_error'),
            ),
            data: (lactanciaData) {
              final lista = lactanciaData.registrosCiclo;
              final total = lista.length;
              final visibleCount = total < _visibleCount
                  ? total
                  : _visibleCount;
              final visibleLista = lista
                  .take(visibleCount)
                  .toList(growable: false);
              final hasMore = total > visibleCount;
              final canCollapse = visibleCount > _pageSize && total > _pageSize;
              final hasLactancia = lactanciaData.lactanciaId != null;
              final lactancias =
                  lactanciasAsync.valueOrNull ?? const <Lactancia>[];
              Lactancia? lactanciaSeleccionada;
              if (lactanciaData.lactanciaId != null) {
                for (final lactancia in lactancias) {
                  if (lactancia.id == lactanciaData.lactanciaId) {
                    lactanciaSeleccionada = lactancia;
                    break;
                  }
                }
              }
              final nombreCiclo = lactanciaSeleccionada == null
                  ? lactanciaData.nombreCria
                  : _lactanciaDisplayLabel(lactanciaSeleccionada, crias);

              if (lista.isEmpty) {
                return Container(
                  key: const ValueKey('milk_empty'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Text(
                        hasLactancia
                            ? 'Sin ordeñas registradas en esta lactancia.'
                            : 'Sin registros de ordeña.',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (hasLactancia)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'Cría del ciclo: $nombreCiclo',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.accent,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      if (isEditable) ...[
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: () => _showAddDialog(context, ref),
                          icon: const Icon(Icons.add_rounded, size: 16),
                          label: const Text('Registrar primera ordeña'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }

              final promedio =
                  lista.map((e) => e.litros).reduce((a, b) => a + b) /
                  lista.length;
              final diasOrde = lista
                  .map(
                    (e) => DateTime(e.fecha.year, e.fecha.month, e.fecha.day),
                  )
                  .toSet()
                  .length;

              return Column(
                key: const ValueKey('milk_data'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasLactancia)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF2E7D32,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.child_care_rounded,
                              size: 12,
                              color: AppColors.accent,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Cría del ciclo: $nombreCiclo',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: AppColors.accent.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem(
                          label: 'Promedio',
                          value: '${NumberFormat('#,##0.0', 'es_MX').format(promedio)} L',
                        ),
                        _Divider(),
                        _StatItem(label: 'Días ordeñados', value: '$diasOrde'),
                        _Divider(),
                        _StatItem(
                          label: 'Última',
                          value: '${lista.first.litros} L',
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 114,
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      scrollDirection: Axis.horizontal,
                      itemCount: visibleLista.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final item = visibleLista[index];
                        return Stack(
                          children: [
                            Container(
                              width: 104,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                border: Border.all(
                                  color: AppColors.border,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF1565C0,
                                      ).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(AppRadius.sm),
                                    ),
                                    child: const Icon(
                                      Icons.water_drop_outlined,
                                      color: AppColors.tipoToro,
                                      size: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${item.litros} L',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                      color: AppColors.textPrimary,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  Text(
                                    DateFormat('dd/MM', 'es_MX').format(item.fecha),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isEditable)
                              Positioned(
                                top: 2,
                                left: 2,
                                child: InkWell(
                                  onTap: () =>
                                      _showEditDialog(context, ref, item),
                                  borderRadius: BorderRadius.circular(AppRadius.sm),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.edit_outlined,
                                      size: 14,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ),
                              ),
                            if (isEditable)
                              Positioned(
                                top: 2,
                                right: 2,
                                child: InkWell(
                                  onTap: () =>
                                      _confirmDelete(context, ref, item.id),
                                  borderRadius: BorderRadius.circular(AppRadius.sm),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 14,
                                      color: Colors.grey.shade400,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                  if (hasMore || canCollapse)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        children: [
                          if (hasMore)
                            TextButton(
                              onPressed: () =>
                                  setState(() => _visibleCount += _pageSize),
                              child: Text(
                                'Mostrar ${_pageSize.clamp(1, total - visibleCount)} más',
                              ),
                            ),
                          if (canCollapse)
                            TextButton(
                              onPressed: () =>
                                  setState(() => _visibleCount = _pageSize),
                              child: const Text('Ver menos'),
                            ),
                          const Spacer(),
                          Text(
                            'Mostrando $visibleCount de $total ordeñas',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Lactancia _resolveSelectedLactancia(List<Lactancia> lactancias) {
    for (final l in lactancias) {
      if (_selectedLactanciaId != null && l.id == _selectedLactanciaId) {
        return l;
      }
    }
    return lactancias.firstWhere(
      (l) => l.estado == 'activa',
      orElse: () => lactancias.first,
    );
  }

  String _lactanciaRango(Lactancia l) {
    final start = DateFormat('dd/MM/yyyy', 'es_MX').format(l.fechaInicio);
    if (l.fechaFin == null) return 'Desde $start';
    final end = DateFormat('dd/MM/yyyy', 'es_MX').format(l.fechaFin!);
    return '$start - $end';
  }

  Future<void> _openLactanciasSheet(
    WidgetRef ref,
    List<Lactancia> lactancias,
  ) async {
    final crias = _sortCriasForUi(
      ref.read(criasLactanciaProvider(widget.ganadoId)).valueOrNull ??
          const <GanadoData>[],
    );
    Lactancia? lactanciaActiva;
    for (final l in lactancias) {
      if (l.estado == 'activa') {
        lactanciaActiva = l;
        break;
      }
    }
    final result = await showModalBottomSheet<Object?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.72,
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.s8),
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textDisabled,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Ciclos de lactancia',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () => Navigator.of(ctx).pop('__nueva__'),
                          icon: const Icon(Icons.add_rounded, size: 16),
                          label: const Text('Iniciar ciclo'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                        if (lactanciaActiva != null)
                          OutlinedButton.icon(
                            onPressed: () => Navigator.of(
                              ctx,
                            ).pop('__cerrar__:${lactanciaActiva!.id}'),
                            icon: const Icon(
                              Icons.stop_circle_outlined,
                              size: 16,
                            ),
                            label: const Text('Terminar ciclo activo'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.warning,
                              side: const BorderSide(color: Color(0xFFFDE68A)),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (lactanciaActiva == null)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'No hay ciclo activo.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.separated(
                    itemCount: lactancias.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (ctx, i) {
                      final l = lactancias[i];
                      final selected =
                          l.id == _selectedLactanciaId ||
                          (_selectedLactanciaId == null &&
                              l.estado == 'activa');
                      return ListTile(
                        title: Text(
                          _lactanciaDisplayLabel(l, crias),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${l.estado == 'activa' ? 'En curso' : 'Cerrado'} • ${_lactanciaRango(l)}',
                        ),
                        trailing: selected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.accent,
                              )
                            : null,
                        onTap: () => Navigator.of(ctx).pop(l.id),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (result == null || !mounted) return;
    if (result == '__nueva__') {
      await _showCreateLactanciaDialog(ref);
      return;
    }
    if (result is String && result.startsWith('__cerrar__:')) {
      final id = int.tryParse(result.substring('__cerrar__:'.length));
      if (id == null) return;
      Lactancia? lactancia;
      for (final l in lactancias) {
        if (l.id == id) {
          lactancia = l;
          break;
        }
      }
      if (lactancia == null) return;
      await _showCloseLactanciaDialog(ref, lactancia);
      return;
    }
    if (result is int) {
      setState(() {
        _selectedLactanciaId = result;
        _visibleCount = _pageSize;
      });
    }
  }

  Future<void> _showCreateLactanciaDialog(WidgetRef ref) async {
    final notaCtrl = TextEditingController();
    final crias = _sortCriasForUi(
      ref.read(criasLactanciaProvider(widget.ganadoId)).valueOrNull ??
          const <GanadoData>[],
    );
    int? selectedCriaId = crias.isEmpty ? null : crias.first.id;
    var fecha = DateTime.now();
    var saving = false;
    final createdId = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Iniciar ciclo de lactancia'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int?>(
                  initialValue: selectedCriaId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Cría asociada',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      child: Text('Sin cría asignada'),
                    ),
                    ...crias.map(
                      (cria) => DropdownMenuItem<int?>(
                        value: cria.id,
                        child: Text(_criaDisplayLabel(cria)),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setDialogState(() => selectedCriaId = value);
                  },
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_outlined, size: 20),
                  title: const Text('Fecha de inicio'),
                  subtitle: Text(DateFormat('dd/MM/yyyy', 'es_MX').format(fecha)),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: fecha,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setDialogState(() => fecha = picked);
                  },
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: notaCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Nota (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: saving ? null : () async {
                setDialogState(() => saving = true);
                try {
                  GanadoData? criaSeleccionada;
                  if (selectedCriaId != null) {
                    for (final cria in crias) {
                      if (cria.id == selectedCriaId) {
                        criaSeleccionada = cria;
                        break;
                      }
                    }
                  }
                  final id = await ref
                      .read(produccionRepositoryProvider)
                      .iniciarLactanciaManual(
                        ganadoId: widget.ganadoId,
                        fechaInicio: fecha,
                        criaId: selectedCriaId,
                        nombreReferencia: criaSeleccionada == null
                            ? 'Ciclo de lactancia'
                            : _criaDisplayLabel(criaSeleccionada),
                        notas: notaCtrl.text.trim(),
                      );
                  if (!ctx.mounted) return;
                  Navigator.of(ctx).pop(id);
                } catch (_) {
                  setDialogState(() => saving = false);
                  if (!mounted) return;
                  SnackbarUtils.showError(
                    context,
                    'No se pudo iniciar el ciclo',
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Iniciar'),
            ),
          ],
        ),
      ),
    );
    notaCtrl.dispose();
    if (createdId != null && mounted) {
      setState(() {
        _selectedLactanciaId = createdId;
        _visibleCount = _pageSize;
      });
      SnackbarUtils.showSuccess(context, 'Ciclo iniciado');
    }
  }

  Future<void> _showCloseLactanciaDialog(
    WidgetRef ref,
    Lactancia lactancia,
  ) async {
    var fechaCierre = DateTime.now();
    if (fechaCierre.isBefore(lactancia.fechaInicio)) {
      fechaCierre = lactancia.fechaInicio;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Terminar ciclo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _lactanciaDisplayLabel(
                  lactancia,
                  _sortCriasForUi(
                    ref
                            .read(criasLactanciaProvider(widget.ganadoId))
                            .valueOrNull ??
                        const <GanadoData>[],
                  ),
                ),
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_rounded, size: 20),
                title: const Text('Fecha de cierre'),
                subtitle: Text(DateFormat('dd/MM/yyyy', 'es_MX').format(fechaCierre)),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: fechaCierre,
                    firstDate: lactancia.fechaInicio,
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setDialogState(() => fechaCierre = picked);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.s4),
              const Text(
                'Después podrás iniciar otro ciclo cuando lo necesites.',
                style: TextStyle(fontSize: 11, color: AppColors.textTertiary),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.warning,
                foregroundColor: Colors.white,
              ),
              child: const Text('Terminar ciclo'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    try {
      await ref
          .read(produccionRepositoryProvider)
          .cerrarLactancia(lactanciaId: lactancia.id, fechaFin: fechaCierre);
      if (!mounted) return;
      setState(() {
        if (_selectedLactanciaId == lactancia.id) {
          _selectedLactanciaId = null;
        }
      });
      SnackbarUtils.showSuccess(context, 'Ciclo terminado');
    } catch (_) {
      if (!mounted) return;
      SnackbarUtils.showError(context, 'No se pudo terminar el ciclo');
    }
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final litrosCtrl = TextEditingController();
    var fecha = DateTime.now();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final parsed = parseLitrosInput(litrosCtrl.text);
          final errorText = litrosCtrl.text.trim().isEmpty
              ? null
              : (isLitrosValid(parsed) ? null : litrosValidationMessage());
          return AlertDialog(
            title: const Text('Registrar Ordeña'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: litrosCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    autofocus: true,
                    onChanged: (_) => setDialogState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Litros',
                      suffixText: 'L',
                      border: const OutlineInputBorder(),
                      errorText: errorText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.calendar_today_outlined,
                      size: 20,
                    ),
                    title: const Text('Fecha'),
                    subtitle: Text(DateFormat('dd/MM/yyyy', 'es_MX').format(fecha)),
                    trailing: const Icon(
                      Icons.edit_calendar_outlined,
                      size: 20,
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: fecha,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                        helpText: 'Selecciona fecha de ordeña',
                      );
                      if (picked != null) {
                        setDialogState(() => fecha = picked);
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final val = parseLitrosInput(litrosCtrl.text);
                  if (isLitrosValid(val)) {
                    try {
                      await ref
                          .read(produccionRepositoryProvider)
                          .registrarOrde(widget.ganadoId, val!, fecha);
                      if (!context.mounted) return;
                      Navigator.pop(ctx);
                      SnackbarUtils.showSuccess(context, 'Ordeña registrada');
                    } catch (_) {
                      if (!context.mounted) return;
                      SnackbarUtils.showError(
                        context,
                        'Error al registrar ordeña',
                      );
                    }
                  } else {
                    setDialogState(() {});
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    WidgetRef ref,
    ProduccionLecheData item,
  ) {
    final litrosCtrl = TextEditingController(
      text: item.litros.toStringAsFixed(
        item.litros.truncateToDouble() == item.litros ? 0 : 1,
      ),
    );
    var fecha = item.fecha;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final parsed = parseLitrosInput(litrosCtrl.text);
          final errorText = litrosCtrl.text.trim().isEmpty
              ? null
              : (isLitrosValid(parsed) ? null : litrosValidationMessage());
          return AlertDialog(
            title: const Text('Editar ordeña'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: litrosCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    autofocus: true,
                    onChanged: (_) => setDialogState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Litros',
                      suffixText: 'L',
                      border: const OutlineInputBorder(),
                      errorText: errorText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.calendar_today_outlined,
                      size: 20,
                    ),
                    title: const Text('Fecha'),
                    subtitle: Text(DateFormat('dd/MM/yyyy', 'es_MX').format(fecha)),
                    trailing: const Icon(
                      Icons.edit_calendar_outlined,
                      size: 20,
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: fecha,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                        helpText: 'Selecciona fecha de ordeña',
                      );
                      if (picked != null) {
                        setDialogState(() => fecha = picked);
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final litros = parseLitrosInput(litrosCtrl.text);
                  if (!isLitrosValid(litros)) {
                    setDialogState(() {});
                    return;
                  }
                  try {
                    await ref
                        .read(produccionRepositoryProvider)
                        .actualizarRegistro(
                          id: item.id,
                          litros: litros!,
                          fecha: fecha,
                        );
                    if (!context.mounted) return;
                    Navigator.pop(ctx);
                    SnackbarUtils.showSuccess(context, 'Ordeña actualizada');
                  } catch (_) {
                    if (!context.mounted) return;
                    SnackbarUtils.showError(
                      context,
                      'Error al actualizar ordeña',
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar'),
        content: const Text('¿Borrar esta ordeña?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref
                    .read(produccionRepositoryProvider)
                    .eliminarRegistro(id);
              } catch (_) {
                if (context.mounted) {
                  SnackbarUtils.showError(context, 'Error al eliminar');
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  List<GanadoData> _sortCriasForUi(List<GanadoData> crias) {
    final sorted = List<GanadoData>.from(crias);
    sorted.sort((a, b) {
      final hasA = a.fechaNacimiento != null;
      final hasB = b.fechaNacimiento != null;
      if (hasA && hasB) {
        return b.fechaNacimiento!.compareTo(a.fechaNacimiento!);
      }
      if (hasA) return -1;
      if (hasB) return 1;
      return b.fechaRegistro.compareTo(a.fechaRegistro);
    });
    return sorted;
  }

  String _criaDisplayLabel(GanadoData cria) {
    final nombre = cria.nombre?.trim() ?? '';
    final arete = cria.numeroArete?.trim() ?? '';
    if (nombre.isNotEmpty && arete.isNotEmpty) return '$nombre (#$arete)';
    if (nombre.isNotEmpty) return nombre;
    if (arete.isNotEmpty) return '#$arete';
    return 'Cría sin identificar';
  }

  GanadoData? _inferCriaPorFecha(List<GanadoData> crias, DateTime fechaInicio) {
    if (crias.isEmpty) return null;
    int diffDays(DateTime a, DateTime b) {
      final aa = DateTime(a.year, a.month, a.day);
      final bb = DateTime(b.year, b.month, b.day);
      return aa.difference(bb).inDays.abs();
    }

    final conFecha = crias.where((c) => c.fechaNacimiento != null).toList();
    if (conFecha.isEmpty) return crias.first;
    conFecha.sort((a, b) {
      final ad = diffDays(fechaInicio, a.fechaNacimiento!);
      final bd = diffDays(fechaInicio, b.fechaNacimiento!);
      return ad.compareTo(bd);
    });
    return conFecha.first;
  }

  String _lactanciaDisplayLabel(Lactancia lactancia, List<GanadoData> crias) {
    if (lactancia.criaId != null) {
      for (final cria in crias) {
        if (cria.id == lactancia.criaId) {
          return _criaDisplayLabel(cria);
        }
      }
    }
    final inferida = _inferCriaPorFecha(crias, lactancia.fechaInicio);
    if (inferida != null) return _criaDisplayLabel(inferida);

    final nombreRef = lactancia.nombreReferencia.trim();
    if (nombreRef.isEmpty) return 'Ciclo sin cría asignada';
    if (nombreRef.toLowerCase().contains('histórica')) {
      return 'Ciclo sin cría asignada';
    }
    return nombreRef;
  }
}

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  const _HeaderAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    if (filled) {
      return FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 16),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          visualDensity: VisualDensity.compact,
        ),
      );
    }

    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.accent,
        side: const BorderSide(color: Color(0xFFB7D9BB)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textTertiary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: AppColors.accent.withValues(alpha: 0.2),
    );
  }
}
