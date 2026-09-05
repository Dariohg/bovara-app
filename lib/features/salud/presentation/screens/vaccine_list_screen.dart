import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/database/app_database.dart';
import '../../data/salud_repository.dart';
import '../providers/salud_provider.dart';
import '../providers/medicamentos_provider.dart';
import '../widgets/medicamento_selector_widget.dart';
import '../../../ganado/presentation/widgets/full_screen_image_dialog.dart';
import '../../../../core/theme/app_theme.dart';
import 'vaccine_report_constants.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// VaccineListScreen — Historial y Reportes
// ═══════════════════════════════════════════════════════════════════════════════

class VaccineListScreen extends ConsumerStatefulWidget {
  const VaccineListScreen({super.key});

  @override
  ConsumerState<VaccineListScreen> createState() => _VaccineListScreenState();
}

class _VaccineListScreenState extends ConsumerState<VaccineListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _tabs = const ['Vacuna', 'Desparasitación', 'Vitamina', 'Tratamiento'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kVrBg,
      appBar: AppBar(
        backgroundColor: kVrBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Historial y Reportes',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: kVrPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(49),
          child: Column(
            children: [
              Container(height: 1, color: kVrBorder),
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: _tabs.map((t) {
                  final color = kVrTipoColors[t] ?? kVrAccent;
                  return Tab(
                    child: Text(
                      t,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: color,
                      ),
                    ),
                  );
                }).toList(),
                labelColor: kVrAccent,
                unselectedLabelColor: kVrSec,
                indicatorColor: kVrAccent,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((tipo) => _ProductList(tipoFilter: tipo)).toList(),
      ),
    );
  }
}

// ─── Lista de productos por tipo ──────────────────────────────────────────────
class _ProductList extends ConsumerStatefulWidget {
  final String tipoFilter;
  const _ProductList({required this.tipoFilter});

  @override
  ConsumerState<_ProductList> createState() => _ProductListState();
}

class _ProductListState extends ConsumerState<_ProductList> {
  static const int _pageSize = 40;
  int _visibleCount = _pageSize;

