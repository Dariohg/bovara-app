import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/ganado_extensions.dart';
import 'ganado_image.dart';

class GanadoListTile extends StatefulWidget {
  final GanadoData ganado;
  final VoidCallback onTap;

  const GanadoListTile({
    super.key,
    required this.ganado,
    required this.onTap,
  });

  @override
  State<GanadoListTile> createState() => _GanadoListTileState();
}

class _GanadoListTileState extends State<GanadoListTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.97).animate(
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
    final typeColor = _typeColor(widget.ganado.tipo);
    final isInactive = widget.ganado.estado != 'activo';

    final semanticDescription = StringBuffer(widget.ganado.displayTitle());
    if (widget.ganado.tipo.isNotEmpty) {
      semanticDescription.write(', ${widget.ganado.tipo}');
    }
    if (widget.ganado.edad != null) {
      semanticDescription.write(', ${widget.ganado.edad}');
    }
    if (isInactive) {
      semanticDescription.write(', estado: ${widget.ganado.estado}');
    }

    return Semantics(
      label: semanticDescription.toString(),
      button: true,
      child: GestureDetector(
      onTapDown: (_) {
        HapticFeedback.selectionClick();
        _ctrl.forward();
      },
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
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
                width: 50,
                height: 50,
                child: GanadoImage(
                  imagenUrl: widget.ganado.imagenUrl,
                  sexo: widget.ganado.sexo,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.ganado.displayTitle(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (widget.ganado.displaySubtitle != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      widget.ganado.displaySubtitle!,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      _TypeChip(tipo: widget.ganado.tipo, color: typeColor),
                      if (widget.ganado.edad != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          widget.ganado.edad!,
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textMuted),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Right side
            if (isInactive)
              _StatusPill(estado: widget.ganado.estado)
            else
              const Icon(Icons.chevron_right,
                  color: AppColors.textDisabled, size: 20),
          ],
        ),
        ),
      ),
    ),
    );
  }

  Color _typeColor(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'toro':    return AppColors.tipoToro;
      case 'vaca':    return AppColors.tipoVaca;
      case 'becerro':
      case 'torito':  return AppColors.infoLight;
      case 'becerra': return AppColors.tipoBecerra;
      default:        return AppColors.textTertiary;
    }
  }
}

class _TypeChip extends StatelessWidget {
  final String tipo;
  final Color color;
  const _TypeChip({required this.tipo, required this.color});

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
            fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String estado;
  const _StatusPill({required this.estado});

  @override
  Widget build(BuildContext context) {
    final isVendido = estado == 'vendido';
    final color = isVendido ? AppColors.warning : AppColors.danger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        isVendido ? 'Vendido' : 'Muerto',
        style: TextStyle(
            fontSize: 10, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}
