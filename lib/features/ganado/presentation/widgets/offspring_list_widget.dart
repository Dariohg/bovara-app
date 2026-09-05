import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/ganado_extensions.dart';

class OffspringListWidget extends StatelessWidget {
  final List<GanadoData> crias;
  final GanadoData madre;

  const OffspringListWidget({
    super.key,
    required this.crias,
    required this.madre,
  });

  @override
  Widget build(BuildContext context) {
    final sortedCrias = List<GanadoData>.from(crias)
      ..sort((a, b) {
        final hasA = a.fechaNacimiento != null;
        final hasB = b.fechaNacimiento != null;
        // Ambas con fecha de nacimiento → la más reciente arriba
        if (hasA && hasB) {
          return b.fechaNacimiento!.compareTo(a.fechaNacimiento!);
        }
        // Solo A tiene fecha → A va primero
        if (hasA) return -1;
        // Solo B tiene fecha → B va primero
        if (hasB) return 1;
        // Ninguna tiene fecha → orden por fechaRegistro descendente
        return b.fechaRegistro.compareTo(a.fechaRegistro);
      });

    final isBecerra = madre.tipo.toLowerCase() == 'becerra';
    final enableScroll = sortedCrias.length > 3;
    final double? containerHeight = enableScroll ? 240.0 : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Crías (${crias.length})',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            if (!isBecerra || sortedCrias.isNotEmpty)
              TextButton.icon(
                onPressed: () => context.push(Routes.addGanado, extra: madre),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Agregar'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.accent,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),

        if (sortedCrias.isEmpty)
          isBecerra
              ? Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.tipoVaca.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: AppColors.tipoVaca.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Esta becerra aún no es madre.',
                        style: TextStyle(
                          color: AppColors.tipoVaca,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () =>
                            context.push(Routes.addGanado, extra: madre),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.tipoVaca,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.baby_changing_station_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Registrar Primera Cría',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Al registrarla, pasará a ser Vaca automáticamente',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Text(
                    'No hay crías registradas.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                )
        else
          SizedBox(
            height: containerHeight,
            child: ListView.separated(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: enableScroll
                  ? const AlwaysScrollableScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              itemCount: sortedCrias.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s8),
              itemBuilder: (context, index) {
                final cria = sortedCrias[index];
                final hasImage =
                    cria.imagenUrl != null && cria.imagenUrl!.isNotEmpty;
                final hasName = cria.nombre != null && cria.nombre!.isNotEmpty;

                return InkWell(
                  onTap: () => context.push(Routes.buildGanadoDetail(cria.id)),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Foto circular (consistente con el sistema)
                        ClipOval(
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: hasImage
                                ? Image.file(
                                    File(cria.imagenUrl!),
                                    fit: BoxFit.cover,
                                    cacheWidth: 88,
                                    errorBuilder: (_, __, ___) =>
                                        _AvatarFallback(sexo: cria.sexo),
                                  )
                                : _AvatarFallback(sexo: cria.sexo),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hasName ? cria.nombre! : 'Sin nombre',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                cria.areteConHash,
                                style: const TextStyle(
                                  color: AppColors.textTertiary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (cria.fechaNacimiento != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF2E7D32,
                              ).withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              DateFormat(
                                'dd/MM/yy',
                                'es_MX',
                              ).format(cria.fechaNacimiento!),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        const SizedBox(width: AppSpacing.s8),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textDisabled,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  final String sexo;
  const _AvatarFallback({required this.sexo});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surfaceSub,
      child: Icon(
        sexo == 'macho' ? Icons.male_rounded : Icons.female_rounded,
        color: AppColors.textMuted,
        size: 22,
      ),
    );
  }
}
