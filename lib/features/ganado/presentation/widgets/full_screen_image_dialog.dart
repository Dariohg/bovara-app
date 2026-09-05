import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';

class FullScreenImageDialog extends StatelessWidget {
  final String imagePath;
  final DateTime? date;
  final String? note;

  const FullScreenImageDialog({
    super.key,
    required this.imagePath,
    this.date,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent, // Fondo transparente
      insetPadding: EdgeInsets.zero, // Ocupa toda la pantalla
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. IMAGEN CON ZOOM
          // Usamos InteractiveViewer para permitir pellizcar y hacer zoom
          SizedBox.expand(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Image.file(
                File(imagePath),
                fit: BoxFit.contain,
                semanticLabel: 'Foto del animal',
              ),
            ),
          ),

          // 2. FECHA (Arriba a la izquierda, solo si se proporcionó)
          if (date != null)
            Positioned(
              top: 50,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(AppRadius.xxl),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.white, size: 14),
                    const SizedBox(width: AppSpacing.s8),
                    Text(
                      DateFormat('dd MMM yyyy, hh:mm a', 'es_MX').format(date!),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),

          // 3. BOTÓN CERRAR (Arriba a la derecha)
          Positioned(
            top: 40,
            right: 16,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.of(context).pop(),
              tooltip: 'Cerrar',
            ),
          ),

          // 4. NOTA (Abajo, si existe)
          if (note != null && note!.isNotEmpty)
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nota:',
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.bold
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      note!,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      textAlign: TextAlign.left,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}