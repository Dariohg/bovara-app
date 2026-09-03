import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../ganado/presentation/widgets/full_screen_image_dialog.dart';
import '../../../ganado/presentation/widgets/image_picker_field.dart';
import '../providers/medicamentos_provider.dart';

// ─── Tokens ──────────────────────────────────────────────────────────────────
const _kSurface = Colors.white;
const _kBorder = Color(0xFFE8ECEF);
const _kPrimary = Color(0xFF111827);
const _kSec = Color(0xFF6B7280);
const _kMuted = Color(0xFF9CA3AF);
const _kAccent = Color(0xFF2E7D32);

// ---------------------------------------------------------------------------
// Función pública — muestra el selector como modal bottom-sheet
// ---------------------------------------------------------------------------
Future<Medicamento?> showMedicamentoSelector(
  BuildContext context,
  WidgetRef ref,
) async {
  return showModalBottomSheet<Medicamento>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => UncontrolledProviderScope(
      container: ProviderScope.containerOf(context),
      child: const _MedicamentoSelectorSheet(),
    ),
  );
}

// ---------------------------------------------------------------------------
// Levenshtein + similitud
// ---------------------------------------------------------------------------
int _levenshtein(String a, String b) {
  final m = a.length;
  final n = b.length;
  final d = List.generate(m + 1, (_) => List.filled(n + 1, 0));
  for (int i = 0; i <= m; i++) {
    d[i][0] = i;
  }
  for (int j = 0; j <= n; j++) {
    d[0][j] = j;
  }
  for (int i = 1; i <= m; i++) {
    for (int j = 1; j <= n; j++) {
      if (a[i - 1] == b[j - 1]) {
        d[i][j] = d[i - 1][j - 1];
      } else {
        d[i][j] = 1 + min(d[i - 1][j], min(d[i][j - 1], d[i - 1][j - 1]));
      }
    }
  }
  return d[m][n];
}

double _similarity(String a, String b) {
  if (a.isEmpty || b.isEmpty) return 0.0;
  final al = a.toLowerCase();
  final bl = b.toLowerCase();
  if (al == bl) return 1.0;
  final maxLen = max(al.length, bl.length);
  return 1.0 - (_levenshtein(al, bl) / maxLen);
}

