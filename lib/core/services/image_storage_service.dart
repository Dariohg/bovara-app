import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/app_database.dart';
import '../utils/app_logger.dart';

class ImageStorageResult {
  final int repairedPaths;
  final int optimizedFiles;
  final int deletedFiles;

  const ImageStorageResult({
    required this.repairedPaths,
    required this.optimizedFiles,
    required this.deletedFiles,
  });
}

/// Normaliza almacenamiento de imágenes sin pérdida de datos:
/// - Repara rutas rotas por cambio de contenedor/plataforma.
/// - Centraliza archivos en Documents/images.
/// - Comprime a JPG y deduplica por hash de contenido.
/// - Solo borra archivos antiguos cuando ya no están referenciados.
class ImageStorageService {
  Future<ImageStorageResult> optimizeAndRepair(AppDatabase db) async {
    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(p.join(appDir.path, 'images'));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final ganadoList = await db.ganadoDao.getAllGanado();
    final fotosList = await db.ganadoDao.getAllFotos();
    final medList = await db.medicamentosDao.getAllMedicamentos();

    int repairedPaths = 0;
    int optimizedFiles = 0;
    final oldPathsToDelete = <String>{};

    for (final g in ganadoList) {
      final migrated = await _migratePath(
        originalPath: g.imagenUrl,
        appDir: appDir,
        imagesDir: imagesDir,
      );
      if (migrated == null) continue;
      if (migrated.updatedPath != g.imagenUrl) {
        await db.ganadoDao.updateGanadoImagePath(g.id, migrated.updatedPath);
        repairedPaths++;
      }
      if (migrated.optimized) optimizedFiles++;
      if (migrated.oldPathToDelete != null) {
        oldPathsToDelete.add(migrated.oldPathToDelete!);
      }
    }

    for (final f in fotosList) {
      final migrated = await _migratePath(
        originalPath: f.fotoPath,
        appDir: appDir,
        imagesDir: imagesDir,
      );
      if (migrated == null) continue;
      if (migrated.updatedPath != f.fotoPath) {
        await db.ganadoDao.updateFotoPath(f.id, migrated.updatedPath!);
        repairedPaths++;
      }
      if (migrated.optimized) optimizedFiles++;
      if (migrated.oldPathToDelete != null) {
        oldPathsToDelete.add(migrated.oldPathToDelete!);
      }
    }

    for (final m in medList) {
      final migrated = await _migratePath(
        originalPath: m.imagenUrl,
        appDir: appDir,
        imagesDir: imagesDir,
      );
      if (migrated == null) continue;
      if (migrated.updatedPath != m.imagenUrl) {
        await db.medicamentosDao.updateImagenMedicamento(
          m.id,
          migrated.updatedPath,
        );
        repairedPaths++;
      }
      if (migrated.optimized) optimizedFiles++;
      if (migrated.oldPathToDelete != null) {
        oldPathsToDelete.add(migrated.oldPathToDelete!);
      }
    }

    final referenced = await _allReferencedImagePaths(db);
    int deletedFiles = 0;
    for (final oldPath in oldPathsToDelete) {
      if (!oldPath.startsWith(appDir.path)) continue;
      if (referenced.contains(oldPath)) continue;
      final file = File(oldPath);
      try {
        if (await file.exists()) {
          await file.delete();
          deletedFiles++;
        }
      } catch (e, st) {
        AppLogger.error(
          'ImageStorageService.optimizeAndRepair',
          'Failed to delete old file: $oldPath',
          error: e,
          stackTrace: st,
        );
      }
    }

    AppLogger.info(
      'ImageStorageService',
      'Optimización completada: repaired=$repairedPaths optimized=$optimizedFiles deleted=$deletedFiles',
    );

    return ImageStorageResult(
      repairedPaths: repairedPaths,
      optimizedFiles: optimizedFiles,
      deletedFiles: deletedFiles,
    );
  }

  Future<Set<String>> _allReferencedImagePaths(AppDatabase db) async {
    final out = <String>{};

    final ganadoRows = await db
        .customSelect(
          '''
      SELECT imagen_url AS path
      FROM ganado
      WHERE imagen_url IS NOT NULL
        AND trim(imagen_url) != ''
    ''',
          readsFrom: {db.ganado},
        )
        .get();
    for (final row in ganadoRows) {
      final v = row.read<String>('path');
      if (v.isNotEmpty) out.add(v);
    }

    final fotosRows = await db
        .customSelect(
          '''
      SELECT foto_path AS path
      FROM ganado_fotos
      WHERE trim(foto_path) != ''
    ''',
          readsFrom: {db.ganadoFotos},
        )
        .get();
    for (final row in fotosRows) {
      final v = row.read<String>('path');
      if (v.isNotEmpty) out.add(v);
    }

    final medRows = await db
        .customSelect(
          '''
      SELECT imagen_url AS path
      FROM medicamentos
      WHERE imagen_url IS NOT NULL
        AND trim(imagen_url) != ''
    ''',
          readsFrom: {db.medicamentos},
        )
        .get();
    for (final row in medRows) {
      final v = row.read<String>('path');
      if (v.isNotEmpty) out.add(v);
    }

    return out;
  }

  Future<_MigratedPath?> _migratePath({
    required String? originalPath,
    required Directory appDir,
    required Directory imagesDir,
  }) async {
    if (originalPath == null || originalPath.trim().isEmpty) return null;

    final sourceFile = await _resolveExistingFile(
      originalPath.trim(),
      appDir: appDir,
      imagesDir: imagesDir,
    );
    if (sourceFile == null) return null;

    final bytes = await sourceFile.readAsBytes();
    final hash = sha256.convert(bytes).toString();
    final canonicalPath = p.join(imagesDir.path, '$hash.jpg');
    final canonicalFile = File(canonicalPath);

    bool optimized = false;
    if (!await canonicalFile.exists()) {
      try {
        final compressed = await FlutterImageCompress.compressAndGetFile(
          sourceFile.absolute.path,
          canonicalPath,
          quality: 70,
          minWidth: 1280,
          minHeight: 1280,
        );
        if (compressed == null || !await File(compressed.path).exists()) {
          await sourceFile.copy(canonicalPath);
        }
      } catch (e, st) {
        AppLogger.error(
          'ImageStorageService._migratePath',
          'Compression failed, falling back to copy',
          error: e,
          stackTrace: st,
        );
        await sourceFile.copy(canonicalPath);
      }
      optimized = true;
    }

    final oldToDelete = sourceFile.path == canonicalPath
        ? null
        : sourceFile.path;
    return _MigratedPath(
      updatedPath: canonicalPath,
      optimized: optimized,
      oldPathToDelete: oldToDelete,
    );
  }

  Future<File?> _resolveExistingFile(
    String rawPath, {
    required Directory appDir,
    required Directory imagesDir,
  }) async {
    final candidates = <String>[
      rawPath,
      p.join(imagesDir.path, p.basename(rawPath)),
      p.join(appDir.path, p.basename(rawPath)),
    ];

    for (final c in candidates) {
      final file = File(c);
      if (await file.exists()) return file;
    }
    return null;
  }
}

class _MigratedPath {
  final String? updatedPath;
  final bool optimized;
  final String? oldPathToDelete;

  const _MigratedPath({
    required this.updatedPath,
    required this.optimized,
    required this.oldPathToDelete,
  });
}
