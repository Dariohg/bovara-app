import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';

class SelectionOption extends StatefulWidget {
  final String title;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;
  final Color selectedColor;

  const SelectionOption({
    super.key,
    required this.title,
    this.icon,
    required this.isSelected,
    required this.onTap,
    this.selectedColor = AppColors.accent,
  });

  @override
  State<SelectionOption> createState() => _SelectionOptionState();
}

class _SelectionOptionState extends State<SelectionOption>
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

  @override
  Widget build(BuildContext context) {
    final color = widget.selectedColor;

    return Expanded(
      child: Semantics(
        label: widget.title,
        selected: widget.isSelected,
        button: true,
        child: GestureDetector(
          onTapDown: (_) {
          HapticFeedback.selectionClick();
          _ctrl.animateWith(SpringSimulation(_spring, 0, 1, 10));
        },
        onTapUp: (_) {
          _ctrl.animateWith(SpringSimulation(_spring, 1, 0, -5));
          widget.onTap();
        },
        onTapCancel: () =>
            _ctrl.animateWith(SpringSimulation(_spring, 1, 0, 0)),
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, child) => Transform.scale(
            scale: 1.0 - (_ctrl.value * 0.04),
            child: child,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: widget.isSelected
                  ? color.withValues(alpha: 0.08)
                  : Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: widget.isSelected ? color : AppColors.border,
                width: widget.isSelected ? 1.5 : 1.0,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(
                    widget.icon,
                    size: 22,
                    color: widget.isSelected
                        ? color
                        : AppColors.textMuted,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                ],
                Text(
                  widget.title,
                  style: TextStyle(
                    fontWeight: widget.isSelected
                        ? FontWeight.w700
                        : FontWeight.w500,
                    fontSize: 13,
                    color: widget.isSelected
                        ? color
                        : AppColors.textTertiary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
