import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../utils/app_logger.dart';

class ImageService {
  /// Comprime y copia la imagen a Documents/.
  /// Retorna la nueva ruta permanente, o null si la imagen no existe.
  Future<String?> procesarImagen(String sourcePath) async {
    final file = File(sourcePath);
    if (!await file.exists()) return null;

    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(p.join(appDir.path, 'images'));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final bytes = await file.readAsBytes();
    final hash = sha256.convert(bytes).toString();
    final permanentPath = p.join(imagesDir.path, '$hash.jpg');

    if (file.path == permanentPath) return permanentPath;
    if (await File(permanentPath).exists()) return permanentPath;

    try {
      final result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        permanentPath,
        quality: 70,
        minWidth: 1024,
        minHeight: 1024,
      );
      return result?.path ?? (await file.copy(permanentPath)).path;
    } catch (e, st) {
      AppLogger.error(
        'ImageService.procesarImagen',
        'Compression failed, falling back to copy',
        error: e,
        stackTrace: st,
      );
      return (await file.copy(permanentPath)).path;
    }
  }

  /// Borra el archivo físico de la ruta dada. No lanza excepción si no existe.
  Future<void> eliminarImagen(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }

  /// Borra todas las imágenes de una lista de rutas.
  Future<void> eliminarImagenesAnimal(List<String?> paths) async {
    for (final path in paths) {
      await eliminarImagen(path);
    }
  }
}

final imageServiceProvider = Provider<ImageService>((ref) => ImageService());
