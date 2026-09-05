import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';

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
      case 'toros':    return AppColors.tipoToro;
      case 'vacas':    return AppColors.tipoVaca;
      case 'becerros': return AppColors.infoLight;
      case 'becerras': return AppColors.tipoBecerra;
      default:         return AppColors.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _typeColor;

    return Semantics(
      label: '${widget.title}, ${widget.count} animales',
      button: true,
      child: GestureDetector(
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
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: AppColors.border),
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
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(widget.icon, size: 20, color: color),
              ),
              const SizedBox(height: AppSpacing.s12),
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
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
