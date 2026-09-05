import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../reproduccion/presentation/providers/reproduccion_provider.dart';
import '../providers/ganado_detail_provider.dart';
import '../../../../core/database/app_database.dart';
import '../widgets/detail_header.dart';
import '../widgets/detail_info_item.dart';
import '../widgets/detail_options_modal.dart';
import '../widgets/full_screen_image_dialog.dart';
import '../widgets/offspring_list_widget.dart';
import '../../../../core/services/app_logger.dart';
import '../../../../core/services/permission_service.dart';
import '../widgets/weight_history_widget.dart';
import '../../../salud/presentation/providers/salud_provider.dart';
import '../../../salud/presentation/widgets/health_history_widget.dart';
import '../../../reproduccion/presentation/widgets/reproduccion_history_widget.dart';
import '../../../produccion/presentation/widgets/milk_production_widget.dart';
import '../../domain/ganado_extensions.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../../../core/widgets/skeleton_loading.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Screen principal — solo orquesta secciones
// ─────────────────────────────────────────────────────────────────────────────
class GanadoDetailScreen extends ConsumerStatefulWidget {
  final int ganadoId;
  const GanadoDetailScreen({super.key, required this.ganadoId});

  @override
  ConsumerState<GanadoDetailScreen> createState() => _GanadoDetailScreenState();
}

class _GanadoDetailScreenState extends ConsumerState<GanadoDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final ganadoAsync = ref.watch(ganadoDetailProvider(widget.ganadoId));

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ganadoAsync.when(
        loading: () => const SafeArea(child: SkeletonDetailHeader()),
        error: (err, stack) => ErrorRetryWidget(
          message: 'No se pudo cargar el detalle. Intenta de nuevo.',
          onRetry: () => ref.invalidate(ganadoDetailProvider(widget.ganadoId)),
        ),
        data: (ganado) {
          if (ganado == null) return const Center(child: Text('No encontrado'));
          final isActivo = ganado.estado == 'activo';

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: AppColors.accent,
                iconTheme: const IconThemeData(color: Colors.white),
                flexibleSpace: FlexibleSpaceBar(
                  background: DetailHeader(ganado: ganado),
                ),
                leading: IconButton(
                  tooltip: 'Regresar',
                  icon: const Icon(
                    Icons.arrow_back,
                    shadows: [Shadow(color: Colors.black26, blurRadius: 4)],
                    semanticLabel: 'Regresar',
                  ),
                  onPressed: () => context.pop(),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(
                      Icons.account_tree_outlined,
                      shadows: [Shadow(color: Colors.black26, blurRadius: 4)],
                    ),
                    tooltip: 'Árbol genealógico',
                    onPressed: () =>
                        context.push(Routes.buildArbolGenealogico(ganado.id)),
                  ),
                  IconButton(
                    tooltip: 'Más opciones',
                    icon: const Icon(
                      Icons.more_vert,
                      size: 28,
                      shadows: [Shadow(color: Colors.black26, blurRadius: 4)],
                      semanticLabel: 'Más opciones',
                    ),
                    onPressed: () => showDetailOptionsModal(
                    context: context,
                    ganado: ganado,
                    ref: ref,
                    mounted: mounted,
                  ),
                  ),
                ],
              ),
              SliverList(
                delegate: SliverChildListDelegate([
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _GanadoInfoSection(ganado: ganado),
                        _LazySection(
                          delay: const Duration(milliseconds: 100),
                          child: _SectionSpacing(
                            withDivider: false,
                            child: _GanadoGallerySection(ganadoId: ganado.id),
                          ),
                        ),
                        _LazySection(
                          delay: const Duration(milliseconds: 200),
                          child: _SectionSpacing(
                            child: _SaludSection(
                              ganadoId: ganado.id,
                              isEditable: isActivo,
                            ),
                          ),
                        ),
                        _LazySection(
                          delay: const Duration(milliseconds: 260),
                          child: _SectionSpacing(
                            child: _CriasSection(ganado: ganado),
                          ),
                        ),
                        if (ganado.permiteReproduccion)
                          _LazySection(
                            delay: const Duration(milliseconds: 320),
                            child: _SectionSpacing(
                              child: _ReproduccionSection(
                                ganadoId: ganado.id,
                                isEditable: isActivo,
                              ),
                            ),
                          ),
                        if (ganado.tipo.toLowerCase() == 'vaca')
                          _LazySection(
                            delay: const Duration(milliseconds: 400),
                            child: _SectionSpacing(
                              child: _ProduccionSection(
                                ganadoId: ganado.id,
                                isEditable: isActivo,
                              ),
                            ),
                          ),
                        _LazySection(
                          delay: const Duration(milliseconds: 460),
                          child: _SectionSpacing(
                            child: _PesosSection(
                              ganadoId: ganado.id,
                              isEditable: isActivo,
                            ),
                          ),
                        ),
                        _SectionSpacing(
                          child: _NotasSection(
                            ganadoId: widget.ganadoId,
                            initialNotes: ganado.notas ?? '',
                          ),
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ]),
              ),
            ],
          );
        },
      ),
    );
  }

}

