import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/ganado_detail_provider.dart';
import 'full_screen_image_dialog.dart';

class DetailHeader extends StatelessWidget {
  final GanadoData ganado;

  const DetailHeader({super.key, required this.ganado});

  @override
  Widget build(BuildContext context) {
    final bool hasName =
        ganado.nombre != null && ganado.nombre!.trim().isNotEmpty;
    final bool hasArete =
        ganado.numeroArete != null && ganado.numeroArete!.trim().isNotEmpty;

    final String displayName = hasName
        ? ganado.nombre!
        : (hasArete ? ganado.numeroArete! : 'Sin Identificador');
    final String subTitle = hasName
        ? (hasArete ? 'Arete: ${ganado.numeroArete}' : 'Sin arete registrado')
        : (hasArete ? 'Sin nombre asignado' : 'Datos incompletos');

    return Stack(
      fit: StackFit.expand,
      children: [
        // Imagen o fallback
        if (ganado.imagenUrl != null && ganado.imagenUrl!.isNotEmpty)
          _SmartImageLoader(imagePath: ganado.imagenUrl!)
        else
          Container(
            color: AppColors.accentDark,
            alignment: Alignment.center,
            child: Icon(
              ganado.sexo == 'macho'
                  ? Icons.male_rounded
                  : Icons.female_rounded,
              size: 72,
              color: Colors.white.withValues(alpha: 0.3),
            ),
          ),

        // Gradiente
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.2),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.80),
              ],
              stops: const [0.0, 0.35, 1.0],
            ),
          ),
        ),

        // Contenido
        Positioned(
          left: 20,
          right: 20,
          bottom: 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subTitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        shadows: const [
                          Shadow(color: Colors.black38, blurRadius: 4),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Estado badge — tinted+outline consistente con el sistema
                    _StatusBadge(estado: ganado.estado),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Arete badges
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (ganado.areteBoton)
                    const _AreteBadge(
                      icon: Icons.radio_button_checked_rounded,
                      label: 'Botón',
                      color: Color(0xFFEA580C),
                    ),
                  if (ganado.areteBoton && ganado.areteBandera)
                    const SizedBox(height: 6),
                  if (ganado.areteBandera)
                    const _AreteBadge(
                      icon: Icons.label_rounded,
                      label: 'Bandera',
                      color: Color(0xFFD97706),
                    ),
                ],
              ),
            ],
          ),
        ),

        // Tap area para ver imagen full
        if (ganado.imagenUrl != null && ganado.imagenUrl!.isNotEmpty)
          Positioned.fill(
            child: Semantics(
              label: 'Ver imagen completa',
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => showDialog(
                  context: context,
                  builder: (ctx) => FullScreenImageDialog(
                    imagePath: ganado.imagenUrl!,
                    date: ganado.fechaRegistro,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String estado;
  const _StatusBadge({required this.estado});

  Color get _color {
    switch (estado) {
      case 'activo':
        return AppColors.accent;
      case 'vendido':
        return AppColors.warning;
      case 'muerto':
        return AppColors.danger;
      default:
        return Colors.grey;
    }
  }

  String get _label {
    switch (estado) {
      case 'activo':
        return 'Activo';
      case 'vendido':
        return 'Vendido';
      case 'muerto':
        return 'Muerto';
      default:
        return estado;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            _label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 3,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AreteBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _AreteBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: AppSpacing.s4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// Carga imagen con caché de ruta resuelta via Riverpod
class _SmartImageLoader extends ConsumerWidget {
  final String imagePath;
  const _SmartImageLoader({required this.imagePath});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imagenAsync = ref.watch(imagenResueltaProvider(imagePath));
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final size = MediaQuery.sizeOf(context);
    final targetWidth = (size.width * dpr).round();

    return imagenAsync.when(
      data: (file) {
        if (file == null) {
          return Container(color: AppColors.accentDark);
        }
        return ClipRect(
          child: RepaintBoundary(
            child: Image.file(
              file,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              cacheWidth: targetWidth,
              filterQuality: FilterQuality.low,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) =>
                  Container(color: AppColors.accentDark),
            ),
          ),
        );
      },
      loading: () => Container(color: AppColors.accentDark),
      error: (_, __) => Container(color: AppColors.accentDark),
    );
  }
}
