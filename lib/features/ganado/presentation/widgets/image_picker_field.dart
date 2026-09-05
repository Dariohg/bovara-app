import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/theme/app_theme.dart';

class ImagePickerField extends StatelessWidget {
  final String? imagePath;
  final Function(String) onImageSelected;

  const ImagePickerField({
    super.key,
    this.imagePath,
    required this.onImageSelected,
  });

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final bool granted;
    if (source == ImageSource.camera) {
      granted = await PermissionService.solicitarCamara(context);
    } else {
      granted = await PermissionService.solicitarGaleria(context);
    }
    if (!granted) return;

    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        onImageSelected(pickedFile.path);
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo abrir la cámara/galería. Revisa permisos e intenta de nuevo.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = imagePath != null;

    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceSub,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        image: hasImage
            ? DecorationImage(
                image: FileImage(File(imagePath!)),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Empty state
          if (!hasImage)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: const Icon(
                    Icons.add_a_photo_rounded,
                    size: 26,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Agregar foto',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Cámara o galería',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),

          // Botones inferiores
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(AppRadius.xl),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: hasImage
                      ? Colors.black.withValues(alpha: 0.45)
                      : AppColors.border.withValues(alpha: 0.6),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _PickerButton(
                      icon: Icons.photo_library_rounded,
                      label: 'Galería',
                      onTap: () => _pickImage(context, ImageSource.gallery),
                      light: hasImage,
                    ),
                    Container(
                      width: 1,
                      height: 20,
                      color: hasImage
                          ? Colors.white.withValues(alpha: 0.3)
                          : AppColors.textDisabled,
                    ),
                    _PickerButton(
                      icon: Icons.camera_alt_rounded,
                      label: 'Cámara',
                      onTap: () => _pickImage(context, ImageSource.camera),
                      light: hasImage,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool light;

  const _PickerButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.light,
  });

  @override
  Widget build(BuildContext context) {
    final color = light ? Colors.white : AppColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
