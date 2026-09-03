import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/routes.dart';

class CategoryCard extends StatefulWidget {
  final String title;
  final int count;
  final IconData icon;
  final String? category;

  const CategoryCard({
    super.key,
    required this.title,
    required this.count,
    required this.icon,
    this.category,
  });

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  static const _spring = SpringDescription(mass: 0.8, stiffness: 300, damping: 20);

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, value: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color get _typeColor {
    switch (widget.category?.toLowerCase()) {
      case 'toros':    return const Color(0xFF1565C0);
      case 'vacas':    return const Color(0xFF7B1FA2);
      case 'becerros': return const Color(0xFF0288D1);
      case 'becerras': return const Color(0xFFAD1457);
      default:         return const Color(0xFF2E7D32);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _typeColor;

    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        _ctrl.animateWith(SpringSimulation(_spring, 0, 1, 10));
      },
      onTapUp: (_) {
        _ctrl.animateWith(SpringSimulation(_spring, 1, 0, -5));
        final extra = (widget.category?.isEmpty ?? true) ? null : widget.category;
        context.push(Routes.ganadoList, extra: extra);
      },
      onTapCancel: () =>
          _ctrl.animateWith(SpringSimulation(_spring, 1, 0, 0)),
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, child) => Transform.scale(
          scale: 1.0 - (_ctrl.value * 0.04),
          child: child,
        ),
        child: Container(
          width: 110,
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE8ECEF)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(widget.icon, size: 20, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                '${widget.count}',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
