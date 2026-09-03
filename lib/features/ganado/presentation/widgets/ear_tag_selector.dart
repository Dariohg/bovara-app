import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
        ),
        const SizedBox(height: 4),
        const Text(
          'Toca para activar o desactivar según el animal',
          style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _EarTagItem(
                isActive: hasBoton,
                label: 'Izquierdo',
                sublabel: 'Botón',
                icon: Icons.radio_button_checked_rounded,
                color: const Color(0xFFE65100),
                onTap: onToggleBoton,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _EarTagItem(
                isActive: hasBandera,
                label: 'Derecho',
                sublabel: 'Bandera',
                icon: Icons.label_rounded,
                color: const Color(0xFFF59E0B),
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
          color: isActive ? color.withValues(alpha: 0.08) : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? color.withValues(alpha: 0.45) : const Color(0xFFE8ECEF),
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: isActive ? color.withValues(alpha: 0.12) : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 22,
                color: isActive ? color : const Color(0xFF9CA3AF),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isActive ? const Color(0xFF111827) : const Color(0xFF6B7280),
              ),
            ),
            Text(
              sublabel,
              style: TextStyle(
                fontSize: 11,
                color: isActive ? color : const Color(0xFF9CA3AF),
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
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('Inactivo',
                          style: TextStyle(fontSize: 10, color: Color(0xFF9CA3AF), fontWeight: FontWeight.w500)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
