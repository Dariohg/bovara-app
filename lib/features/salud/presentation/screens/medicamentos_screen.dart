import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../providers/medicamentos_provider.dart';
import '../widgets/medicamento_selector_widget.dart';
import '../../../ganado/presentation/widgets/full_screen_image_dialog.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/theme/app_theme.dart';

class MedicamentosScreen extends ConsumerStatefulWidget {
  const MedicamentosScreen({super.key});

  @override
  ConsumerState<MedicamentosScreen> createState() => _MedicamentosScreenState();
}

class _MedicamentosScreenState extends ConsumerState<MedicamentosScreen> {
  @override
  Widget build(BuildContext context) {
    final medicamentosAsync = ref.watch(medicamentosFiltradosProvider);
    final query = ref.watch(medicamentosSearchQueryProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Catálogo de Medicamentos',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(57),
          child: Column(
            children: [
              Container(height: 1, color: AppColors.border),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar medicamento...',
                    hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textTertiary,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                    ),
                  ),
                  onChanged: (val) =>
                      ref.read(medicamentosSearchQueryProvider.notifier).state =
                          val,
                ),
              ),
            ],
          ),
        ),
      ),
      body: medicamentosAsync.when(
        loading: () => Center(
          child: Semantics(label: 'Cargando', child: CircularProgressIndicator(color: AppColors.accent, strokeWidth: 2)),
        ),
        error: (_, __) =>
            const Center(child: Text('Ocurrió un error. Intenta de nuevo.')),
        data: (medicamentos) {
          if (medicamentos.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.medication_outlined,
                      color: AppColors.accent,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  Text(
                    query.isEmpty
                        ? 'Sin medicamentos registrados'
                        : 'Sin resultados para "$query"',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (query.isEmpty) ...[
                    const SizedBox(height: AppSpacing.s4),
                    const Text(
                      'Toca "Agregar" para registrar el primero',
                      style: TextStyle(color: AppColors.textTertiary, fontSize: 13),
                    ),
                  ],
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: medicamentos.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final med = medicamentos[index];
              return _MedicamentoTile(
                med: med,
                onImageTap: () => _showImageOptions(med),
                onEdit: () => _showEditInfoDialog(med),
                onDelete: () => _confirmDelete(med.id, med.nombre),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Agregar',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        onPressed: () async => await showMedicamentoSelector(context, ref),
      ),
    );
  }

  Future<void> _showImageOptions(Medicamento med) async {
    final hasImage = med.imagenUrl != null && med.imagenUrl!.isNotEmpty;
    if (!hasImage) {
      await _changeImage(med);
      return;
    }

    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _Sheet(
        children: [
          _SheetTile(
            icon: Icons.fullscreen_rounded,
            label: 'Ver imagen completa',
            color: AppColors.accent,
            onTap: () => Navigator.pop(ctx, 'view'),
          ),
          _SheetTile(
            icon: Icons.camera_alt_outlined,
            label: 'Cambiar imagen',
            color: AppColors.accent,
            onTap: () => Navigator.pop(ctx, 'change'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (action == 'view') {
      showDialog(
        context: context,
        builder: (_) => FullScreenImageDialog(imagePath: med.imagenUrl!),
      );
    } else if (action == 'change') {
      await _changeImage(med);
    }
  }

  Future<void> _changeImage(Medicamento med) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _Sheet(
        children: [
          _SheetTile(
            icon: Icons.camera_alt_outlined,
            label: 'Cámara',
            color: AppColors.accent,
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          _SheetTile(
            icon: Icons.photo_library_outlined,
            label: 'Galería',
            color: AppColors.accent,
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
        ],
      ),
    );

    if (source == null || !mounted) return;
    final permFuture = source == ImageSource.camera
        ? PermissionService.solicitarCamara(context)
        : PermissionService.solicitarGaleria(context);
    final granted = await permFuture;
    if (!granted || !mounted) return;

    XFile? picked;
    try {
      final picker = ImagePicker();
      picked = await picker.pickImage(source: source, imageQuality: 80);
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

    await ref
        .read(medicamentosRepositoryProvider)
        .updateImagen(med.id, picked.path, med.imagenUrl);
  }

  void _confirmDelete(int id, String nombre) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar medicamento'),
        content: Text(
          '¿Deseas eliminar "$nombre" del catálogo?\n\nEsto no afecta el historial existente.',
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
                    .read(medicamentosRepositoryProvider)
                    .deleteMedicamento(id);
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'No se pudo eliminar el medicamento. Intenta de nuevo.',
                    ),
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditInfoDialog(Medicamento med) async {
    final nombreCtrl = TextEditingController(text: med.nombre);
    final descripcionCtrl = TextEditingController(text: med.descripcion ?? '');

    final accepted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar medicamento'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              TextField(
                controller: descripcionCtrl,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (accepted != true || !mounted) {
      nombreCtrl.dispose();
      descripcionCtrl.dispose();
      return;
    }

    final nombre = nombreCtrl.text.trim();
    final descripcion = descripcionCtrl.text.trim();
    nombreCtrl.dispose();
    descripcionCtrl.dispose();

    if (nombre.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El nombre no puede estar vacío')),
      );
      return;
    }

    try {
      await ref
          .read(medicamentosRepositoryProvider)
          .updateMedicamentoInfo(
            id: med.id,
            nombre: nombre,
            descripcion: descripcion,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Medicamento actualizado')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo actualizar el medicamento')),
      );
    }
  }
}

// ─── Tile ─────────────────────────────────────────────────────────────────────
class _MedicamentoTile extends StatelessWidget {
  final Medicamento med;
  final VoidCallback onImageTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _MedicamentoTile({
    required this.med,
    required this.onImageTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar con tap
          Padding(
            padding: const EdgeInsets.all(12),
            child: _MedicamentoAvatar(
              imagenUrl: med.imagenUrl,
              onTap: onImageTap,
            ),
          ),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  med.nombre,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 11,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: AppSpacing.s4),
                    Text(
                      'Registrado: ${DateFormat('dd MMM yyyy', 'es_MX').format(med.fechaRegistro)}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
                if ((med.descripcion ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    med.descripcion!.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF4B5563),
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),

          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 19, color: AppColors.textMuted),
            onPressed: onEdit,
            padding: const EdgeInsets.all(8),
            tooltip: 'Editar',
          ),
          // Borrar
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: AppColors.textMuted,
            ),
            onPressed: onDelete,
            padding: const EdgeInsets.all(12),
          ),
        ],
      ),
    );
  }
}

// ─── Avatar ───────────────────────────────────────────────────────────────────
class _MedicamentoAvatar extends StatelessWidget {
  final String? imagenUrl;
  final VoidCallback? onTap;
  const _MedicamentoAvatar({this.imagenUrl, this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasImage = imagenUrl != null && imagenUrl!.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: hasImage
                ? Image.file(
                    File(imagenUrl!),
                    width: 52,
                    height: 52,
                    cacheWidth: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder(),
                  )
                : _placeholder(),
          ),
          Positioned(
            right: -3,
            bottom: -3,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Icon(
                hasImage
                    ? Icons.camera_alt_rounded
                    : Icons.add_a_photo_outlined,
                color: Colors.white,
                size: 9,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: const Icon(
        Icons.medication_outlined,
        color: AppColors.accent,
        size: 26,
      ),
    );
  }
}

// ─── Bottom sheet helpers ─────────────────────────────────────────────────────
class _Sheet extends StatelessWidget {
  final List<Widget> children;
  const _Sheet({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          ...children,
          const SizedBox(height: AppSpacing.s8),
        ],
      ),
    );
  }
}

class _SheetTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _SheetTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: AppColors.textPrimary,
        ),
      ),
      onTap: onTap,
    );
  }
}
