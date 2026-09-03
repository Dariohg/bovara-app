import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/navigation/routes.dart';
import '../../../ganado/domain/ganado_extensions.dart';
import '../../../ganado/presentation/widgets/ganado_image.dart';

class GanadoListItem extends StatelessWidget {
  final GanadoData ganado;

  const GanadoListItem({super.key, required this.ganado});

  @override
  Widget build(BuildContext context) {
    final typeColor = _typeColor(ganado.tipo);
    final isInactive = ganado.estado != 'activo';

    return GestureDetector(
      onTap: () => context.push(Routes.buildGanadoDetail(ganado.id)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8ECEF)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Foto circular
            ClipOval(
              child: SizedBox(
                width: 48,
                height: 48,
                child: GanadoImage(
                  imagenUrl: ganado.imagenUrl,
                  sexo: ganado.sexo,
                  size: 48,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Textos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ganado.displayTitle(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Color(0xFF111827),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (ganado.displaySubtitle != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      ganado.displaySubtitle!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      _TypeTag(tipo: ganado.tipo, color: typeColor),
                      if (ganado.edad != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          ganado.edad!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Status + arrow
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (isInactive)
                  _InactiveChip(estado: ganado.estado)
                else
                  const Icon(Icons.chevron_right,
                      color: Color(0xFFD1D5DB), size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _typeColor(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'toro':    return const Color(0xFF1565C0);
      case 'vaca':    return const Color(0xFF7B1FA2);
      case 'becerro':
      case 'torito':  return const Color(0xFF0288D1);
      case 'becerra': return const Color(0xFFAD1457);
      default:        return const Color(0xFF6B7280);
    }
  }
}

class _TypeTag extends StatelessWidget {
  final String tipo;
  final Color color;
  const _TypeTag({required this.tipo, required this.color});

  String get _label {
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        _label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _InactiveChip extends StatelessWidget {
  final String estado;
  const _InactiveChip({required this.estado});

  @override
  Widget build(BuildContext context) {
    final isVendido = estado == 'vendido';
    final color = isVendido ? const Color(0xFFB45309) : const Color(0xFFB91C1C);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        isVendido ? 'Vendido' : 'Muerto',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