  @override
  void didUpdateWidget(covariant _ProductList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tipoFilter != widget.tipoFilter) {
      _visibleCount = _pageSize;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tipoFilter = widget.tipoFilter;
    final listAsync = ref.watch(reporteLotesProvider(tipoFilter));
    final color = kVrTipoColors[tipoFilter] ?? kVrAccent;
    final icon = kVrTipoIcons[tipoFilter] ?? Icons.medical_services_outlined;

    return listAsync.when(
      loading: () => Center(
        child: Semantics(label: 'Cargando', child: CircularProgressIndicator(color: kVrAccent, strokeWidth: 2)),
      ),
      error: (_, __) =>
          const Center(child: Text('Ocurrió un error. Intenta de nuevo.')),
      data: (lotes) {
        if (lotes.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.xxl),
                  ),
                  child: Icon(icon, color: color, size: 30),
                ),
                const SizedBox(height: 14),
                Text(
                  'No hay lotes de $tipoFilter',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: kVrPrimary,
                  ),
                ),
              ],
            ),
          );
        }

        final medicamentosAsync = ref.watch(medicamentosProvider).valueOrNull;
        final medImageById = <int, String?>{};
        final medDescById = <int, String?>{};
        if (medicamentosAsync != null) {
          final meds = medicamentosAsync;
          for (final m in meds) {
            medImageById[m.id] = m.imagenUrl;
            medDescById[m.id] = m.descripcion;
          }
        }

        final total = lotes.length;
        final visibleCount = total < _visibleCount ? total : _visibleCount;
        final visibles = lotes.take(visibleCount).toList(growable: false);
        final hasMore = total > visibleCount;
        final canCollapse = visibleCount > _pageSize && total > _pageSize;

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                itemCount: visibles.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final lote = visibles[index];
                  final imagenUrl = lote.medicamentoId != null
                      ? medImageById[lote.medicamentoId!]
                      : null;
                  return _LoteTile(
                    lote: lote,
                    imagenUrl: imagenUrl,
                    descripcionCatalogo: lote.medicamentoId != null
                        ? medDescById[lote.medicamentoId!]
                        : null,
                    color: color,
                    icon: icon,
                    onImageTap: (imagenUrl != null && imagenUrl.isNotEmpty)
                        ? () => showDialog(
                            context: context,
                            builder: (_) =>
                                FullScreenImageDialog(imagePath: imagenUrl),
                          )
                        : null,
                    onTap: () async {
                      final changed = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => _LoteDetailScreen(lote: lote),
                        ),
                      );
                      if (changed == true && mounted) {
                        ref.invalidate(reporteLotesProvider(tipoFilter));
                      }
                    },
                    onEdit: () => _editarLote(lote),
                    onDelete: () => _eliminarLote(lote),
                  );
                },
              ),
            ),
            if (hasMore || canCollapse)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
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
                      'Mostrando $visibleCount de $total',
                      style: const TextStyle(
                        fontSize: 11,
                        color: kVrSec,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _editarLote(SaludLoteResumen lote) async {
    final dosisCtrl = TextEditingController(text: lote.dosis ?? '');
    final obsCtrl = TextEditingController(text: lote.observaciones ?? '');
    var tipo = lote.tipo;
    var fecha = lote.fecha;
    var proxima = lote.proximaDosis;
    var medicamentoId = lote.medicamentoId;
    var producto = lote.producto;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kVrBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return SafeArea(
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(bottom: bottomInset),
              child: SizedBox(
                height: MediaQuery.of(ctx).size.height * 0.82,
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textDisabled,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 12, 16, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Editar lote',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: kVrPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Container(
                          decoration: BoxDecoration(
                            color: kVrSurface,
                            borderRadius: BorderRadius.circular(AppRadius.xl),
                            border: Border.all(color: kVrBorder),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              DropdownButtonFormField<String>(
                                initialValue: tipo,
                                decoration: const InputDecoration(
                                  labelText: 'Tipo',
                                  border: OutlineInputBorder(),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'Vacuna',
                                    child: Text('Vacuna'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Desparasitación',
                                    child: Text('Desparasitación'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Vitamina',
                                    child: Text('Vitamina'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Tratamiento',
                                    child: Text('Tratamiento'),
                                  ),
                                ],
                                onChanged: (v) =>
                                    setLocal(() => tipo = v ?? tipo),
                              ),
                              const SizedBox(height: 10),
                              InkWell(
                                onTap: () async {
                                  final med = await showMedicamentoSelector(
                                    context,
                                    ref,
                                  );
                                  if (med == null) return;
                                  setLocal(() {
                                    medicamentoId = med.id;
                                    producto = med.nombre;
                                  });
                                },
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Medicamento',
                                    border: OutlineInputBorder(),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          producto,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const Icon(Icons.edit_outlined, size: 18),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              InkWell(
                                onTap: () async {
                                  final d = await showDatePicker(
                                    context: context,
                                    initialDate: fecha,
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime.now(),
                                  );
                                  if (d != null) setLocal(() => fecha = d);
                                },
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Fecha de aplicación',
                                    border: OutlineInputBorder(),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          DateFormat(
                                            'dd/MM/yyyy',
                                            'es_MX',
                                          ).format(fecha),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.event_rounded,
                                        size: 18,
                                        color: kVrSec,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              InkWell(
                                onTap: () async {
                                  final first = DateTime(
                                    fecha.year,
                                    fecha.month,
                                    fecha.day,
                                  );
                                  final d = await showDatePicker(
                                    context: context,
                                    initialDate:
                                        proxima == null ||
                                            proxima!.isBefore(first)
                                        ? first
                                        : proxima!,
                                    firstDate: first,
                                    lastDate: DateTime(2030),
                                  );
                                  if (d != null) setLocal(() => proxima = d);
                                },
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Próxima dosis',
                                    border: OutlineInputBorder(),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          proxima == null
                                              ? 'Sin recordatorio'
                                              : DateFormat(
                                                  'dd/MM/yyyy',
                                                  'es_MX',
                                                ).format(proxima!),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.schedule_rounded,
                                        size: 18,
                                        color: kVrSec,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () =>
                                      setLocal(() => proxima = null),
                                  child: const Text('Quitar recordatorio'),
                                ),
                              ),
                              TextField(
                                controller: dosisCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Dosis',
                                  suffixText: 'ml',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: obsCtrl,
                                maxLines: 3,
                                decoration: const InputDecoration(
                                  labelText: 'Observaciones',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                      decoration: const BoxDecoration(
                        color: kVrSurface,
                        border: Border(top: BorderSide(color: kVrBorder)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: kVrBorder),
                                foregroundColor: kVrSec,
                              ),
                              child: const Text('Cancelar'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kVrAccent,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Guardar'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    if (ok != true) {
      dosisCtrl.dispose();
      obsCtrl.dispose();
      return;
    }

    if (producto.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un medicamento')),
      );
      dosisCtrl.dispose();
      obsCtrl.dispose();
      return;
    }

    final updated = await ref
        .read(saludRepositoryProvider)
        .actualizarLote(
          lote: lote,
          fecha: fecha,
          tipo: tipo,
          producto: producto,
          medicamentoId: medicamentoId,
          dosis: dosisCtrl.text.trim(),
          observaciones: obsCtrl.text.trim(),
          proximaDosis: proxima,
        );
    dosisCtrl.dispose();
    obsCtrl.dispose();

    if (!mounted) return;
    ref.invalidate(reporteLotesProvider(widget.tipoFilter));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Lote actualizado ($updated registros)')),
    );
  }

  Future<void> _eliminarLote(SaludLoteResumen lote) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar lote'),
        content: Text(
          'Se eliminarán ${lote.totalAnimales} registros de "${lote.producto}".\n\n¿Continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final deleted = await ref.read(saludRepositoryProvider).eliminarLote(lote);
    if (!mounted) return;
    ref.invalidate(reporteLotesProvider(widget.tipoFilter));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Lote eliminado ($deleted registros)')),
    );
  }
}

class _LoteTile extends StatelessWidget {
  final SaludLoteResumen lote;
  final String? imagenUrl;
  final String? descripcionCatalogo;
  final Color color;
  final IconData icon;
  final VoidCallback? onImageTap;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _LoteTile({
    required this.lote,
    required this.imagenUrl,
    required this.descripcionCatalogo,
    required this.color,
    required this.icon,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    this.onImageTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: kVrSurface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: kVrBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            GestureDetector(
              onTap: onImageTap,
              child: _ProductAvatar(
                imagenUrl: imagenUrl,
                color: color,
                icon: icon,
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lote.producto,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: kVrPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${DateFormat('dd/MM/yyyy', 'es_MX').format(lote.fecha)} • ${lote.totalAnimales} animales',
                    style: const TextStyle(fontSize: 12, color: kVrSec),
                  ),
                  if ((lote.dosis ?? '').trim().isNotEmpty ||
                      (lote.proximaDosis != null))
                    Text(
                      [
                        if ((lote.dosis ?? '').trim().isNotEmpty)
                          'Dosis: ${lote.dosis} ml',
                        if (lote.proximaDosis != null)
                          'Próxima: ${DateFormat('dd/MM/yyyy', 'es_MX').format(lote.proximaDosis!)}',
                      ].join(' • '),
                      style: const TextStyle(fontSize: 11, color: kVrMuted),
                    ),
                  if ((descripcionCatalogo ?? '').trim().isNotEmpty)
                    Text(
                      descripcionCatalogo!.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: kVrMuted),
                    ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Editar lote')),
                PopupMenuItem(value: 'delete', child: Text('Eliminar lote')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LoteDetailScreen extends ConsumerWidget {
  final SaludLoteResumen lote;
  const _LoteDetailScreen({required this.lote});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final animalsAsync = ref.watch(reporteAnimalesLoteProvider(lote));
    return Scaffold(
      backgroundColor: kVrBg,
      appBar: AppBar(
        backgroundColor: kVrBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          lote.producto,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: animalsAsync.when(
        loading: () => Center(child: Semantics(label: 'Cargando', child: CircularProgressIndicator())),
        error: (_, __) =>
            const Center(child: Text('No se pudo cargar el detalle del lote')),
        data: (animales) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: _LoteSummaryCard(lote: lote),
                ),
              ),
              if (animales.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text('Sin animales en este lote')),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverList.builder(
                    itemCount: animales.length,
                    itemBuilder: (context, i) {
                      final a = animales[i];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i == animales.length - 1 ? 0 : 8,
                        ),
                        child: _LoteAnimalTile(animal: a),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _LoteSummaryCard extends StatelessWidget {
  final SaludLoteResumen lote;
  const _LoteSummaryCard({required this.lote});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: kVrSurface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: kVrBorder),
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
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: const BoxDecoration(
              color: AppColors.surfaceSub,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.xl),
              ),
              border: Border(bottom: BorderSide(color: kVrBorder)),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: kVrAccent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.vaccines_outlined,
                    color: kVrAccent,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${lote.tipo} • ${DateFormat('dd/MM/yyyy', 'es_MX').format(lote.fecha)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: kVrPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Animales aplicados: ${lote.totalAnimales}',
                  style: const TextStyle(fontSize: 12, color: kVrSec),
                ),
                if ((lote.dosis ?? '').trim().isNotEmpty)
                  Text(
                    'Dosis: ${lote.dosis} ml',
                    style: const TextStyle(fontSize: 12, color: kVrSec),
                  ),
                Text(
                  lote.proximaDosis == null
                      ? 'Sin próxima dosis'
                      : 'Próxima dosis: ${DateFormat('dd/MM/yyyy', 'es_MX').format(lote.proximaDosis!)}',
                  style: const TextStyle(fontSize: 12, color: kVrSec),
                ),
                if ((lote.observaciones ?? '').trim().isNotEmpty)
                  Text(
                    'Nota: ${lote.observaciones!.trim()}',
                    style: const TextStyle(fontSize: 12, color: kVrSec),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoteAnimalTile extends StatelessWidget {
  final GanadoData animal;
  const _LoteAnimalTile({required this.animal});

  @override
  Widget build(BuildContext context) {
    final imagePath = animal.imagenUrl?.trim() ?? '';
    final hasImage = imagePath.isNotEmpty;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: kVrSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: kVrBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  animal.numeroArete ?? 'Sin arete',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: kVrPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  animal.nombre?.trim().isNotEmpty == true
                      ? animal.nombre!.trim()
                      : 'Sin nombre • ${animal.tipo}',
                  style: const TextStyle(fontSize: 12, color: kVrSec),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: hasImage
                ? () => showDialog(
                    context: context,
                    builder: (_) => FullScreenImageDialog(imagePath: imagePath),
                  )
                : null,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                width: 58,
                height: 58,
                color: AppColors.border,
                child: hasImage
                    ? Image.file(
                        File(imagePath),
                        fit: BoxFit.cover,
                        cacheWidth: 174,
                        cacheHeight: 174,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.hide_image_outlined,
                          color: kVrMuted,
                        ),
                      )
                    : const Icon(
                        Icons.image_not_supported_outlined,
                        color: kVrMuted,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductAvatar extends StatelessWidget {
  final String? imagenUrl;
  final Color color;
  final IconData icon;
  const _ProductAvatar({
    required this.color,
    required this.icon,
    this.imagenUrl,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imagenUrl != null && imagenUrl!.isNotEmpty;
    if (hasImage) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Image.file(
          File(imagenUrl!),
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          cacheWidth: 144,
          cacheHeight: 144,
          errorBuilder: (_, __, ___) => _fallback(),
        ),
      );
    }
    return _fallback();
  }

  Widget _fallback() => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Icon(icon, color: color, size: 22),
  );
}
