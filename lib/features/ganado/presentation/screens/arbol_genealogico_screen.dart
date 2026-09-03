import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/navigation/routes.dart';
import '../../domain/ganado_extensions.dart';
import '../../domain/ganado_nodo.dart';
import '../providers/arbol_genealogico_provider.dart';
import '../providers/ganado_detail_provider.dart';

// ─── Tokens ──────────────────────────────────────────────────────────────────
const _kBg      = Color(0xFFF8F9FA);
const _kSurface = Colors.white;
const _kBorder  = Color(0xFFE8ECEF);
const _kPrimary = Color(0xFF111827);
const _kSec     = Color(0xFF6B7280);
const _kMuted   = Color(0xFF9CA3AF);
const _kAccent  = Color(0xFF2E7D32);
const _kLine    = Color(0xFFD1D5DB);

const _kCardWidth  = 120.0;
const _kSiblingGap = 16.0;

// ─── Age diff helper ─────────────────────────────────────────────────────────
String _formatAgeDiff(DateTime a, DateTime b) {
  final earlier = a.isBefore(b) ? a : b;
  final later   = a.isBefore(b) ? b : a;
  int years  = later.year  - earlier.year;
  int months = later.month - earlier.month;
  if (months < 0) { years--; months += 12; }
  if (years >= 1 && months > 0) return '${years}a ${months}m';
  if (years >= 1) return '${years}a';
  if (months >= 1) return '${months}m';
  return '${later.difference(earlier).inDays}d';
}

// ─────────────────────────────────────────────────────────────────────────────
// Screen
// ─────────────────────────────────────────────────────────────────────────────

