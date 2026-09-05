import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../theme/app_theme.dart';
import 'app_logger.dart';

class PermissionService {
  // ─────────────────────────────────────────────────────────────────────────
  // Cámara
  // ─────────────────────────────────────────────────────────────────────────
  static Future<bool> solicitarCamara(BuildContext context) async {
    final status = await Permission.camera.status;
    if (!context.mounted) return false;

    if (status.isGranted) return true;

    if (status.isPermanentlyDenied) {
      await _mostrarDialogoConfiguracion(
        context,
        titulo: 'Cámara desactivada',
        mensaje:
            'Para tomar fotos, activa el permiso de cámara '
            'en Configuración > Bovara > Cámara.',
      );
      return false;
    }

    if (status.isDenied) {
      final confirmed = await _mostrarDialogo(
        context,
        icono: Icons.camera_alt,
        titulo: 'Permiso de cámara',
        mensaje:
            'Bovara necesita acceso a tu cámara para '
            'tomar fotos de tus animales y medicamentos.',
        boton: 'Permitir cámara',
      );
      if (!confirmed) return false;
    }

    try {
      final result = await Permission.camera.request();
      if (result.isGranted) return true;

      // Fallback iOS: en ciertas versiones/escenarios el estado puede quedar
      // inconsistente justo después de aceptar el prompt.
      if (Platform.isIOS && !result.isPermanentlyDenied) return true;
      return false;
    } catch (e, st) {
      AppLogger.error(e, st, 'PermissionService.camera');
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Galería / Fotos
  // ─────────────────────────────────────────────────────────────────────────
  static Future<bool> solicitarGaleria(BuildContext context) async {
    // En iOS el picker del sistema puede funcionar sin otorgar acceso completo
    // a la librería; evitar bloquear el flujo por estados inconsistentes.
    if (Platform.isIOS) return true;

    final status = await Permission.photos.status;
    if (!context.mounted) return false;

    if (status.isGranted || status.isLimited) return true;

    if (status.isPermanentlyDenied) {
      await _mostrarDialogoConfiguracion(
        context,
        titulo: 'Fotos desactivadas',
        mensaje:
            'Para seleccionar fotos, activa el permiso '
            'en Configuración > Bovara > Fotos.',
      );
      return false;
    }

    if (status.isDenied) {
      final confirmed = await _mostrarDialogo(
        context,
        icono: Icons.photo_library,
        titulo: 'Acceso a fotos',
        mensaje:
            'Bovara necesita acceso a tu galería para '
            'seleccionar fotos existentes de tus animales.',
        boton: 'Permitir acceso',
      );
      if (!confirmed) return false;
    }

    try {
      final result = await Permission.photos.request();
      return result.isGranted || result.isLimited;
    } catch (e, st) {
      AppLogger.error(e, st, 'PermissionService.galeria');
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Notificaciones
  // ─────────────────────────────────────────────────────────────────────────
  static Future<bool> solicitarNotificaciones(BuildContext context) async {
    final status = await Permission.notification.status;
    if (!context.mounted) return false;

    if (status.isGranted) return true;
    if (status.isPermanentlyDenied) return false;

    if (status.isDenied) {
      final confirmed = await _mostrarDialogo(
        context,
        icono: Icons.notifications_active,
        titulo: 'Recordatorios',
        mensaje:
            'Activa las notificaciones para recibir '
            'recordatorios de vacunas y partos programados.',
        boton: 'Activar recordatorios',
      );
      if (!confirmed) return false;
    }

    try {
      final result = await Permission.notification.request();
      return result.isGranted;
    } catch (e, st) {
      AppLogger.error(e, st, 'PermissionService.notificaciones');
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Diálogo de explicación (antes del prompt del SO)
  // ─────────────────────────────────────────────────────────────────────────
  static Future<bool> _mostrarDialogo(
    BuildContext context, {
    required IconData icono,
    required String titulo,
    required String mensaje,
    required String boton,
  }) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            title: Row(
              children: [
                Icon(icono, color: AppColors.accent),
                const SizedBox(width: 12),
                Text(titulo, style: const TextStyle(fontSize: 18)),
              ],
            ),
            content: Text(
              mensaje,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text(
                  'Ahora no',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                ),
                child: Text(boton, style: const TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ) ??
        false;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Diálogo para abrir Ajustes (permiso permanentemente denegado)
  // ─────────────────────────────────────────────────────────────────────────
  static Future<void> _mostrarDialogoConfiguracion(
    BuildContext context, {
    required String titulo,
    required String mensaje,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
        title: Text(titulo),
        content: Text(
          mensaje,
          style: const TextStyle(fontSize: 15, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
            ),
            child: const Text(
              'Abrir Configuración',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
