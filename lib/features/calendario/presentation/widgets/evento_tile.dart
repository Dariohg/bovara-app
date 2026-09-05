import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/calendario_event.dart';

class EventoTile extends StatelessWidget {
  final CalendarioEvent evento;
  final VoidCallback? onTap;

  const EventoTile({
    super.key,
    required this.evento,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final animalLabel = _buildAnimalLabel();

    return GestureDetector(
      onTap: onTap != null
          ? () {
              HapticFeedback.lightImpact();
              onTap!();
            }
          : null,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icono con fondo de color
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: evento.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(evento.icon, color: evento.color, size: 22),
            ),
            const SizedBox(width: AppSpacing.s12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    evento.titulo,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (animalLabel != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      animalLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textTertiary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (evento.subtitulo != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      evento.subtitulo!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            // Badge de categoria
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: evento.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                evento.categoriaLabel,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: evento.color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _buildAnimalLabel() {
    if (evento.ganadoNombre != null && evento.ganadoArete != null) {
      return '${evento.ganadoNombre} (${evento.ganadoArete})';
    }
    if (evento.ganadoNombre != null) return evento.ganadoNombre;
    if (evento.ganadoArete != null) return evento.ganadoArete;
    return null;
  }
}