class ArbolGenealogicoScreen extends ConsumerWidget {
  final int ganadoId;
  const ArbolGenealogicoScreen({super.key, required this.ganadoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arbolAsync = ref.watch(arbolGenealogicoProvider(ganadoId));

    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: _kPrimary,
        title: arbolAsync.when(
          data: (nodo) => Text(
            'Árbol · ${nodo?.animal.displayTitle() ?? ""}',
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _kPrimary,
              letterSpacing: -0.3,
            ),
          ),
          loading: () => const Text(
            'Árbol Genealógico',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _kPrimary),
          ),
          error: (_, __) => const Text(
            'Árbol Genealógico',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _kPrimary),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _kBorder),
        ),
      ),
      body: arbolAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: _kAccent, strokeWidth: 2),
        ),
        error: (err, _) => Center(
          child: Text('Error al cargar árbol: $err',
              style: const TextStyle(color: _kSec)),
        ),
        data: (nodo) {
          if (nodo == null) {
            return const Center(
              child: Text('Animal no encontrado',
                  style: TextStyle(color: _kSec, fontSize: 15)),
            );
          }
          return Stack(
            children: [
              InteractiveViewer(
                constrained: false,
                boundaryMargin: const EdgeInsets.all(80),
                minScale: 0.3,
                maxScale: 3.0,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: _ArbolContent(nodo: nodo),
                ),
              ),
              const Positioned(
                bottom: 28,
                left: 0,
                right: 0,
                child: Center(child: _InteractionHint()),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Main tree content — staggered entrance animation per generation
// ─────────────────────────────────────────────────────────────────────────────

class _ArbolContent extends StatefulWidget {
  final GanadoNodo nodo;
  const _ArbolContent({required this.nodo});

  @override
  State<_ArbolContent> createState() => _ArbolContentState();
}

class _ArbolContentState extends State<_ArbolContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _animAbuelos;
  late final Animation<double> _animParents;
  late final Animation<double> _animFocal;
  late final Animation<double> _animFocalScale;
  late final Animation<double> _animChildren;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();

    _animAbuelos   = _interval(0.00, 0.45, Curves.easeOutCubic);
    _animParents   = _interval(0.18, 0.62, Curves.easeOutCubic);
    _animFocal     = _interval(0.35, 0.78, Curves.easeOutCubic);
    _animFocalScale = _interval(0.35, 0.80, Curves.easeOutBack);
    _animChildren  = _interval(0.55, 1.00, Curves.easeOutCubic);
  }

  Animation<double> _interval(double begin, double end, Curve curve) =>
      CurvedAnimation(parent: _ctrl, curve: Interval(begin, end, curve: curve));

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _slideIn(
    Animation<double> anim,
    Widget child, {
    bool fromAbove = false,
  }) {
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, fromAbove ? -0.14 : 0.14),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  Widget _focalEntrance(Widget child) {
    return FadeTransition(
      opacity: _animFocal,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.86, end: 1.0).animate(_animFocalScale),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nodo = widget.nodo;

    final hasParents = nodo.madre != null ||
        nodo.padre != null ||
        nodo.padreExternoNombre != null;

    final hasAbuelos = nodo.madre?.madre != null ||
        nodo.madre?.padre != null ||
        nodo.madre?.padreExternoNombre != null ||
        nodo.padre?.madre != null ||
        nodo.padre?.padre != null ||
        nodo.padre?.padreExternoNombre != null;

    return IntrinsicWidth(
      child: Column(
        children: [
          if (hasAbuelos) ...[
            _slideIn(_animAbuelos, _GrandparentRow(nodo: nodo), fromAbove: true),
            _slideIn(_animParents, const _ConnectorV(height: 24), fromAbove: true),
          ],
          if (hasParents) ...[
            _slideIn(_animParents, _ParentRow(nodo: nodo), fromAbove: true),
            _slideIn(_animFocal, const _AncestorConnector(), fromAbove: true),
          ],
          _focalEntrance(_FocalCard(animal: nodo.animal)),
          if (nodo.hijos.isNotEmpty) ...[
            _slideIn(_animChildren, const _ConnectorV(height: 24)),
            _slideIn(_animChildren, _ChildrenGroup(hijos: nodo.hijos)),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Grandparent row
// ─────────────────────────────────────────────────────────────────────────────

class _GrandparentRow extends StatelessWidget {
  final GanadoNodo nodo;
  const _GrandparentRow({required this.nodo});

  @override
  Widget build(BuildContext context) {
    final abuelaMat    = nodo.madre?.madre;
    final abueloMat    = nodo.madre?.padre;
    final abueloMatExt = nodo.madre?.padreExternoNombre;
    final abuelaPat    = nodo.padre?.madre;
    final abueloPat    = nodo.padre?.padre;
    final abueloPatExt = nodo.padre?.padreExternoNombre;

    final maternal = <Widget>[];
    if (abuelaMat != null) maternal.add(_GanadoNodeCard(animal: abuelaMat.animal));
    if (abueloMat != null) {
      if (maternal.isNotEmpty) maternal.add(const SizedBox(width: _kSiblingGap));
      maternal.add(_GanadoNodeCard(animal: abueloMat.animal));
    } else if (abueloMatExt != null) {
      if (maternal.isNotEmpty) maternal.add(const SizedBox(width: _kSiblingGap));
      maternal.add(_ExternalPadreCard(nombre: abueloMatExt));
    }

    final paternal = <Widget>[];
    if (abuelaPat != null) paternal.add(_GanadoNodeCard(animal: abuelaPat.animal));
    if (abueloPat != null) {
      if (paternal.isNotEmpty) paternal.add(const SizedBox(width: _kSiblingGap));
      paternal.add(_GanadoNodeCard(animal: abueloPat.animal));
    } else if (abueloPatExt != null) {
      if (paternal.isNotEmpty) paternal.add(const SizedBox(width: _kSiblingGap));
      paternal.add(_ExternalPadreCard(nombre: abueloPatExt));
    }

    if (maternal.isEmpty && paternal.isEmpty) return const SizedBox.shrink();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (maternal.isNotEmpty)
          _LabeledGroup(label: 'Abuelos Maternos', children: maternal),
        if (maternal.isNotEmpty && paternal.isNotEmpty)
          const SizedBox(width: 40),
        if (paternal.isNotEmpty)
          _LabeledGroup(label: 'Abuelos Paternos', children: paternal),
      ],
    );
  }
}

class _LabeledGroup extends StatelessWidget {
  final String label;
  final List<Widget> children;
  const _LabeledGroup({required this.label, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 9,
            color: _kMuted,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Row(mainAxisSize: MainAxisSize.min, children: children),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Parent row
// ─────────────────────────────────────────────────────────────────────────────

class _ParentRow extends StatelessWidget {
  final GanadoNodo nodo;
  const _ParentRow({required this.nodo});

  @override
  Widget build(BuildContext context) {
    final hasMadre = nodo.madre != null;
    final hasPadre = nodo.padre != null;
    final hasExt   = nodo.padreExternoNombre != null;

    if (!hasMadre && !hasPadre && !hasExt) return const SizedBox.shrink();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        hasMadre
            ? _GanadoNodeCard(animal: nodo.madre!.animal)
            : const _UnknownParentCard(label: 'Madre'),
        const SizedBox(width: 32),
        if (hasPadre)
          _GanadoNodeCard(animal: nodo.padre!.animal)
        else if (hasExt)
          _ExternalPadreCard(nombre: nodo.padreExternoNombre!)
        else
          const _UnknownParentCard(label: 'Padre'),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Children group — Bézier connectors + age diff badges on canvas
// ─────────────────────────────────────────────────────────────────────────────

class _ChildrenGroup extends StatelessWidget {
  final List<GanadoNodo> hijos;
  const _ChildrenGroup({required this.hijos});

  @override
  Widget build(BuildContext context) {
    final n = hijos.length;

    if (n == 1) {
      return _NodeColumn(nodo: hijos.first);
    }

    // Compute age diff labels for each consecutive pair of siblings
    final ageDiffs = List<String?>.generate(n - 1, (i) {
      final a = hijos[i].animal.fechaNacimiento;
      final b = hijos[i + 1].animal.fechaNacimiento;
      return (a != null && b != null) ? _formatAgeDiff(a, b) : null;
    });

    final totalWidth = n * _kCardWidth + (n - 1) * _kSiblingGap;

    return Column(
      children: [
        // Bézier branch connector drawn as a single canvas
        RepaintBoundary(
          child: SizedBox(
            width: totalWidth,
            height: 30,
            child: CustomPaint(
              painter: _BezierBranchPainter(
                count: n,
                cardWidth: _kCardWidth,
                gap: _kSiblingGap,
                ageDiffs: ageDiffs,
              ),
            ),
          ),
        ),
        // Children row — SizedBox gaps between nodes (matches painter gaps)
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(n * 2 - 1, (i) {
            if (i.isOdd) return const SizedBox(width: _kSiblingGap);
            return _NodeColumn(nodo: hijos[i ~/ 2]);
          }),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bézier branch painter — cubic curves from parent center to each child,
// with age diff pill badges drawn between consecutive curve endpoints
// ─────────────────────────────────────────────────────────────────────────────

class _BezierBranchPainter extends CustomPainter {
  final int count;
  final double cardWidth;
  final double gap;
  final List<String?> ageDiffs;

  const _BezierBranchPainter({
    required this.count,
    required this.cardWidth,
    required this.gap,
    required this.ageDiffs,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final curvePaint = Paint()
      ..color = _kLine
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final parentX = size.width / 2;

    // Draw one Bézier curve from the top center to each child's center-top
    for (int i = 0; i < count; i++) {
      final childX = i * (cardWidth + gap) + cardWidth / 2;
      final path = Path()
        ..moveTo(parentX, 0)
        ..cubicTo(
          parentX, size.height * 0.55, // CP1 — stay near parent x
          childX,  size.height * 0.45, // CP2 — arrive near child x
          childX,  size.height,
        );
      canvas.drawPath(path, curvePaint);
    }

    // Draw age diff pill badges between consecutive curve endpoints
    for (int i = 0; i < ageDiffs.length; i++) {
      final diff = ageDiffs[i];
      if (diff == null) continue;

      final x1 = i * (cardWidth + gap) + cardWidth / 2;
      final x2 = (i + 1) * (cardWidth + gap) + cardWidth / 2;
      final midX = (x1 + x2) / 2;
      final midY = size.height * 0.60;

      // Pill background
      const pillW = 28.0;
      const pillH = 13.0;
      final rrect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(midX, midY), width: pillW, height: pillH),
        const Radius.circular(4),
      );
      canvas.drawRRect(rrect, Paint()..color = const Color(0xFFF8F9FA));
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = const Color(0xFFE8ECEF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );

      // Text inside the pill
      final tp = TextPainter(
        text: TextSpan(
          text: diff,
          style: const TextStyle(
            fontSize: 7.5,
            color: Color(0xFF9CA3AF),
            fontWeight: FontWeight.w600,
            height: 1.0,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        textScaler: TextScaler.noScaling,
      )..layout(maxWidth: pillW - 6);

      tp.paint(canvas, Offset(midX - tp.width / 2, midY - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_BezierBranchPainter old) =>
      count != old.count || cardWidth != old.cardWidth || gap != old.gap;
}

// ─────────────────────────────────────────────────────────────────────────────
// Node column — card + optional nested children
// ─────────────────────────────────────────────────────────────────────────────

class _NodeColumn extends StatelessWidget {
  final GanadoNodo nodo;
  const _NodeColumn({required this.nodo});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _GanadoNodeCard(animal: nodo.animal),
        if (nodo.hijos.isNotEmpty) ...[
          const _ConnectorV(height: 20),
          _ChildrenGroup(hijos: nodo.hijos),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pressable wrapper — scale spring feedback on tap
// ─────────────────────────────────────────────────────────────────────────────

class _PressableCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const _PressableCard({required this.child, this.onTap});

  @override
  State<_PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<_PressableCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.91).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.selectionClick();
        _ctrl.forward();
      },
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Connectors
// ─────────────────────────────────────────────────────────────────────────────

class _ConnectorV extends StatelessWidget {
  final double height;
  const _ConnectorV({this.height = 16});

  @override
  Widget build(BuildContext context) {
    return Container(width: 2, height: height, color: _kLine);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Ancestor Y-connector — two Bézier curves from each parent to focal center
// ─────────────────────────────────────────────────────────────────────────────

class _AncestorConnector extends StatelessWidget {
  const _AncestorConnector();

  @override
  Widget build(BuildContext context) {
    const totalWidth = 2 * _kCardWidth + 32.0;
    return const RepaintBoundary(
      child: SizedBox(
        width: totalWidth,
        height: 24,
        child: CustomPaint(
          painter: _YConnectorPainter(
            leftX: _kCardWidth / 2,
            rightX: _kCardWidth + 32 + _kCardWidth / 2,
          ),
        ),
      ),
    );
  }
}

class _YConnectorPainter extends CustomPainter {
  final double leftX;
  final double rightX;

  const _YConnectorPainter({required this.leftX, required this.rightX});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _kLine
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final centerX = size.width / 2;

    for (final fromX in [leftX, rightX]) {
      final path = Path()
        ..moveTo(fromX, 0)
        ..cubicTo(
          fromX, size.height * 0.55,
          centerX, size.height * 0.45,
          centerX, size.height,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_YConnectorPainter old) =>
      leftX != old.leftX || rightX != old.rightX;
}

// ─────────────────────────────────────────────────────────────────────────────
// Focal card — larger, green accent border + "Tú" badge
// ─────────────────────────────────────────────────────────────────────────────

class _FocalCard extends ConsumerWidget {
  final GanadoData animal;
  const _FocalCard({required this.animal});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foto = ref.watch(imagenResueltaProvider(animal.imagenUrl)).valueOrNull;

    return Container(
      width: 160,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _kSurface,
        border: Border.all(color: _kAccent, width: 2.5),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: _kAccent.withValues(alpha: 0.18),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _Avatar(foto: foto, radius: 42, isAccent: true),
          const SizedBox(height: 10),
          Text(
            animal.displayTitle(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _kPrimary,
              letterSpacing: -0.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (animal.displaySubtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              animal.displaySubtitle!,
              style: const TextStyle(fontSize: 11, color: _kMuted),
            ),
          ],
          const SizedBox(height: 8),
          _TipoBadge(tipo: animal.tipo),
          if (animal.edad != null) ...[
            const SizedBox(height: 4),
            Text(
              animal.edad!,
              style: const TextStyle(fontSize: 10, color: _kMuted),
              textAlign: TextAlign.center,
            ),
          ],
          if (animal.estado != 'activo') ...[
            const SizedBox(height: 4),
            _EstadoBadge(estado: animal.estado),
          ],
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: _kAccent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Tú',
              style: TextStyle(
                fontSize: 9,
                color: _kAccent,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Regular node card — pressable with scale feedback
// ─────────────────────────────────────────────────────────────────────────────

class _GanadoNodeCard extends ConsumerWidget {
  final GanadoData animal;
  const _GanadoNodeCard({required this.animal});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foto = ref.watch(imagenResueltaProvider(animal.imagenUrl)).valueOrNull;

    return _PressableCard(
      onTap: () => context.push(Routes.buildGanadoDetail(animal.id)),
      child: Container(
        width: _kCardWidth,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _kSurface,
          border: Border.all(color: _kBorder),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            _Avatar(foto: foto, radius: 28),
            const SizedBox(height: 6),
            Text(
              animal.displayTitle(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _kPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (animal.displaySubtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                animal.displaySubtitle!,
                style: const TextStyle(fontSize: 10, color: _kMuted),
              ),
            ],
            const SizedBox(height: 5),
            _TipoBadge(tipo: animal.tipo, small: true),
            if (animal.edad != null) ...[
              const SizedBox(height: 3),
              Text(
                animal.edad!,
                style: const TextStyle(fontSize: 9, color: _kMuted),
                textAlign: TextAlign.center,
              ),
            ],
            if (animal.estado != 'activo') ...[
              const SizedBox(height: 3),
              _EstadoBadge(estado: animal.estado, small: true),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// External padre card — gray, no tap
// ─────────────────────────────────────────────────────────────────────────────

class _ExternalPadreCard extends StatelessWidget {
  final String nombre;
  const _ExternalPadreCard({required this.nombre});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _kCardWidth,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        border: Border.all(color: _kBorder),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              shape: BoxShape.circle,
              border: Border.all(color: _kBorder),
            ),
            child: const Icon(Icons.person_outline, color: _kMuted, size: 26),
          ),
          const SizedBox(height: 6),
          Text(
            nombre,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _kSec,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _kBorder),
            ),
            child: const Text(
              'Externo',
              style: TextStyle(
                fontSize: 9,
                color: _kMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Unknown parent placeholder — shown when parent slot has no registered data
// ─────────────────────────────────────────────────────────────────────────────

class _UnknownParentCard extends StatelessWidget {
  final String label;
  const _UnknownParentCard({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _kCardWidth,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        border: Border.all(color: const Color(0xFFE8ECEF)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              shape: BoxShape.circle,
              border: Border.all(color: _kBorder),
            ),
            child: const Icon(
              Icons.question_mark_rounded,
              color: _kMuted,
              size: 22,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _kMuted,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _kBorder),
            ),
            child: const Text(
              'Sin registro',
              style: TextStyle(
                fontSize: 9,
                color: _kMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Avatar
// ─────────────────────────────────────────────────────────────────────────────

class _Avatar extends StatelessWidget {
  final File? foto;
  final double radius;
  final bool isAccent;
  const _Avatar({this.foto, required this.radius, this.isAccent = false});

  @override
  Widget build(BuildContext context) {
    if (foto != null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: _kBorder,
        backgroundImage: FileImage(foto!),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: isAccent
          ? _kAccent.withValues(alpha: 0.10)
          : const Color(0xFFF3F4F6),
      child: Icon(
        Icons.pets,
        size: radius * 0.75,
        color: isAccent ? _kAccent : _kMuted,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tipo badge
// ─────────────────────────────────────────────────────────────────────────────

class _TipoBadge extends StatelessWidget {
  final String tipo;
  final bool small;
  const _TipoBadge({required this.tipo, this.small = false});

  Color _color() {
    switch (tipo.toLowerCase()) {
      case 'toro':    return const Color(0xFF1565C0);
      case 'vaca':    return const Color(0xFF7B1FA2);
      case 'torito':  return const Color(0xFF0288D1);
      case 'becerra': return const Color(0xFFAD1457);
      case 'becerro': return const Color(0xFF0288D1);
      default:        return _kSec;
    }
  }

  String _label() {
    switch (tipo.toLowerCase()) {
      case 'toro':    return 'Toro';
      case 'vaca':    return 'Vaca';
      case 'becerro': return 'Becerro';
      case 'becerra': return 'Becerra';
      case 'torito':  return 'Torito';
      default:        return tipo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color();
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 5 : 7,
        vertical: small ? 1 : 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        _label(),
        style: TextStyle(
          fontSize: small ? 9.0 : 10.0,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Estado badge
// ─────────────────────────────────────────────────────────────────────────────

class _EstadoBadge extends StatelessWidget {
  final String estado;
  final bool small;
  const _EstadoBadge({required this.estado, this.small = false});

  @override
  Widget build(BuildContext context) {
    final isVendido = estado == 'vendido';
    final color = isVendido ? const Color(0xFFB45309) : const Color(0xFFB91C1C);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 5 : 7,
        vertical: small ? 1 : 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        isVendido ? 'Vendido' : 'Muerto',
        style: TextStyle(
          fontSize: small ? 9.0 : 10.0,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Interaction hint overlay — appears after 700ms, auto-dismisses at 3500ms
// ─────────────────────────────────────────────────────────────────────────────

class _InteractionHint extends StatefulWidget {
  const _InteractionHint();

  @override
  State<_InteractionHint> createState() => _InteractionHintState();
}

class _InteractionHintState extends State<_InteractionHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _opacity = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);

    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) _ctrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 3500), () {
      if (mounted) _ctrl.reverse();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: GestureDetector(
        onTap: () => _ctrl.reverse(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF111827).withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HintRow(
                icon: Icons.touch_app_rounded,
                text: 'Toca un animal para ver su perfil',
              ),
              SizedBox(height: 6),
              _HintRow(
                icon: Icons.pinch_rounded,
                text: 'Pellizca para acercar o alejar',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HintRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HintRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Colors.white.withValues(alpha: 0.7)),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white,
            fontWeight: FontWeight.w500,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}
