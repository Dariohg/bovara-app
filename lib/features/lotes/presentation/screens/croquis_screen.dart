import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../providers/lotes_providers.dart';

class CroquisScreen extends ConsumerStatefulWidget {
  const CroquisScreen({super.key});

  @override
  ConsumerState<CroquisScreen> createState() => _CroquisScreenState();
}

class _CroquisScreenState extends ConsumerState<CroquisScreen> {
  bool _editMode = false;
  int? _selectedPotreroId;

  // Minimum size for potrero rectangles
  static const double _minSize = 40;

  @override
  Widget build(BuildContext context) {
    final potrerosAsync = ref.watch(allPotrerosProvider);
    final lotesAsync = ref.watch(allLotesProvider);
    final countsAsync = ref.watch(loteCountsProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Croquis del Rancho',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        leading: IconButton(
          tooltip: 'Regresar',
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        actions: [
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() {
                _editMode = !_editMode;
                if (!_editMode) _selectedPotreroId = null;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _editMode
                    ? AppColors.accent.withValues(alpha: 0.1)
                    : Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(
                  color: _editMode ? AppColors.accent : AppColors.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _editMode ? Icons.check_rounded : Icons.edit_rounded,
                    size: 16,
                    color:
                        _editMode ? AppColors.accent : AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.s4),
                  Text(
                    _editMode ? 'Listo' : 'Editar',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _editMode
                          ? AppColors.accent
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: potrerosAsync.when(
        loading: () => const Center(child: SkeletonCard()),
        error: (_, __) => ErrorRetryWidget(
          message: 'No se pudieron cargar los potreros.',
          onRetry: () => ref.invalidate(allPotrerosProvider),
        ),
        data: (potreros) {
          final allLotes = lotesAsync.valueOrNull ?? [];
          final counts = countsAsync.valueOrNull ?? {};

          // Separate placed vs unplaced
          final placed = potreros
              .where((p) =>
                  p.croquisX != null &&
                  p.croquisY != null &&
                  p.croquisW != null &&
                  p.croquisH != null)
              .toList();
          final unplaced = potreros
              .where((p) =>
                  p.croquisX == null ||
                  p.croquisY == null ||
                  p.croquisW == null ||
                  p.croquisH == null)
              .toList();

          // Build lotes-per-potrero and animal count per potrero
          final lotesPerPotrero = <int, List<Lote>>{};
          for (final lote in allLotes) {
            if (lote.potreroId != null) {
              lotesPerPotrero
                  .putIfAbsent(lote.potreroId!, () => [])
                  .add(lote);
            }
          }
          int animalCountForPotrero(int potreroId) {
            final pLotes = lotesPerPotrero[potreroId] ?? [];
            int total = 0;
            for (final l in pLotes) {
              total += counts[l.id] ?? 0;
            }
            return total;
          }

          return Column(
            children: [
              // Canvas area
              Expanded(
                child: InteractiveViewer(
                  boundaryMargin: const EdgeInsets.all(200),
                  minScale: 0.3,
                  maxScale: 3.0,
                  child: SizedBox(
                    width: 1200,
                    height: 1200,
                    child: GestureDetector(
                      onTapUp: _editMode
                          ? (details) {
                              // Tap empty area in edit mode
                              final pos = details.localPosition;
                              // Check if tapped on a potrero
                              for (final p in placed) {
                                final rect = Rect.fromLTWH(
                                  p.croquisX!,
                                  p.croquisY!,
                                  p.croquisW!,
                                  p.croquisH!,
                                );
                                if (rect.contains(pos)) {
                                  HapticFeedback.selectionClick();
                                  setState(
                                      () => _selectedPotreroId = p.id);
                                  return;
                                }
                              }
                              // Deselect
                              setState(() => _selectedPotreroId = null);
                            }
                          : (details) {
                              // View mode: tap a potrero to show popup
                              final pos = details.localPosition;
                              for (final p in placed) {
                                final rect = Rect.fromLTWH(
                                  p.croquisX!,
                                  p.croquisY!,
                                  p.croquisW!,
                                  p.croquisH!,
                                );
                                if (rect.contains(pos)) {
                                  _showPotreroPopup(
                                    context,
                                    p,
                                    lotesPerPotrero[p.id] ?? [],
                                    animalCountForPotrero(p.id),
                                  );
                                  return;
                                }
                              }
                            },
                      child: CustomPaint(
                        size: const Size(1200, 1200),
                        painter: _CroquisPainter(
                          potreros: placed,
                          selectedId: _selectedPotreroId,
                          editMode: _editMode,
                          lotesPerPotrero: lotesPerPotrero,
                          animalCountForPotrero: animalCountForPotrero,
                        ),
                        child: _editMode
                            ? Stack(
                                children: placed.map((p) {
                                  final rect = Rect.fromLTWH(
                                    p.croquisX!,
                                    p.croquisY!,
                                    p.croquisW!,
                                    p.croquisH!,
                                  );
                                  final isSelected =
                                      _selectedPotreroId == p.id;
                                  return _EditablePotreroOverlay(
                                    key: ValueKey(
                                        'overlay_${p.id}'),
                                    potrero: p,
                                    rect: rect,
                                    isSelected: isSelected,
                                    onSelect: () {
                                      setState(() =>
                                          _selectedPotreroId = p.id);
                                    },
                                    onMove: (delta) =>
                                        _movePotreroBy(p, delta),
                                    onResize:
                                        (handle, delta) =>
                                            _resizePotreroBy(
                                                p, handle, delta),
                                    onLongPress: () =>
                                        _showColorPicker(context, p),
                                  );
                                }).toList(),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom drawer for unplaced potreros (edit mode)
              if (_editMode && unplaced.isNotEmpty)
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                        top: BorderSide(color: AppColors.border)),
                  ),
                  padding:
                      const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Sin ubicar en el croquis',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textTertiary,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      SizedBox(
                        height: 44,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: unplaced.length,
                          itemBuilder: (_, index) {
                            final p = unplaced[index];
                            return Padding(
                              padding:
                                  const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  _placePotreroOnCanvas(p);
                                },
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColors.accent
                                        .withValues(alpha: 0.08),
                                    borderRadius:
                                        BorderRadius.circular(
                                            AppRadius.sm),
                                    border: Border.all(
                                      color: AppColors.accent
                                          .withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize:
                                        MainAxisSize.min,
                                    children: [
                                      const Icon(
                                          Icons.add_rounded,
                                          size: 16,
                                          color:
                                              AppColors.accent),
                                      const SizedBox(width: AppSpacing.s4),
                                      Text(
                                        p.nombre,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight:
                                              FontWeight.w600,
                                          color:
                                              AppColors.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(
                          height: MediaQuery.of(context)
                              .padding
                              .bottom),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _placePotreroOnCanvas(Potrero potrero) async {
    // Place at a default position with default size
    final rng = math.Random();
    final x = 100.0 + rng.nextDouble() * 300;
    final y = 100.0 + rng.nextDouble() * 300;

    final repository = ref.read(lotesRepositoryProvider);
    await repository.updatePotrero(PotrerosCompanion(
      id: drift.Value(potrero.id),
      nombre: drift.Value(potrero.nombre),
      tipo: drift.Value(potrero.tipo),
      superficie: drift.Value(potrero.superficie),
      capacidad: drift.Value(potrero.capacidad),
      notas: drift.Value(potrero.notas),
      croquisX: drift.Value(x),
      croquisY: drift.Value(y),
      croquisW: const drift.Value(150.0),
      croquisH: const drift.Value(100.0),
      croquisColor: drift.Value(potrero.croquisColor ?? 'FF4CAF50'),
      fechaCreacion: drift.Value(potrero.fechaCreacion),
    ));
  }

  void _movePotreroBy(Potrero potrero, Offset delta) {
    final newX = (potrero.croquisX ?? 0) + delta.dx;
    final newY = (potrero.croquisY ?? 0) + delta.dy;
    _updatePotreroPosition(potrero, newX, newY,
        potrero.croquisW ?? 150, potrero.croquisH ?? 100);
  }

  void _resizePotreroBy(Potrero potrero, int handle, Offset delta) {
    final x = potrero.croquisX ?? 0;
    final y = potrero.croquisY ?? 0;
    final w = potrero.croquisW ?? 150;
    final h = potrero.croquisH ?? 100;

    double newX = x, newY = y, newW = w, newH = h;

    switch (handle) {
      case 1: // top-left
        newX = x + delta.dx;
        newY = y + delta.dy;
        newW = w - delta.dx;
        newH = h - delta.dy;
        break;
      case 2: // top-right
        newY = y + delta.dy;
        newW = w + delta.dx;
        newH = h - delta.dy;
        break;
      case 3: // bottom-right
        newW = w + delta.dx;
        newH = h + delta.dy;
        break;
      case 4: // bottom-left
        newX = x + delta.dx;
        newW = w - delta.dx;
        newH = h + delta.dy;
        break;
    }

    // Enforce minimum size
    if (newW < _minSize) {
      if (handle == 1 || handle == 4) newX = x + w - _minSize;
      newW = _minSize;
    }
    if (newH < _minSize) {
      if (handle == 1 || handle == 2) newY = y + h - _minSize;
      newH = _minSize;
    }

    _updatePotreroPosition(potrero, newX, newY, newW, newH);
  }

  Future<void> _updatePotreroPosition(
      Potrero potrero, double x, double y, double w, double h) async {
    final repository = ref.read(lotesRepositoryProvider);
    await repository.updatePotrero(PotrerosCompanion(
      id: drift.Value(potrero.id),
      nombre: drift.Value(potrero.nombre),
      tipo: drift.Value(potrero.tipo),
      superficie: drift.Value(potrero.superficie),
      capacidad: drift.Value(potrero.capacidad),
      notas: drift.Value(potrero.notas),
      croquisX: drift.Value(x),
      croquisY: drift.Value(y),
      croquisW: drift.Value(w),
      croquisH: drift.Value(h),
      croquisColor: drift.Value(potrero.croquisColor),
      fechaCreacion: drift.Value(potrero.fechaCreacion),
    ));
  }

  void _showPotreroPopup(BuildContext context, Potrero potrero,
      List<Lote> lotes, int animalCount) {
    String tipoLabel(String t) {
      switch (t.toLowerCase()) {
        case 'potrero':
          return 'Potrero';
        case 'corral':
          return 'Corral';
        case 'establo':
          return 'Establo';
        default:
          return t;
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl)),
        backgroundColor: Colors.white,
        title: Text(
          potrero.nombre,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PopupInfoRow(
                label: 'Tipo', value: tipoLabel(potrero.tipo)),
            if (potrero.superficie != null)
              _PopupInfoRow(
                  label: 'Superficie',
                  value: '${potrero.superficie} ha'),
            if (potrero.capacidad != null)
              _PopupInfoRow(
                  label: 'Capacidad',
                  value: '${potrero.capacidad} animales'),
            _PopupInfoRow(
                label: 'Lotes',
                value: '${lotes.length} lote${lotes.length == 1 ? '' : 's'}'),
            _PopupInfoRow(
                label: 'Animales',
                value:
                    '$animalCount animal${animalCount == 1 ? '' : 'es'}'),
            if (lotes.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s8),
              const Divider(color: AppColors.border),
              const SizedBox(height: AppSpacing.s4),
              ...lotes.map((l) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _parseColor(l.color),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l.nombre,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style:
                TextButton.styleFrom(foregroundColor: AppColors.accent),
            child: const Text('Cerrar',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showColorPicker(BuildContext context, Potrero potrero) {
    const colors = [
      'FF4CAF50',
      'FF2196F3',
      'FFFF9800',
      'FFE91E63',
      'FF9C27B0',
      'FF00BCD4',
      'FFFF5722',
      'FF795548',
      'FF607D8B',
      'FFCDDC39',
    ];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl)),
        backgroundColor: Colors.white,
        title: const Text(
          'Color del potrero',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: colors.map((hex) {
            final c = Color(int.parse(hex, radix: 16));
            final isSelected = (potrero.croquisColor ?? 'FF4CAF50') == hex;
            return GestureDetector(
              onTap: () async {
                Navigator.pop(ctx);
                final repository = ref.read(lotesRepositoryProvider);
                await repository.updatePotrero(PotrerosCompanion(
                  id: drift.Value(potrero.id),
                  nombre: drift.Value(potrero.nombre),
                  tipo: drift.Value(potrero.tipo),
                  superficie: drift.Value(potrero.superficie),
                  capacidad: drift.Value(potrero.capacidad),
                  notas: drift.Value(potrero.notas),
                  croquisX: drift.Value(potrero.croquisX),
                  croquisY: drift.Value(potrero.croquisY),
                  croquisW: drift.Value(potrero.croquisW),
                  croquisH: drift.Value(potrero.croquisH),
                  croquisColor: drift.Value(hex),
                  fechaCreacion: drift.Value(potrero.fechaCreacion),
                ));
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color:
                        isSelected ? AppColors.textPrimary : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 20)
                    : null,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return AppColors.accent;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Popup info row
// ─────────────────────────────────────────────────────────────────────────────

class _PopupInfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _PopupInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textTertiary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Editable potrero overlay (drag + resize handles)
// ─────────────────────────────────────────────────────────────────────────────

class _EditablePotreroOverlay extends StatelessWidget {
  final Potrero potrero;
  final Rect rect;
  final bool isSelected;
  final VoidCallback onSelect;
  final void Function(Offset delta) onMove;
  final void Function(int handle, Offset delta) onResize;
  final VoidCallback onLongPress;

  const _EditablePotreroOverlay({
    super.key,
    required this.potrero,
    required this.rect,
    required this.isSelected,
    required this.onSelect,
    required this.onMove,
    required this.onResize,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    const handleSize = 16.0;

    return Stack(
      children: [
        // Main body — drag to move
        Positioned(
          left: rect.left,
          top: rect.top,
          width: rect.width,
          height: rect.height,
          child: GestureDetector(
            onTap: onSelect,
            onLongPress: () {
              HapticFeedback.mediumImpact();
              onLongPress();
            },
            onPanUpdate: (details) {
              onMove(details.delta);
            },
            child: const SizedBox.expand(), // transparent hit area
          ),
        ),

        // Resize handles (only if selected)
        if (isSelected) ...[
          // Top-left
          _buildHandle(rect.topLeft, handleSize, 1),
          // Top-right
          _buildHandle(
              Offset(rect.right - handleSize, rect.top), handleSize, 2),
          // Bottom-right
          _buildHandle(
              Offset(rect.right - handleSize, rect.bottom - handleSize),
              handleSize,
              3),
          // Bottom-left
          _buildHandle(
              Offset(rect.left, rect.bottom - handleSize), handleSize, 4),
        ],
      ],
    );
  }

  Widget _buildHandle(Offset position, double size, int handleId) {
    return Positioned(
      left: position.dx,
      top: position.dy,
      width: size,
      height: size,
      child: GestureDetector(
        onPanUpdate: (details) => onResize(handleId, details.delta),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.accent, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CustomPainter for the croquis canvas
// ─────────────────────────────────────────────────────────────────────────────

class _CroquisPainter extends CustomPainter {
  final List<Potrero> potreros;
  final int? selectedId;
  final bool editMode;
  final Map<int, List<Lote>> lotesPerPotrero;
  final int Function(int potreroId) animalCountForPotrero;

  _CroquisPainter({
    required this.potreros,
    required this.selectedId,
    required this.editMode,
    required this.lotesPerPotrero,
    required this.animalCountForPotrero,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);
    for (final p in potreros) {
      _drawPotrero(canvas, p);
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.5)
      ..strokeWidth = 0.5;

    const step = 50.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawPotrero(Canvas canvas, Potrero potrero) {
    final rect = RRect.fromLTRBR(
      potrero.croquisX!,
      potrero.croquisY!,
      potrero.croquisX! + potrero.croquisW!,
      potrero.croquisY! + potrero.croquisH!,
      const Radius.circular(8),
    );

    final color = _parseColor(potrero.croquisColor ?? 'FF4CAF50');
    final isSelected = selectedId == potrero.id;

    // Fill
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(rect, fillPaint);

    // Border
    final borderPaint = Paint()
      ..color = isSelected ? AppColors.accent : color
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? 3 : 2;
    canvas.drawRRect(rect, borderPaint);

    // Highlight selected
    if (isSelected && editMode) {
      final highlightPaint = Paint()
        ..color = AppColors.accent.withValues(alpha: 0.08)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(rect, highlightPaint);
    }

    // Name label
    final textPainter = TextPainter(
      text: TextSpan(
        text: potrero.nombre,
        style: TextStyle(
          color: color.computeLuminance() > 0.5
              ? AppColors.textPrimary
              : color,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
      maxLines: 2,
      ellipsis: '...',
    );
    textPainter.layout(maxWidth: potrero.croquisW! - 12);

    final centerX =
        potrero.croquisX! + (potrero.croquisW! - textPainter.width) / 2;
    final centerY =
        potrero.croquisY! + (potrero.croquisH! - textPainter.height) / 2;
    textPainter.paint(canvas, Offset(centerX, centerY));

    // Animal count below name (if space allows)
    final animalCount = animalCountForPotrero(potrero.id);
    final lotesCount = (lotesPerPotrero[potrero.id] ?? []).length;
    if (potrero.croquisH! > 60) {
      final subtextPainter = TextPainter(
        text: TextSpan(
          text: '$lotesCount lotes - $animalCount animales',
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
        maxLines: 1,
        ellipsis: '...',
      );
      subtextPainter.layout(maxWidth: potrero.croquisW! - 12);
      final subX =
          potrero.croquisX! + (potrero.croquisW! - subtextPainter.width) / 2;
      final subY = centerY + textPainter.height + 4;
      if (subY + subtextPainter.height <
          potrero.croquisY! + potrero.croquisH! - 4) {
        subtextPainter.paint(canvas, Offset(subX, subY));
      }
    }
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return AppColors.accent;
    }
  }

  @override
  bool shouldRepaint(covariant _CroquisPainter oldDelegate) {
    return oldDelegate.potreros != potreros ||
        oldDelegate.selectedId != selectedId ||
        oldDelegate.editMode != editMode;
  }
}
