import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';

class EarTagSelector extends StatelessWidget {
  final bool hasBoton;
  final bool hasBandera;
  final VoidCallback onToggleBoton;
  final VoidCallback onToggleBandera;

  const EarTagSelector({
    super.key,
    required this.hasBoton,
    required this.hasBandera,
    required this.onToggleBoton,
    required this.onToggleBandera,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Identificación Visual (Aretes)',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.s4),
        const Text(
          'Toca para activar o desactivar según el animal',
          style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
        ),
        const SizedBox(height: AppSpacing.s12),
        Row(
          children: [
            Expanded(
              child: _EarTagItem(
                isActive: hasBoton,
                label: 'Izquierdo',
                sublabel: 'Botón',
                icon: Icons.radio_button_checked_rounded,
                color: AppColors.saludVitamina,
                onTap: onToggleBoton,
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: _EarTagItem(
                isActive: hasBandera,
                label: 'Derecho',
                sublabel: 'Bandera',
                icon: Icons.label_rounded,
                color: AppColors.warningAmber,
                onTap: onToggleBandera,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EarTagItem extends StatelessWidget {
  final bool isActive;
  final String label;
  final String sublabel;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _EarTagItem({
    required this.isActive,
    required this.label,
    required this.sublabel,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? color.withValues(alpha: 0.08) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isActive ? color.withValues(alpha: 0.45) : AppColors.border,
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: isActive ? color.withValues(alpha: 0.12) : AppColors.surfaceSub,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(
                icon,
                size: 22,
                color: isActive ? color : AppColors.textMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isActive ? AppColors.textPrimary : AppColors.textTertiary,
              ),
            ),
            Text(
              sublabel,
              style: TextStyle(
                fontSize: 11,
                color: isActive ? color : AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: isActive
                  ? Container(
                      key: const ValueKey('on'),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_rounded, size: 10, color: color),
                          const SizedBox(width: 3),
                          Text('Activo',
                              style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    )
                  : Container(
                      key: const ValueKey('off'),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSub,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('Inactivo',
                          style: TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w500)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
