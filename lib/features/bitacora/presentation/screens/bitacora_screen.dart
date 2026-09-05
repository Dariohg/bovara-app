import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/app_logger.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../data/bitacora_repository.dart';
import '../providers/bitacora_provider.dart';
import '../utils/smart_text_controller.dart';
import '../widgets/bitacora_viewer.dart';
import '../widgets/smart_editor_widget.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../../../core/widgets/skeleton_loading.dart';

class BitacoraScreen extends ConsumerStatefulWidget {
  const BitacoraScreen({super.key});

  @override
  ConsumerState<BitacoraScreen> createState() => _BitacoraScreenState();
}

class _BitacoraScreenState extends ConsumerState<BitacoraScreen> {
  static const int _pageSize = 40;
  int _visibleCount = _pageSize;
  bool _isCreating = false;
  int? _editingId;
  String _tipoFiltro = 'todas'; // todas | automaticas | manuales
  String _moduloFiltro = 'todos'; // todos | reproduccion | salud_lote | salida

  final _titleController = TextEditingController();
  final _smartController = SmartTextController();
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_refresh);
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {
      _visibleCount = _pageSize;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _smartController.dispose();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notasAsync = ref.watch(notasConOrigenStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Bitácora',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          if (!_isCreating)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => setState(() => _isCreating = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, color: Colors.white, size: 16),
                      SizedBox(width: AppSpacing.s4),
                      Text(
                        'Nueva',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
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
      body: (_isCreating || _editingId != null) ? _buildEditor() : _buildList(notasAsync),
    );
  }

  Widget _buildEditor() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        hintText: 'Título de la nota...',
                        border: InputBorder.none,
                        hintStyle: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    height: 1,
                    color: AppColors.border,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: 160,
                        maxHeight: 320,
                      ),
                      child: SmartEditorWidget(
                        controller: _smartController,
                        focusNode: _focusNode,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    _isCreating = false;
                    _editingId = null;
                    _titleController.clear();
                    _smartController.clear();
                  }),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textTertiary,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: _guardarNota,
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: Text(
                    _editingId != null ? 'Actualizar Nota' : 'Guardar Nota',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildList(AsyncValue<List<BitacoraListItem>> notasAsync) {
    return notasAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.only(top: 16),
        child: SkeletonList(count: 5),
      ),
      error: (_, __) => ErrorRetryWidget(
        message: 'No se pudo cargar la bitacora.',
        onRetry: () => ref.invalidate(notasConOrigenStreamProvider),
      ),
      data: (items) {
        if (items.isEmpty) {
          return _buildEmptyState(
            title: 'Sin notas registradas',
            subtitle: 'Toca "Nueva" para crear una entrada',
            icon: Icons.book_outlined,
          );
        }

        final filtradas = _filtrar(items);
        final totalFiltradas = filtradas.length;
        final visibleCount = totalFiltradas < _visibleCount
            ? totalFiltradas
            : _visibleCount;
        final visibles = filtradas.take(visibleCount).toList(growable: false);
        final hasMore = totalFiltradas > visibleCount;
        final canCollapse =
            visibleCount > _pageSize && totalFiltradas > _pageSize;
        return Column(
          children: [
            _buildFilters(items),
            Expanded(
              child: filtradas.isEmpty
                  ? _buildEmptyState(
                      title: 'Sin coincidencias',
                      subtitle:
                          'Ajusta filtros o limpia la búsqueda para ver más notas.',
                      icon: Icons.filter_alt_off_outlined,
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                            itemCount: visibles.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: AppSpacing.s12),
                            itemBuilder: (context, index) {
                              final item = visibles[index];
                              return _NoteCard(
                                item: item,
                                onDelete: () => _confirmDelete(item.nota.id),
                                onEdit: item.isAutomatica
                                    ? null
                                    : () => _startEdit(item.nota),
                              );
                            },
                          ),
                        ),
                        if (hasMore || canCollapse)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            color: AppColors.bg,
                            child: Row(
                              children: [
                                if (hasMore)
                                  TextButton(
                                    onPressed: () => setState(
                                      () => _visibleCount += _pageSize,
                                    ),
                                    child: Text(
                                      'Mostrar ${_pageSize.clamp(1, totalFiltradas - visibleCount)} más',
                                    ),
                                  ),
                                if (canCollapse)
                                  TextButton(
                                    onPressed: () => setState(
                                      () => _visibleCount = _pageSize,
                                    ),
                                    child: const Text('Ver menos'),
                                  ),
                                const Spacer(),
                                Text(
                                  'Mostrando $visibleCount de $totalFiltradas',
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
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilters(List<BitacoraListItem> items) {
    final total = items.length;
    final automaticas = items.where((i) => i.isAutomatica).length;
    final manuales = total - automaticas;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar nota...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _refresh();
                            },
                          ),
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.bg,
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
                      borderSide: const BorderSide(color: AppColors.accent),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              InkWell(
                onTap: () => _openFiltersSheet(
                  total: total,
                  automaticas: automaticas,
                  manuales: manuales,
                ),
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSub,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (_tipoFiltro != 'todas' || _moduloFiltro != 'todos') ...[
            const SizedBox(height: AppSpacing.s8),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (_tipoFiltro != 'todas')
                    _ActivePill(
                      label: _tipoFiltro == 'automaticas'
                          ? 'Automáticas'
                          : 'Manuales',
                    ),
                  if (_moduloFiltro != 'todos')
                    _ActivePill(label: _moduloLabel(_moduloFiltro)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openFiltersSheet({
    required int total,
    required int automaticas,
    required int manuales,
  }) async {
    var tempTipo = _tipoFiltro;
    var tempModulo = _moduloFiltro;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filtros',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildFilterChip(
                      'todas',
                      'Todas ($total)',
                      selectedValue: tempTipo,
                      onPick: (v) => setModal(() {
                        tempTipo = v;
                        if (v == 'manuales') tempModulo = 'todos';
                      }),
                    ),
                    _buildFilterChip(
                      'automaticas',
                      'Automáticas ($automaticas)',
                      selectedValue: tempTipo,
                      onPick: (v) => setModal(() => tempTipo = v),
                    ),
                    _buildFilterChip(
                      'manuales',
                      'Manuales ($manuales)',
                      selectedValue: tempTipo,
                      onPick: (v) => setModal(() {
                        tempTipo = v;
                        tempModulo = 'todos';
                      }),
                    ),
                  ],
                ),
                if (tempTipo != 'manuales') ...[
                  const SizedBox(height: 14),
                  const Text(
                    'Módulo',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildModuloChip(
                        'todos',
                        'Todos',
                        selectedValue: tempModulo,
                        onPick: (v) => setModal(() => tempModulo = v),
                      ),
                      _buildModuloChip(
                        'reproduccion',
                        'Reproducción',
                        selectedValue: tempModulo,
                        onPick: (v) => setModal(() => tempModulo = v),
                      ),
                      _buildModuloChip(
                        'salud_lote',
                        'Vacunación lote',
                        selectedValue: tempModulo,
                        onPick: (v) => setModal(() => tempModulo = v),
                      ),
                      _buildModuloChip(
                        'salida',
                        'Salida',
                        selectedValue: tempModulo,
                        onPick: (v) => setModal(() => tempModulo = v),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.s16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setModal(() {
                          tempTipo = 'todas';
                          tempModulo = 'todos';
                        }),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF4B5563),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        child: const Text('Limpiar'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _tipoFiltro = tempTipo;
                            _moduloFiltro = tempModulo;
                            _visibleCount = _pageSize;
                          });
                          Navigator.of(ctx).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Aplicar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    String value,
    String label, {
    required String selectedValue,
    required ValueChanged<String> onPick,
  }) {
    final selected = selectedValue == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onPick(value),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : AppColors.textSecondary,
      ),
      selectedColor: AppColors.accent,
      backgroundColor: AppColors.surfaceSub,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      side: BorderSide(
        color: selected ? AppColors.accent : AppColors.border,
      ),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildModuloChip(
    String value,
    String label, {
    required String selectedValue,
    required ValueChanged<String> onPick,
  }) {
    final selected = selectedValue == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onPick(value),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? const Color(0xFF14532D) : const Color(0xFF4B5563),
      ),
      selectedColor: const Color(0xFFD1FAE5),
      backgroundColor: AppColors.surfaceSub,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      side: BorderSide(
        color: selected ? const Color(0xFFA7F3D0) : AppColors.border,
      ),
      visualDensity: VisualDensity.compact,
    );
  }

  List<BitacoraListItem> _filtrar(List<BitacoraListItem> items) {
    final query = _searchController.text.trim().toLowerCase();

    return items
        .where((item) {
          final matchesTipo = switch (_tipoFiltro) {
            'automaticas' => item.isAutomatica,
            'manuales' => !item.isAutomatica,
            _ => true,
          };
          if (!matchesTipo) return false;

          if (_moduloFiltro != 'todos') {
            if (!item.isAutomatica) return false;
            if (item.modulo != _moduloFiltro) return false;
          }

          if (query.isEmpty) return true;
          final contenido = item.nota.contenido.toLowerCase();
          final titulo = item.nota.titulo.toLowerCase();
          final moduloLabel = _moduloLabel(item.modulo).toLowerCase();
          return titulo.contains(query) ||
              contenido.contains(query) ||
              moduloLabel.contains(query);
        })
        .toList(growable: false);
  }

  String _moduloLabel(String? modulo) {
    return switch (modulo) {
      'reproduccion' => 'Reproducción',
      'salud_lote' => 'Vacunación por lote',
      'salida' => 'Salida',
      _ => 'Manual',
    };
  }

  Widget _buildEmptyState({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppRadius.xxl),
            ),
            child: Icon(icon, color: AppColors.accent, size: 30),
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 13, color: AppColors.textTertiary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _guardarNota() async {
    if (_titleController.text.isEmpty || _smartController.text.isEmpty) {
      SnackbarUtils.showError(context, 'Título y contenido requeridos');
      return;
    }
    final entry = BitacoraCompanion(
      id: _editingId != null ? drift.Value(_editingId!) : const drift.Value.absent(),
      titulo: drift.Value(_titleController.text),
      contenido: drift.Value(_smartController.text),
      fechaCreacion: drift.Value(DateTime.now()),
    );
    try {
      await ref.read(bitacoraRepoProvider).saveNota(entry);
      if (mounted) {
        final wasEditing = _editingId != null;
        setState(() {
          _isCreating = false;
          _editingId = null;
          _titleController.clear();
          _smartController.clear();
        });
        SnackbarUtils.showSuccess(
          context,
          wasEditing ? 'Nota actualizada' : 'Nota guardada',
        );
      }
    } catch (e, st) {
      AppLogger.error(e, st, 'Bitacora.guardarNota');
      if (mounted) SnackbarUtils.showError(context, 'Error al guardar la nota');
    }
  }

  void _startEdit(BitacoraData nota) {
    setState(() {
      _editingId = nota.id;
      _titleController.text = nota.titulo;
      _smartController.text = nota.contenido;
    });
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar nota'),
        content: const Text('¿Seguro que deseas borrar esta nota?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(bitacoraRepoProvider).deleteNota(id);
                if (!mounted) return;
                SnackbarUtils.showSuccess(context, 'Nota eliminada');
              } catch (e, st) {
                AppLogger.error(e, st, 'Bitacora.deleteNota');
                if (!mounted) return;
                SnackbarUtils.showError(context, 'Error al eliminar la nota');
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final BitacoraListItem item;
  final VoidCallback onDelete;
  final VoidCallback? onEdit;

  const _NoteCard({required this.item, required this.onDelete, this.onEdit});

  @override
  Widget build(BuildContext context) {
    final nota = item.nota;
    final isAuto = item.isAutomatica;
    final modulo = item.modulo;
    final badgeTitle = _badgeTitle(modulo);
    final badgeColor = _badgeColor(modulo);
    final badgeIcon = _badgeIcon(modulo);
    final fecha = DateFormat('dd MMM yyyy', 'es_MX').format(item.fechaReferencia);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(badgeIcon, color: badgeColor, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nota.titulo,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _BadgePill(
                              text: isAuto ? 'Automática' : 'Manual',
                              color: isAuto
                                  ? AppColors.accent
                                  : AppColors.textTertiary,
                            ),
                            if (isAuto)
                              _BadgePill(text: badgeTitle, color: badgeColor),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 11,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: AppSpacing.s4),
                            Text(
                              '${isAuto ? 'Evento' : 'Creada'}: $fecha',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (onEdit != null)
                    IconButton(
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                      onPressed: onEdit,
                      padding: const EdgeInsets.all(8),
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                    ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    onPressed: onDelete,
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                  ),
                ],
              ),
            ),
            Container(height: 1, color: AppColors.surfaceSub),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: BitacoraViewer(content: nota.contenido),
            ),
          ],
        ),
      ),
    );
  }

  String _badgeTitle(String? modulo) {
    return switch (modulo) {
      'reproduccion' => 'Reproducción',
      'salud_lote' => 'Vacunación lote',
      'salida' => 'Salida',
      _ => 'Manual',
    };
  }

  IconData _badgeIcon(String? modulo) {
    return switch (modulo) {
      'reproduccion' => Icons.pets_outlined,
      'salud_lote' => Icons.vaccines_outlined,
      'salida' => Icons.logout_rounded,
      _ => Icons.edit_note_rounded,
    };
  }

  Color _badgeColor(String? modulo) {
    return switch (modulo) {
      'reproduccion' => AppColors.accent,
      'salud_lote' => AppColors.tipoToro,
      'salida' => AppColors.warning,
      _ => AppColors.textTertiary,
    };
  }
}

class _BadgePill extends StatelessWidget {
  final String text;
  final Color color;

  const _BadgePill({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
          height: 1,
        ),
      ),
    );
  }
}

class _ActivePill extends StatelessWidget {
  final String label;
  const _ActivePill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          height: 1.1,
        ),
      ),
    );
  }
}