// ─────────────────────────────────────────────────────────────────────────────
// Lazy section — aplaza la suscripción a streams de secciones secundarias
// para no abrir todos los streams simultáneamente al navegar.
// ─────────────────────────────────────────────────────────────────────────────
class _LazySection extends StatefulWidget {
  final Duration delay;
  final Widget child;
  const _LazySection({required this.delay, required this.child});

  @override
  State<_LazySection> createState() => _LazySectionState();
}

class _LazySectionState extends State<_LazySection> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    return widget.child;
  }
}

class _SectionSpacing extends StatelessWidget {
  final Widget child;
  final bool withDivider;
  const _SectionSpacing({required this.child, this.withDivider = true});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 18),
        if (withDivider)
          const Divider(height: 1, thickness: 1, color: AppColors.border),
        const SizedBox(height: AppSpacing.s16),
        child,
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// R2 — Sección: Información General + banner de salida
// ─────────────────────────────────────────────────────────────────────────────
class _GanadoInfoSection extends ConsumerWidget {
  final GanadoData ganado;
  const _GanadoInfoSection({required this.ganado});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salidaAsync = ref.watch(eventoSalidaProvider(ganado.id));
    final madreAsync = ref.watch(madreProvider(ganado.madreId));
    final padreAsync = ref.watch(padreProvider(ganado.padreId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (ganado.estado != 'activo')
          salidaAsync.when(
            data: (evento) {
              if (evento == null) return const SizedBox.shrink();
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 24),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ganado.estado == 'vendido'
                      ? Colors.orange.withValues(alpha: 0.06)
                      : Colors.red.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: ganado.estado == 'vendido'
                        ? AppColors.warning.withValues(alpha: 0.3)
                        : AppColors.danger.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          ganado.estado == 'vendido'
                              ? Icons.monetization_on
                              : Icons.heart_broken,
                          color: ganado.estado == 'vendido'
                              ? Colors.orange[800]
                              : Colors.red[800],
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Text(
                          ganado.estado == 'vendido'
                              ? 'DETALLES DE VENTA'
                              : 'DETALLES DE DECESO',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ganado.estado == 'vendido'
                                ? Colors.orange[900]
                                : Colors.red[900],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Text(
                      'Fecha: ${DateFormat('dd/MM/yyyy', 'es_MX').format(evento.fechaEvento)}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    if (ganado.estado == 'vendido') ...[
                      const SizedBox(height: AppSpacing.s4),
                      if (evento.comprador != null &&
                          evento.comprador!.isNotEmpty)
                        Text('Comprador: ${evento.comprador}'),
                      const SizedBox(height: AppSpacing.s4),
                      if (evento.precioTotal != null)
                        Text(
                          "Total: \$${NumberFormat.currency(symbol: '', decimalDigits: 2).format(evento.precioTotal)}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      if (evento.tipoVenta == 'kilo' &&
                          evento.pesoFinal != null)
                        Text(
                          'Peso: ${evento.pesoFinal} Kg  (\$${evento.precioPorKilo}/kg)',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                    ] else ...[
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        "Causa: ${evento.causaMuerte ?? 'No especificada'}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                    if (evento.observaciones != null &&
                        evento.observaciones!.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        'Nota: ${evento.observaciones}',
                        style: const TextStyle(fontStyle: FontStyle.italic),
                      ),
                    ],
                  ],
                ),
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        Semantics(
          header: true,
          child: const Text(
            'Información General',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 10),
        DetailInfoItem(
          label: 'Tipo',
          value: ganado.tipo.toUpperCase(),
          icon: Icons.pets,
        ),
        DetailInfoItem(
          label: 'Sexo',
          value: ganado.sexo.toUpperCase(),
          icon: ganado.sexo == 'macho' ? Icons.male : Icons.female,
        ),
        DetailInfoItem(
          label: 'Color',
          value: ganado.color ?? 'No registrado',
          icon: Icons.palette,
        ),
        if (ganado.raza != null && ganado.raza!.isNotEmpty)
          DetailInfoItem(
            label: 'Raza',
            value: ganado.raza!,
            icon: Icons.biotech_rounded,
          ),
        DetailInfoItem(
          label: 'Fecha de Nacimiento',
          value: ganado.fechaNacimiento != null
              ? DateFormat('dd/MM/yyyy', 'es_MX').format(ganado.fechaNacimiento!)
              : 'No registrada',
          icon: Icons.cake,
        ),
        if (ganado.fechaNacimiento != null)
          DetailInfoItem(
            label: 'Edad',
            value: ganado.edad!,
            icon: Icons.access_time_filled,
          ),
        if (ganado.padreId == null &&
            ganado.padreNombre != null &&
            ganado.padreNombre!.isNotEmpty)
          DetailInfoItem(
            label: 'Padre (Externo/IA)',
            value: ganado.padreNombre!,
            icon: Icons.male,
          ),
        madreAsync.when(
          data: (madre) {
            if (madre == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _ParentescoCompactoItem(
                label: 'Madre',
                animal: madre,
                icon: Icons.female_rounded,
                onTap: () => context.push(Routes.buildGanadoDetail(madre.id)),
              ),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
        padreAsync.when(
          data: (padre) {
            if (padre == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _ParentescoCompactoItem(
                label: 'Padre',
                animal: padre,
                icon: Icons.male_rounded,
                onTap: () => context.push(Routes.buildGanadoDetail(padre.id)),
              ),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _ParentescoCompactoItem extends StatelessWidget {
  final String label;
  final GanadoData animal;
  final IconData icon;
  final VoidCallback onTap;

  const _ParentescoCompactoItem({
    required this.label,
    required this.animal,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final nombre = (animal.nombre ?? '').trim();
    final display = nombre.isEmpty ? animal.areteLegible : nombre;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.textTertiary),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: Text(
                '$label: ${animal.areteConHash} $display',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// R2 — Sección: Galería Histórica
// ─────────────────────────────────────────────────────────────────────────────
class _GanadoGallerySection extends ConsumerStatefulWidget {
  final int ganadoId;
  const _GanadoGallerySection({required this.ganadoId});

  @override
  ConsumerState<_GanadoGallerySection> createState() =>
      _GanadoGallerySectionState();
}

class _GanadoGallerySectionState extends ConsumerState<_GanadoGallerySection> {
  void _openFullScreenImage(BuildContext context, GanadoFoto foto) {
    showDialog(
      context: context,
      builder: (ctx) => FullScreenImageDialog(
        imagePath: foto.fotoPath,
        date: foto.fechaCaptura,
        note: foto.nota,
      ),
    );
  }

  Future<void> _pickAndSavePhoto(ImageSource source) async {
    final bool granted;
    if (source == ImageSource.camera) {
      granted = await PermissionService.solicitarCamara(context);
    } else {
      granted = await PermissionService.solicitarGaleria(context);
    }
    if (!granted || !mounted) return;

    XFile? picked;
    try {
      final picker = ImagePicker();
      picked = await picker.pickImage(source: source);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo abrir la cámara/galería. Revisa permisos e intenta de nuevo.',
          ),
        ),
      );
      return;
    }
    if (picked == null || !mounted) return;

    String nota = '';
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Agregar nota a la foto'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Ej: Herida curada...'),
          onChanged: (val) => nota = val,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Omitir'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    try {
      await ref
          .read(ganadoRepositoryProvider)
          .addFoto(widget.ganadoId, picked.path, nota: nota);
      if (mounted) SnackbarUtils.showSuccess(context, 'Foto agregada');
    } catch (e, st) {
      AppLogger.error(e, st, 'GanadoDetail.addFoto');
      if (mounted) SnackbarUtils.showError(context, 'Error al guardar la foto');
    }
  }

  void _confirmarEliminarFoto(BuildContext context, int fotoId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Foto'),
        content: const Text(
          '¿Deseas eliminar esta foto de la galería? El archivo se borrará permanentemente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref
                    .read(ganadoRepositoryProvider)
                    .deleteFotoGaleria(fotoId);
                if (context.mounted) {
                  SnackbarUtils.showSuccess(context, 'Foto eliminada');
                }
              } catch (e, st) {
                AppLogger.error(e, st, 'GanadoDetail.deleteFoto');
                if (context.mounted) {
                  SnackbarUtils.showError(context, 'Error al eliminar la foto');
                }
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fotosAsync = ref.watch(ganadoFotosProvider(widget.ganadoId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Semantics(
              header: true,
              child: const Text(
                'Galería Histórica',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            Row(
              children: [
                IconButton(
                  tooltip: 'Tomar foto',
                  onPressed: () => _pickAndSavePhoto(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt, color: AppColors.accent,
                      semanticLabel: 'Tomar foto'),
                ),
                IconButton(
                  tooltip: 'Elegir de galería',
                  onPressed: () => _pickAndSavePhoto(ImageSource.gallery),
                  icon: const Icon(
                    Icons.photo_library,
                    color: AppColors.accent,
                    semanticLabel: 'Elegir de galería',
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        fotosAsync.when(
          loading: () => const SkeletonCard(),
          error: (_, __) => ErrorRetryWidget(
            message: 'Error al cargar fotos.',
            onRetry: () => ref.invalidate(ganadoFotosProvider(widget.ganadoId)),
          ),
          data: (fotos) {
            if (fotos.isEmpty) {
              return const Text(
                'No hay fotos históricas.',
                style: TextStyle(color: Colors.grey),
              );
            }
            return SizedBox(
              height: 160,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemExtent: 152,
                itemCount: fotos.length,
                itemBuilder: (context, index) {
                  final foto = fotos[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: RepaintBoundary(
                      child: Stack(
                        children: [
                          GestureDetector(
                            onTap: () => _openFullScreenImage(context, foto),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(AppRadius.md),
                                    child: Image.file(
                                      File(foto.fotoPath),
                                      fit: BoxFit.cover,
                                      width: 140,
                                      cacheWidth: 420,
                                      cacheHeight: 300,
                                      filterQuality: FilterQuality.low,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Container(
                                              color: Colors.grey[200],
                                              alignment: Alignment.center,
                                              child: const Icon(
                                                Icons.broken_image,
                                                color: Colors.grey,
                                              ),
                                            );
                                          },
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s4),
                                Text(
                                  DateFormat(
                                    'dd/MM/yy',
                                    'es_MX',
                                  ).format(foto.fechaCaptura),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                                if (foto.nota != null)
                                  Text(
                                    foto.nota!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: InkWell(
                              onTap: () =>
                                  _confirmarEliminarFoto(context, foto.id),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.delete,
                                  size: 18,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// R2 — Sección: Control de Peso
// ─────────────────────────────────────────────────────────────────────────────
class _PesosSection extends ConsumerWidget {
  final int ganadoId;
  final bool isEditable;
  const _PesosSection({required this.ganadoId, required this.isEditable});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pesajesAsync = ref.watch(pesajesProvider(ganadoId));
    return pesajesAsync.when(
      data: (pesajes) => WeightHistoryWidget(
        ganadoId: ganadoId,
        pesajes: pesajes,
        isEditable: isEditable,
      ),
      loading: () => const SkeletonCard(),
      error: (_, __) => ErrorRetryWidget(
        message: 'Error al cargar pesajes.',
        onRetry: () => ref.invalidate(pesajesProvider(ganadoId)),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// R2 — Sección: Historial de Salud
// ─────────────────────────────────────────────────────────────────────────────
class _SaludSection extends ConsumerWidget {
  final int ganadoId;
  final bool isEditable;
  const _SaludSection({required this.ganadoId, required this.isEditable});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saludAsync = ref.watch(saludHistorialProvider(ganadoId));
    return saludAsync.when(
      data: (eventos) => HealthHistoryWidget(
        ganadoId: ganadoId,
        eventos: eventos,
        isEditable: isEditable,
        title: 'Historial de Vacunas',
      ),
      loading: () => const SkeletonCard(),
      error: (_, __) => ErrorRetryWidget(
        message: 'Error al cargar historial de salud.',
        onRetry: () => ref.invalidate(saludHistorialProvider(ganadoId)),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// R2 — Sección: Reproducción
// ─────────────────────────────────────────────────────────────────────────────
class _ReproduccionSection extends ConsumerWidget {
  final int ganadoId;
  final bool isEditable;
  const _ReproduccionSection({
    required this.ganadoId,
    required this.isEditable,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reproduccionAsync = ref.watch(
      reproduccionHistorialProvider(ganadoId),
    );
    final criasAsync = ref.watch(criasProvider(ganadoId));

    if (reproduccionAsync.isLoading || criasAsync.isLoading) {
      return const SkeletonCard();
    }
    if (reproduccionAsync.hasError || criasAsync.hasError) {
      return ErrorRetryWidget(
        message: 'Error al cargar datos de reproduccion.',
        onRetry: () {
          ref.invalidate(reproduccionHistorialProvider(ganadoId));
          ref.invalidate(criasProvider(ganadoId));
        },
      );
    }

    final eventos = reproduccionAsync.value ?? const <EventosReproductivo>[];
    final crias = criasAsync.value ?? const <GanadoData>[];

    return ReproduccionHistoryWidget(
      ganadoId: ganadoId,
      eventos: eventos,
      crias: crias,
      isEditable: isEditable,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// R2 — Sección: Producción de Leche
// ─────────────────────────────────────────────────────────────────────────────
class _ProduccionSection extends StatelessWidget {
  final int ganadoId;
  final bool isEditable;
  const _ProduccionSection({required this.ganadoId, required this.isEditable});

  @override
  Widget build(BuildContext context) {
    return MilkProductionWidget(ganadoId: ganadoId, isEditable: isEditable);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// R2 — Sección: Crías
// ─────────────────────────────────────────────────────────────────────────────
class _CriasSection extends ConsumerWidget {
  final GanadoData ganado;
  const _CriasSection({required this.ganado});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crias = ganado.permiteCrias
        ? (ref.watch(criasProvider(ganado.id)).value ?? [])
        : const <GanadoData>[];
    if (!ganado.permiteCrias && crias.isEmpty) {
      return const SizedBox.shrink();
    }
    return OffspringListWidget(crias: crias, madre: ganado);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// R2 — Sección: Notas / Observaciones (con estado propio)
// ─────────────────────────────────────────────────────────────────────────────
class _NotasSection extends ConsumerStatefulWidget {
  final int ganadoId;
  final String initialNotes;
  const _NotasSection({required this.ganadoId, required this.initialNotes});

  @override
  ConsumerState<_NotasSection> createState() => _NotasSectionState();
}

class _NotasSectionState extends ConsumerState<_NotasSection> {
  late final TextEditingController _notesController;
  bool _isEditingNotes = false;
  late String _originalNotes;

  @override
  void initState() {
    super.initState();
    _originalNotes = widget.initialNotes;
    _notesController = TextEditingController(text: _originalNotes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Semantics(
              header: true,
              child: const Text(
                'Observaciones',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            if (!_isEditingNotes)
              IconButton(
                tooltip: 'Editar observaciones',
                onPressed: () => setState(() => _isEditingNotes = true),
                icon: const Icon(Icons.edit, color: AppColors.accent,
                    semanticLabel: 'Editar observaciones'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: _isEditingNotes
                  ? AppColors.accent
                  : Colors.transparent,
              width: _isEditingNotes ? 2 : 0,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              TextField(
                controller: _notesController,
                readOnly: !_isEditingNotes,
                maxLines: 6,
                minLines: 1,
                style: const TextStyle(fontSize: 15, height: 1.5),
                decoration: InputDecoration(
                  hintText: _isEditingNotes
                      ? 'Escribe aquí...'
                      : 'Sin observaciones.',
                  border: InputBorder.none,
                ),
              ),
              if (_isEditingNotes) ...[
                const Divider(color: AppColors.surfaceSub),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => setState(() {
                        _notesController.text = _originalNotes;
                        _isEditingNotes = false;
                      }),
                      child: const Text(
                        'Cancelar',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    ElevatedButton(
                      onPressed: () async {
                        try {
                          await ref
                              .read(ganadoRepositoryProvider)
                              .updateNotas(
                                widget.ganadoId,
                                _notesController.text,
                              );
                          _originalNotes = _notesController.text;
                          if (!context.mounted) return;
                          setState(() => _isEditingNotes = false);
                          SnackbarUtils.showSuccess(
                            context,
                            'Observaciones guardadas',
                          );
                        } catch (e, st) {
                          AppLogger.error(e, st, 'GanadoDetail.guardarNotas');
                          if (!context.mounted) return;
                          SnackbarUtils.showError(context, 'Error al guardar');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: const Text('Guardar'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
