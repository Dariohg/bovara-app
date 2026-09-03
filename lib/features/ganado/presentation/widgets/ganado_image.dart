import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../../../core/services/app_logger.dart';

class GanadoImage extends StatelessWidget {
  final String? imagenUrl;
  final String sexo; // 'macho' o 'hembra'
  final double size; // Tamaño
  final bool isCircle; // ¿Redondo o cuadrado?

  const GanadoImage({
    super.key,
    required this.imagenUrl,
    required this.sexo,
    this.size = 50,
    this.isCircle = true,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Si no hay URL, mostrar icono por defecto
    if (imagenUrl == null || imagenUrl!.isEmpty) {
      return _buildPlaceholder();
    }

    // 2. Si hay URL, usar cargador inteligente (busca y optimiza)
    return FutureBuilder<File?>(
      future: _resolvePath(imagenUrl!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildContainer(color: const Color(0xFFE8ECEF));
        }
        if (snapshot.hasData && snapshot.data != null) {
          return _buildImage(snapshot.data!);
        }
        return _buildPlaceholder(); // Si falló (no existe archivo)
      },
    );
  }

  // --- AQUÍ ESTÁ LA OPTIMIZACIÓN DE MEMORIA ---
  Widget _buildImage(File file) {
    if (isCircle) {
      return ClipOval(
        child: Image.file(
          file,
          width: size,
          height: size,
          fit: BoxFit.cover,
          // CLAVE: Carga una versión pequeña en memoria (Ej: 100px)
          // Esto evita que la lista se trabe.
          cacheWidth: (size * 2).toInt(),
          errorBuilder: (_,__,___) => _buildPlaceholder(),
        ),
      );
    } else {
      return Image.file(
        file,
        fit: BoxFit.cover,
        // CLAVE: Para banners grandes, limitamos a 800px de ancho
        cacheWidth: 800,
        errorBuilder: (_,__,___) => _buildPlaceholder(),
      );
    }
  }

  Widget _buildPlaceholder() {
    final icon = sexo.toLowerCase().contains('macho') ? Icons.male : Icons.female;
    return _buildContainer(
      color: const Color(0xFFF3F4F6),
      child: Icon(icon, size: size * 0.6, color: const Color(0xFF9CA3AF)),
    );
  }

  Widget _buildContainer({Color? color, Widget? child}) {
    if (isCircle) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: child,
      );
    } else {
      return Container(
        width: double.infinity,
        height: double.infinity, // Ocupa todo el espacio disponible
        color: color,
        alignment: Alignment.center,
        child: child,
      );
    }
  }

  // --- REPARACIÓN DE RUTAS (iOS/Android) ---
  Future<File?> _resolvePath(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) return file;

      // Si no existe (por cambio de ruta en iOS), buscar en Documents
      final appDir = await getApplicationDocumentsDirectory();
      final filename = p.basename(path);

      final fixedPath = File('${appDir.path}/$filename');
      if (await fixedPath.exists()) return fixedPath;

      return null;
    } catch (e, st) {
      AppLogger.error(e, st, 'GanadoImage');
      return null;
    }
  }
}