// ---------------------------------------------------------------------------
// Sheet principal
// ---------------------------------------------------------------------------
class _MedicamentoSelectorSheet extends StatelessWidget {
  const _MedicamentoSelectorSheet();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scrollController) => DecoratedBox(
        decoration: const BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 4),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: _kBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: _MedicamentoSelectorContent(
                modalMode: true,
                autofocusSearch: true,
                listPadding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                addFormPadding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                scrollController: scrollController,
                onClose: () => Navigator.of(context).pop(),
                onSelected: (med) => Navigator.of(context).pop(med),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Versión inline del selector
// ---------------------------------------------------------------------------
class MedicamentoSelectorInline extends StatelessWidget {
  final void Function(Medicamento medicamento) onSelected;

  const MedicamentoSelectorInline({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return _MedicamentoSelectorContent(
      modalMode: false,
      autofocusSearch: false,
      listPadding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      addFormPadding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      onSelected: onSelected,
    );
  }
}

// ---------------------------------------------------------------------------
// Núcleo compartido selector (modal + inline)
// ---------------------------------------------------------------------------
class _MedicamentoSelectorContent extends ConsumerStatefulWidget {
  final bool modalMode;
  final bool autofocusSearch;
  final EdgeInsets listPadding;
  final EdgeInsets addFormPadding;
  final ScrollController? scrollController;
  final VoidCallback? onClose;
  final ValueChanged<Medicamento> onSelected;

  const _MedicamentoSelectorContent({
    required this.modalMode,
    required this.autofocusSearch,
    required this.listPadding,
    required this.addFormPadding,
    required this.onSelected,
    this.scrollController,
    this.onClose,
  });

  @override
  ConsumerState<_MedicamentoSelectorContent> createState() =>
      _MedicamentoSelectorContentState();
}

class _MedicamentoSelectorContentState
    extends ConsumerState<_MedicamentoSelectorContent> {
  final _searchCtrl = TextEditingController();
  final _nombreCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();

  bool _showAddForm = false;
  bool _isSaving = false;
  String? _nuevaImagenPath;

  @override
  void initState() {
    super.initState();
    ref.read(medicamentosSearchQueryProvider.notifier).state = '';
  }

  @override
  void dispose() {
    ref.read(medicamentosSearchQueryProvider.notifier).state = '';
    _searchCtrl.dispose();
    _nombreCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  void _setSearch(String value) {
    ref.read(medicamentosSearchQueryProvider.notifier).state = value;
  }

  void _openAddForm() {
    final query = _searchCtrl.text.trim();
    if (_nombreCtrl.text.isEmpty && query.isNotEmpty) {
      _nombreCtrl.text = query;
    }
    setState(() => _showAddForm = true);
  }

  void _closeAddForm() {
    setState(() {
      _showAddForm = false;
      _nuevaImagenPath = null;
      _descripcionCtrl.clear();
      _isSaving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final medicamentosAsync = ref.watch(medicamentosFiltradosProvider);

    return Column(
      children: [
        if (widget.modalMode) _buildModalHeader(),
        if (!_showAddForm) _buildSearchField(),
        Container(height: 1, color: _kBorder),
        Expanded(
          child: _showAddForm
              ? _buildAddForm(medicamentosAsync.value ?? [])
              : _buildList(medicamentosAsync),
        ),
      ],
    );
  }

  Widget _buildModalHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
      child: Row(
        children: [
          if (_showAddForm)
            IconButton(
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: _kPrimary,
                size: 22,
              ),
              onPressed: _closeAddForm,
            ),
          Expanded(
            child: Text(
              _showAddForm ? 'Nuevo Medicamento' : 'Seleccionar Medicamento',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _kPrimary,
                letterSpacing: -0.3,
              ),
            ),
          ),
          if (!_showAddForm && widget.onClose != null)
            IconButton(
              icon: const Icon(Icons.close_rounded, color: _kSec, size: 22),
              onPressed: widget.onClose,
            ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    final padding = widget.modalMode
        ? const EdgeInsets.fromLTRB(16, 0, 16, 12)
        : const EdgeInsets.fromLTRB(16, 12, 16, 8);

    return Padding(
      padding: padding,
      child: TextField(
        controller: _searchCtrl,
        autofocus: widget.autofocusSearch,
        style: const TextStyle(fontSize: 14, color: _kPrimary),
        decoration: InputDecoration(
          hintText: 'Buscar medicamento...',
          hintStyle: const TextStyle(color: _kMuted, fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded, color: _kSec, size: 20),
          filled: true,
          fillColor: _kSurface,
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _kBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _kBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _kAccent, width: 1.5),
          ),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: _kMuted,
                    size: 18,
                  ),
                  onPressed: () {
                    _searchCtrl.clear();
                    _setSearch('');
                    setState(() {});
                  },
                )
              : null,
        ),
        onChanged: (v) {
          _setSearch(v);
          setState(() {});
        },
      ),
    );
  }

  Widget _buildList(AsyncValue<List<Medicamento>> async) {
    return async.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: _kAccent, strokeWidth: 2),
      ),
      error: (e, _) => const Center(
        child: Text(
          'Ocurrió un error. Intenta de nuevo.',
          style: TextStyle(color: _kSec),
        ),
      ),
      data: (lista) {
        final warnings = _buildFuzzyWarnings(lista);
        final totalItems = warnings.length + lista.length + 2;
        return ListView.builder(
          controller: widget.scrollController,
          padding: widget.listPadding,
          itemCount: totalItems,
          itemBuilder: (context, index) {
            if (index < warnings.length) return warnings[index];
            final medIndex = index - warnings.length;
            if (medIndex < lista.length) return _buildMedItem(lista[medIndex]);
            if (medIndex == lista.length) return const SizedBox(height: 10);
            return GestureDetector(
              onTap: _openAddForm,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: _kAccent.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _kAccent.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_rounded, color: _kAccent, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      _searchCtrl.text.trim().isNotEmpty
                          ? 'Agregar "${_searchCtrl.text.trim()}"'
                          : 'Agregar nuevo medicamento',
                      style: const TextStyle(
                        color: _kAccent,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Widget> _buildFuzzyWarnings(List<Medicamento> lista) {
    final query = _searchCtrl.text.trim();
    if (query.isEmpty || lista.isEmpty) return [];

    final exactMatch = lista.where(
      (m) => m.nombre.toLowerCase() == query.toLowerCase(),
    );
    if (exactMatch.isNotEmpty) {
      return [
        _Banner(
          icon: Icons.info_outline_rounded,
          text: 'Ya existe como "${exactMatch.first.nombre}"',
          color: const Color(0xFFB45309),
        ),
      ];
    }

    final similar =
        lista
            .map((m) => (med: m, sim: _similarity(query, m.nombre)))
            .where((e) => e.sim > 0.7)
            .toList()
          ..sort((a, b) => b.sim.compareTo(a.sim));

    if (similar.isNotEmpty) {
      final best = similar.first;
      return [
        _Banner(
          icon: Icons.help_outline_rounded,
          text: '¿Quisiste decir "${best.med.nombre}"?',
          color: const Color(0xFF1565C0),
          action: TextButton(
            onPressed: () => widget.onSelected(best.med),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF1565C0),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Usar',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ),
      ];
    }

    return [];
  }

  Widget _buildMedItem(Medicamento med) {
    final hasImage = med.imagenUrl != null;
    final Widget avatar = hasImage
        ? GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showDialog(
              context: context,
              builder: (_) => FullScreenImageDialog(imagePath: med.imagenUrl!),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(
                File(med.imagenUrl!),
                width: 48,
                height: 48,
                cacheWidth: 120,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _medPlaceholder(),
              ),
            ),
          )
        : _medPlaceholder();

    return GestureDetector(
      onTap: () => widget.onSelected(med),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            avatar,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    med.nombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: _kPrimary,
                    ),
                  ),
                  if ((med.descripcion ?? '').trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      med.descripcion!.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: _kSec),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: _kMuted, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _medPlaceholder() => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: _kAccent.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(10),
    ),
    child: const Icon(Icons.medication_outlined, color: _kAccent, size: 24),
  );

  Widget _buildAddForm(List<Medicamento> lista) {
    return SingleChildScrollView(
      padding: widget.addFormPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!widget.modalMode) ...[
            Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: _kPrimary,
                    size: 22,
                  ),
                  onPressed: _closeAddForm,
                ),
                const Text(
                  'Nuevo Medicamento',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _kPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          _NombreFieldWithValidation(
            controller: _nombreCtrl,
            medicamentosExistentes: lista,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descripcionCtrl,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 3,
            style: const TextStyle(fontSize: 14, color: _kPrimary),
            decoration: InputDecoration(
              labelText: 'Descripción (opcional)',
              hintText: 'Ej. Para infecciones respiratorias...',
              labelStyle: const TextStyle(color: _kSec, fontSize: 14),
              prefixIcon: Container(
                margin: const EdgeInsets.all(10),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _kAccent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: _kAccent,
                  size: 18,
                ),
              ),
              filled: true,
              fillColor: _kSurface,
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
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Foto (opcional)',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _kPrimary,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            child: ImagePickerField(
              imagePath: _nuevaImagenPath,
              onImageSelected: (path) =>
                  setState(() => _nuevaImagenPath = path),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isSaving ? null : () => _guardarNuevo(lista),
              style: ElevatedButton.styleFrom(
                backgroundColor: _kAccent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: _kAccent.withValues(alpha: 0.5),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Guardar y Seleccionar',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _guardarNuevo(List<Medicamento> existentes) async {
    final nombre = _nombreCtrl.text.trim();
    if (nombre.isEmpty) {
      SnackbarUtils.showError(context, 'Escribe el nombre del medicamento');
      return;
    }
    if (existentes.any((m) => m.nombre.toLowerCase() == nombre.toLowerCase())) {
      SnackbarUtils.showError(context, 'Este medicamento ya existe');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final med = await ref
          .read(medicamentosRepositoryProvider)
          .insertMedicamento(
            nombre: nombre,
            descripcion: _descripcionCtrl.text.trim(),
            imagenUrl: _nuevaImagenPath,
          );
      if (mounted) widget.onSelected(med);
    } catch (_) {
      if (mounted) {
        setState(() => _isSaving = false);
        SnackbarUtils.showError(
          context,
          'No se pudo guardar el medicamento. Intenta de nuevo.',
        );
      }
    }
  }
}

// ---------------------------------------------------------------------------
// Banner de warning / sugerencia
// ---------------------------------------------------------------------------
class _Banner extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Widget? action;

  const _Banner({
    required this.icon,
    required this.text,
    required this.color,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Campo nombre con validación en tiempo real
// ---------------------------------------------------------------------------
class _NombreFieldWithValidation extends StatefulWidget {
  final TextEditingController controller;
  final List<Medicamento> medicamentosExistentes;

  const _NombreFieldWithValidation({
    required this.controller,
    required this.medicamentosExistentes,
  });

  @override
  State<_NombreFieldWithValidation> createState() =>
      _NombreFieldWithValidationState();
}

class _NombreFieldWithValidationState
    extends State<_NombreFieldWithValidation> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text.trim();
    final exactMatch =
        text.isNotEmpty &&
        widget.medicamentosExistentes.any(
          (m) => m.nombre.toLowerCase() == text.toLowerCase(),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: widget.controller,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(fontSize: 15, color: _kPrimary),
          decoration: InputDecoration(
            labelText: 'Nombre del medicamento',
            labelStyle: const TextStyle(color: _kSec, fontSize: 14),
            prefixIcon: Container(
              margin: const EdgeInsets.all(10),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _kAccent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.medication_outlined,
                color: _kAccent,
                size: 18,
              ),
            ),
            errorText: exactMatch ? 'Este nombre ya existe' : null,
            filled: true,
            fillColor: _kSurface,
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFB91C1C)),
            ),
          ),
        ),
        if (!exactMatch && text.length >= 3) ...[
          const SizedBox(height: 8),
          ..._buildSuggestions(text),
        ],
      ],
    );
  }

  List<Widget> _buildSuggestions(String text) {
    final similar =
        widget.medicamentosExistentes
            .map((m) => (med: m, sim: _similarity(text, m.nombre)))
            .where((e) => e.sim > 0.7 && e.sim < 1.0)
            .toList()
          ..sort((a, b) => b.sim.compareTo(a.sim));

    if (similar.isEmpty) return [];

    return [
      _Banner(
        icon: Icons.warning_amber_rounded,
        text: '¿Quisiste decir "${similar.first.med.nombre}"?',
        color: const Color(0xFFB45309),
      ),
    ];
  }
}
