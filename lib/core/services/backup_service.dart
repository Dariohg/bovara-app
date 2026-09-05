import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:drift/drift.dart' as drift;
import 'package:intl/intl.dart';

import '../database/app_database.dart';
import '../theme/app_theme.dart';
import '../utils/app_logger.dart';
import '../utils/snackbar_utils.dart';
import '../../features/ganado/domain/ganado_domain_constants.dart';
import 'backup_contract_utils.dart';
import 'backup_import_feedback.dart';
import 'backup_import_preflight.dart';
import 'backup_restore_rollback.dart';
import 'encryption_service.dart';
import 'image_storage_service.dart';

const String _kAppVersion = '1.2.0';
const int _kSchemaVersion = 26;
const int _kBackupFormatVersion = 2;

class BackupService {
  static bool _operationInProgress = false;

  // ═══════════════════════════════════════════════════════════════
  // FASE 1 — EXPORTAR HATO COMPLETO (.bovara)
  // ═══════════════════════════════════════════════════════════════

  Future<void> exportarBackup(BuildContext context, WidgetRef ref) async {
    if (_operationInProgress) {
      if (context.mounted) {
        SnackbarUtils.showError(context, 'Ya hay una operación de respaldo en curso');
      }
      return;
    }
    _operationInProgress = true;
    _showProgressDialog(context, 'Generando respaldo del hato...');

    try {
      final db = ref.read(appDatabaseProvider);
      final appDir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(appDir.path, 'bovara_db.sqlite');
      final dbFile = File(dbPath);

      if (!await dbFile.exists()) {
        if (context.mounted) Navigator.of(context).pop();
        if (context.mounted) {
          SnackbarUtils.showError(
            context,
            'No hay base de datos para exportar',
          );
        }
        return;
      }

      // Build ganado_export.json (used for merge import)
      // Batch-load all data in 7 queries instead of 6*N (N+1 fix)
      final allGanado = await db.ganadoDao.getAllGanado();
      final allVacunas = await db.saludDao.getAllEventosSanitarios();
      final allPesajes = await db.ganadoDao.getAllPesajes();
      final allRepro = await db.reproduccionDao.getAllEventosReproductivos();
      final allLactancias = await db.produccionDao.getAllLactancias();
      final allProduccion = await db.produccionDao.getAllProduccion();
      final allFotos = await db.ganadoDao.getAllFotos();

      // Group by ganado_id for O(1) lookup
      final vacunasByGanado = <int, List<EventosSanitario>>{};
      for (final v in allVacunas) {
        (vacunasByGanado[v.ganadoId] ??= []).add(v);
      }
      final pesajesByGanado = <int, List<Pesaje>>{};
      for (final p0 in allPesajes) {
        (pesajesByGanado[p0.ganadoId] ??= []).add(p0);
      }
      final reproByGanado = <int, List<EventosReproductivo>>{};
      for (final r in allRepro) {
        (reproByGanado[r.ganadoId] ??= []).add(r);
      }
      final lactanciasByGanado = <int, List<Lactancia>>{};
      for (final l in allLactancias) {
        (lactanciasByGanado[l.ganadoId] ??= []).add(l);
      }
      final produccionByGanado = <int, List<ProduccionLecheData>>{};
      for (final pr in allProduccion) {
        (produccionByGanado[pr.ganadoId] ??= []).add(pr);
      }
      final fotosByGanado = <int, List<GanadoFoto>>{};
      for (final f in allFotos) {
        (fotosByGanado[f.ganadoId] ??= []).add(f);
      }
      final lactanciaById = {for (final l in allLactancias) l.id: l};

      final exportList = <Map<String, dynamic>>[];
      for (final g in allGanado) {
        final vacunas = vacunasByGanado[g.id] ?? [];
        final pesajes = pesajesByGanado[g.id] ?? [];
        final reproduccion = reproByGanado[g.id] ?? [];
        final lactancias = lactanciasByGanado[g.id] ?? [];
        final produccion = produccionByGanado[g.id] ?? [];
        final fotos = fotosByGanado[g.id] ?? [];

        exportList.add({
          'ganado': _ganadoToJson(g),
          'pesajes': pesajes.map(_pesajeToJson).toList(),
          'vacunas': vacunas.map(_vacunaToJson).toList(),
          'reproduccion': reproduccion.map(_reproduccionToJson).toList(),
          'lactancias': lactancias.map(_lactanciaToJson).toList(),
          'produccion': produccion
              .map(
                (p0) => _produccionToJson(
                  p0,
                  lactancia: p0.lactanciaId != null
                      ? lactanciaById[p0.lactanciaId!]
                      : null,
                ),
              )
              .toList(),
          'fotos_meta': fotos
              .map(
                (f) => {
                  'fileName': p.basename(f.fotoPath),
                  'fechaCaptura': f.fechaCaptura.toIso8601String(),
                  'nota': f.nota,
                },
              )
              .toList(),
        });
      }

      final exportJson = jsonEncode(exportList);
      final exportChecksum = sha256
          .convert(BackupContractUtils.utf8BytesFromJsonString(exportJson))
          .toString();

      final manifest = {
        'tipo': 'hato',
        'backupFormatVersion': _kBackupFormatVersion,
        'schemaVersion': _kSchemaVersion,
        'fecha': DateTime.now().toIso8601String(),
        'totalAnimales': allGanado.length,
        'appVersion': _kAppVersion,
        'dataFile': 'ganado_export.json',
        'checksumAlgorithm': 'sha256',
        'checksum': exportChecksum,
      };

      final timestamp = DateFormat('yyyyMMdd').format(DateTime.now());
      final zipName = 'bovara_hato_$timestamp.bovara';

      // Build in system temp (always writable, no permission needed)
      final sysTemp = await getTemporaryDirectory();
      final zipPath = p.join(sysTemp.path, zipName);

      final encoder = ZipFileEncoder();
      encoder.create(zipPath);

      // ganado_export.json
      final exportFile = File(p.join(sysTemp.path, '_export_tmp.json'));
      await exportFile.writeAsString(exportJson);
      await encoder.addFile(exportFile, 'ganado_export.json');
      await exportFile.delete();

      // manifest.json (after checksum is finalized)
      final manifestFile = File(p.join(sysTemp.path, '_manifest_tmp.json'));
      await manifestFile.writeAsString(jsonEncode(manifest));
      await encoder.addFile(manifestFile, 'manifest.json');
      await manifestFile.delete();

      // SQLite DB files
      await encoder.addFile(dbFile, 'bovara_db.sqlite');
      final walFile = File(p.join(appDir.path, 'bovara_db.sqlite-wal'));
      final shmFile = File(p.join(appDir.path, 'bovara_db.sqlite-shm'));
      if (await walFile.exists()) {
        await encoder.addFile(walFile, 'bovara_db.sqlite-wal');
      }
      if (await shmFile.exists()) {
        await encoder.addFile(shmFile, 'bovara_db.sqlite-shm');
      }

      // Solo imágenes referenciadas por la DB (evita basura/duplicados huérfanos).
      int imageCount = 0;
      final referencedImages = await _collectReferencedImagePaths(db);
      for (final imagePath in referencedImages) {
        final file = File(imagePath);
        if (!await file.exists()) continue;
        final ext = p.extension(file.path).toLowerCase();
        if (ext != '.jpg' && ext != '.jpeg' && ext != '.png') continue;
        await encoder.addFile(file, 'images/${p.basename(file.path)}');
        imageCount++;
      }

      encoder.close();

      // Encrypt the ZIP file with AES-256
      final hexKey = await EncryptionService.getOrCreateDbKey();
      final plainBytes = await File(zipPath).readAsBytes();
      final encryptedBytes = EncryptionService.encryptBackup(plainBytes, hexKey);
      await File(zipPath).writeAsBytes(encryptedBytes);

      // Copy to publicly accessible location so the user can find it
      final publicPath = await _obtenerRutaPublica(zipName);
      await File(zipPath).copy(publicPath);

      // Cleanup: temp zip + old temp_backups dir
      try {
        await File(zipPath).delete();
      } catch (_) {}
      try {
        final oldTempBackups = Directory(p.join(appDir.path, 'temp_backups'));
        if (await oldTempBackups.exists()) {
          await oldTempBackups.delete(recursive: true);
        }
      } catch (_) {}

      if (!context.mounted) return;
      Navigator.of(context).pop(); // dismiss progress

      final locationLabel = Platform.isAndroid
          ? 'Descargas/Bovara/'
          : 'Archivos → Bovara';

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Respaldo Listo'),
          content: Text(
            'Archivo guardado en $locationLabel\n\n'
            'Animales: ${allGanado.length}  •  Imágenes: $imageCount\n\n'
            'Compártelo por WhatsApp o guárdalo en Drive.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cerrar'),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.share),
              label: const Text('Compartir'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(ctx);
                Share.shareXFiles([
                  XFile(publicPath),
                ], text: 'Respaldo Bovara $timestamp');
              },
            ),
          ],
        ),
      );
    } catch (e, s) {
      AppLogger.error(
        'BackupService.exportarBackup',
        'Error exportando hato',
        error: e,
        stackTrace: s,
      );
      if (context.mounted) Navigator.of(context).pop();
      if (context.mounted) {
        SnackbarUtils.showError(context, 'Error al generar respaldo. Intenta de nuevo.');
      }
    } finally {
      _operationInProgress = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // FASE 2 — EXPORTAR ANIMAL INDIVIDUAL (.bovara)
  // ═══════════════════════════════════════════════════════════════

  Future<void> exportarAnimalIndividual(
    BuildContext context,
    int ganadoId,
    WidgetRef ref,
  ) async {
    _showProgressDialog(context, 'Preparando ficha del animal...');

    try {
      final db = ref.read(appDatabaseProvider);
      final animal = await db.ganadoDao.getGanadoById(ganadoId).first;
      if (animal == null) throw 'Animal no encontrado';

      final vacunas = await db.saludDao.getHistorialPorAnimal(ganadoId);
      final pesajes = await db.ganadoDao.watchPesajesPorAnimal(ganadoId).first;
      final reproduccion = await db.reproduccionDao
          .watchHistorialPorAnimal(ganadoId)
          .first;
      final lactancias = await db.produccionDao.getLactanciasByGanado(ganadoId);
      final lactanciaById = {for (final l in lactancias) l.id: l};
      final produccion = await db.produccionDao.getProduccion(ganadoId).first;
      final fotos = await db.ganadoDao.watchFotosPorAnimal(ganadoId).first;

      // Parent names as text — IDs differ between devices
      String? madreTexto;
      String? padreTexto;
      if (animal.madreId != null) {
        final madre = await db.ganadoDao.getGanadoById(animal.madreId!).first;
        madreTexto = madre?.nombre ?? madre?.numeroArete;
      }
      if (animal.padreId != null) {
        final padre = await db.ganadoDao.getGanadoById(animal.padreId!).first;
        padreTexto = padre?.nombre ?? padre?.numeroArete;
      }
      // Fallback to stored padreNombre text field
      padreTexto ??= animal.padreNombre;

      final animalJson = {
        'ganado': _ganadoToJson(animal),
        'madreNombre': madreTexto,
        'padreNombre': padreTexto,
        'pesajes': pesajes.map(_pesajeToJson).toList(),
        'vacunas': vacunas.map(_vacunaToJson).toList(),
        'reproduccion': reproduccion.map(_reproduccionToJson).toList(),
        'lactancias': lactancias.map(_lactanciaToJson).toList(),
        'produccion': produccion
            .map(
              (p0) => _produccionToJson(
                p0,
                lactancia: p0.lactanciaId != null
                    ? lactanciaById[p0.lactanciaId!]
                    : null,
              ),
            )
            .toList(),
        'fotos_meta': fotos
            .map(
              (f) => {
                'fileName': p.basename(f.fotoPath),
                'fechaCaptura': f.fechaCaptura.toIso8601String(),
                'nota': f.nota,
              },
            )
            .toList(),
      };

      final identifier = (animal.nombre ?? animal.numeroArete ?? 'animal')
          .replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
      final timestamp = DateFormat('yyyyMMdd').format(DateTime.now());
      final zipName = 'bovara_animal_${identifier}_$timestamp.bovara';
      final tempDir = await getTemporaryDirectory();
      final zipPath = p.join(tempDir.path, zipName);

      final encoder = ZipFileEncoder();
      encoder.create(zipPath);

      final animalJsonString = jsonEncode(animalJson);
      final animalChecksum = sha256
          .convert(
            BackupContractUtils.utf8BytesFromJsonString(animalJsonString),
          )
          .toString();

      // manifest.json
      final manifestFile = File(p.join(tempDir.path, '_mf_tmp.json'));
      await manifestFile.writeAsString(
        jsonEncode({
          'tipo': 'animal',
          'backupFormatVersion': _kBackupFormatVersion,
          'schemaVersion': _kSchemaVersion,
          'fecha': DateTime.now().toIso8601String(),
          'arete': animal.numeroArete,
          'nombre': animal.nombre,
          'appVersion': _kAppVersion,
          'dataFile': 'animal.json',
          'checksumAlgorithm': 'sha256',
          'checksum': animalChecksum,
        }),
      );
      await encoder.addFile(manifestFile, 'manifest.json');
      await manifestFile.delete();

      // animal.json
      final animalFile = File(p.join(tempDir.path, '_animal_tmp.json'));
      await animalFile.writeAsString(animalJsonString);
      await encoder.addFile(animalFile, 'animal.json');
      await animalFile.delete();

      // Profile + gallery images under images/
      if (animal.imagenUrl != null && animal.imagenUrl!.isNotEmpty) {
        final img = File(animal.imagenUrl!);
        if (await img.exists()) {
          await encoder.addFile(img, 'images/${p.basename(animal.imagenUrl!)}');
        }
      }
      for (final f in fotos) {
        final img = File(f.fotoPath);
        if (await img.exists()) {
          await encoder.addFile(img, 'images/${p.basename(f.fotoPath)}');
        }
      }

      encoder.close();

      if (!context.mounted) return;
      Navigator.of(context).pop(); // dismiss progress

      await Share.shareXFiles([
        XFile(zipPath),
      ], text: 'Ficha de ${animal.nombre ?? animal.numeroArete} — Bovara');
    } catch (e, s) {
      AppLogger.error(
        'BackupService.exportarAnimalIndividual',
        'Error exportando animal',
        error: e,
        stackTrace: s,
      );
      if (context.mounted) Navigator.of(context).pop();
      if (context.mounted) {
        SnackbarUtils.showError(context, 'Error al exportar el animal. Intenta de nuevo.');
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // FASE 3 — IMPORTAR UNIFICADO (.bovara / .zip / .json)
  // ═══════════════════════════════════════════════════════════════

  Future<void> importarBackup(BuildContext context, WidgetRef ref) async {
    if (_operationInProgress) {
      if (context.mounted) {
        SnackbarUtils.showError(context, 'Ya hay una operación de respaldo en curso');
      }
      return;
    }
    _operationInProgress = true;
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles();

      if (result == null || result.files.isEmpty) return;

      final filePath = result.files.single.path;
      if (filePath == null) return;

      final ext = p.extension(filePath).toLowerCase();

      if (ext != '.bovara' && ext != '.zip' && ext != '.json') {
        if (context.mounted) {
          SnackbarUtils.showError(
            context,
            'Selecciona un archivo .bovara válido',
          );
        }
        return;
      }

      if (ext == '.json') {
        final content = await File(filePath).readAsString();
        final jsonData = jsonDecode(content) as Map<String, dynamic>;
        if (!context.mounted) return;
        await _importarAnimalDesdeJson(context, ref, jsonData, {});
        return;
      }

      // Read ZIP / .bovara (decrypt if needed)
      final fileSize = await File(filePath).length();
      if (fileSize > 500 * 1024 * 1024) {
        throw Exception(
          'El archivo es demasiado grande (${(fileSize / 1024 / 1024).toStringAsFixed(0)} MB). '
          'Máximo permitido: 500 MB.',
        );
      }
      var bytes = await File(filePath).readAsBytes();

      // Decrypt encrypted backups (backward-compatible with legacy plain ZIPs)
      if (EncryptionService.isEncryptedBackup(bytes)) {
        final hexKey = await EncryptionService.getOrCreateDbKey();
        final decrypted = EncryptionService.decryptBackup(bytes, hexKey);
        if (decrypted == null) {
          if (context.mounted) {
            SnackbarUtils.showError(
              context,
              'No se pudo descifrar el respaldo. Clave incorrecta.',
            );
          }
          return;
        }
        bytes = decrypted;
      }

      final archive = ZipDecoder().decodeBytes(bytes);

      // Zip bomb protection: reject if total decompressed size exceeds 2 GB
      const maxDecompressedBytes = 2 * 1024 * 1024 * 1024;
      int totalDecompressed = 0;
      for (final file in archive) {
        if (file.isFile) {
          totalDecompressed += file.size;
          if (totalDecompressed > maxDecompressedBytes) {
            throw Exception(
              'El archivo descomprimido excede el límite permitido. '
              'Posible archivo corrupto o malicioso.',
            );
          }
        }
      }

      final Map<String, List<int>> archiveFiles = {};
      String? manifestJson;

      for (final file in archive) {
        if (!file.isFile) continue;
        // Path traversal protection: reject entries with suspicious names
        final name = file.name;
        if (name.contains('..') ||
            name.startsWith('/') ||
            name.startsWith('\\') ||
            p.basename(name).isEmpty) {
          AppLogger.warn(
            'BackupService',
            'Skipping archive entry with suspicious name: $name',
          );
          continue;
        }
        final data = file.content as List<int>;
        if (name == 'manifest.json') {
          manifestJson = utf8.decode(data);
        }
        archiveFiles[name] = data;
      }

      Map<String, dynamic>? manifest;
      if (manifestJson != null) {
        manifest = jsonDecode(manifestJson) as Map<String, dynamic>;
      }

      final preflight = BackupImportPreflight.evaluate(
        archiveFiles: archiveFiles,
        manifest: manifest,
        supportedSchemaVersion: _kSchemaVersion,
        supportedBackupFormatVersion: _kBackupFormatVersion,
      );
      if (!preflight.isValid) {
        if (!context.mounted) return;
        BackupImportFeedback.showPreflightFailure(context, preflight);
        return;
      }

      if (!context.mounted) return;
      if (preflight.kind == BackupImportKind.hato) {
        await _mostrarDialogoImportHato(context, ref, archiveFiles, manifest);
      } else if (preflight.kind == BackupImportKind.animal) {
        await _mostrarDialogoImportAnimal(context, ref, archiveFiles, manifest);
      } else {
        SnackbarUtils.showError(context, 'Formato de archivo no reconocido');
      }
    } catch (e, s) {
      AppLogger.error(
        'BackupService.importarBackup',
        'Error leyendo archivo de respaldo',
        error: e,
        stackTrace: s,
      );
      if (context.mounted) {
        SnackbarUtils.showError(context, 'No se pudo leer el archivo. Verifica que sea un respaldo válido.');
      }
    } finally {
      _operationInProgress = false;
    }
  }

  // ─── Hato: diálogo Reemplazar / Fusionar ────────────────────────

  Future<void> _mostrarDialogoImportHato(
    BuildContext context,
    WidgetRef ref,
    Map<String, List<int>> archiveFiles,
    Map<String, dynamic>? manifest,
  ) async {
    final totalAnimales = manifest?['totalAnimales'] as int? ?? 0;
    final fechaStr = manifest?['fecha'] != null
        ? DateFormat('dd/MM/yyyy HH:mm').format(_parseDate(manifest!['fecha']))
        : 'Desconocida';

    final opcion = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Importar Hato'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Fecha del respaldo: $fechaStr'),
            Text('Animales en el archivo: $totalAnimales'),
            const SizedBox(height: 16),
            const Text(
              '¿Cómo deseas importar?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Fusionar: agrega animales nuevos, conserva los tuyos.\n'
              'Reemplazar: borra TODO y carga el respaldo.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.merge, size: 18),
            label: const Text('Fusionar'),
            onPressed: () => Navigator.pop(ctx, 'fusionar'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.swap_horiz, size: 18),
            label: const Text('Reemplazar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, 'reemplazar'),
          ),
        ],
      ),
    );

    if (opcion == null || !context.mounted) return;

    if (opcion == 'reemplazar') {
      final confirmar = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('⚠️ Confirmar reemplazo'),
          content: const Text(
            'Se borrarán TODOS tus datos actuales y serán '
            'reemplazados por los del respaldo.\n\n'
            'Esta acción NO se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('SÍ, REEMPLAZAR TODO'),
            ),
          ],
        ),
      );
      if (confirmar != true || !context.mounted) return;
      await _importarHatoReemplazar(context, ref, archiveFiles, manifest);
    } else {
      await _importarHatoFusionar(context, ref, archiveFiles, manifest);
    }
  }

  Future<void> _importarHatoReemplazar(
    BuildContext context,
    WidgetRef ref,
    Map<String, List<int>> archiveFiles,
    Map<String, dynamic>? manifest,
  ) async {
    _showProgressDialog(context, 'Restaurando datos...');

    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(p.join(appDir.path, 'images'));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    final dbPath = p.join(appDir.path, 'bovara_db.sqlite');
    final dbWalPath = p.join(appDir.path, 'bovara_db.sqlite-wal');
    final dbShmPath = p.join(appDir.path, 'bovara_db.sqlite-shm');
    final dbBackupPath = p.join(appDir.path, 'bovara_db.pre_restore_backup');
    final dbIncomingPath = p.join(appDir.path, 'bovara_db.incoming_restore');
    bool dbReplaced = false;

    try {
      final controller = ref.read(appDatabaseProvider.notifier);

      // 1) Validar checksum de payload si está disponible
      final exportBytes = archiveFiles['ganado_export.json'];
      final manifestChecksum = manifest?['checksum'] as String?;
      if (manifestChecksum != null && manifestChecksum.isNotEmpty) {
        if (exportBytes == null) {
          throw Exception('Falta ganado_export.json para validar checksum.');
        }
        final isValid = BackupContractUtils.verifySha256(
          payloadBytes: exportBytes,
          expectedChecksum: manifestChecksum,
        );
        if (!isValid) {
          throw Exception('El respaldo está corrupto o fue modificado.');
        }
      }

      // 2) Cerrar DB actual para liberar file handles
      await controller.closeCurrentConnection();
      await Future.delayed(const Duration(milliseconds: 500));

      // 3) Limpiar WAL/SHM para evitar estados stale
      try {
        if (await File(dbWalPath).exists()) await File(dbWalPath).delete();
        if (await File(dbShmPath).exists()) await File(dbShmPath).delete();
      } catch (_) {}

      // Pequeña pausa para asegurar sincronización de FS.
      await Future.delayed(const Duration(milliseconds: 200));

      // 4) Extraer DB de respaldo a archivo temporal y restaurar imágenes
      File? incomingDbFile;
      int restoredImages = 0;

      for (final entry in archiveFiles.entries) {
        final name = entry.key;
        final data = entry.value;

        if (name == 'bovara_db.sqlite' || name.endsWith('/bovara_db.sqlite')) {
          incomingDbFile = File(dbIncomingPath);
          if (await incomingDbFile.exists()) await incomingDbFile.delete();
          await incomingDbFile.writeAsBytes(data, flush: true);

          // Verify SQLite magic bytes: "SQLite format 3\0"
          final headerBytes = await incomingDbFile
              .openRead(0, 16)
              .expand((x) => x)
              .take(16)
              .toList();
          if (!BackupContractUtils.isSQLiteHeader(headerBytes)) {
            await incomingDbFile.delete();
            throw Exception('El archivo no es una base de datos válida.');
          }
        } else {
          final ext = p.extension(name).toLowerCase();
          if (ext == '.jpg' || ext == '.jpeg' || ext == '.png') {
            final targetPath = p.join(imagesDir.path, p.basename(name));
            await File(targetPath).writeAsBytes(data, flush: true);
            restoredImages++;
          }
        }
      }

      if (incomingDbFile == null || !await incomingDbFile.exists()) {
        throw Exception('El archivo no contiene una base de datos válida.');
      }

      // 5) Backup local de DB actual para rollback
      final currentDb = File(dbPath);
      final backupDb = File(dbBackupPath);
      if (await backupDb.exists()) {
        await backupDb.delete();
      }
      if (await currentDb.exists()) {
        await currentDb.copy(dbBackupPath);
      }

      // 6) Swap atómico simple (replace DB)
      if (await currentDb.exists()) {
        await currentDb.delete();
      }
      await incomingDbFile.copy(dbPath);
      await incomingDbFile.delete();
      dbReplaced = true;

      // 7) Reabrir DB desde disco y refrescar providers sin reiniciar app
      await controller.reloadFromDisk();
      await ImageStorageService().optimizeAndRepair(
        ref.read(appDatabaseProvider),
      );

      if (!context.mounted) return;
      Navigator.of(context).pop();
      SnackbarUtils.showSuccess(
        context,
        'Importación completada. Imágenes restauradas: $restoredImages',
      );
    } catch (e, s) {
      AppLogger.error(
        'BackupService._importarHatoReemplazar',
        'Error restaurando hato',
        error: e,
        stackTrace: s,
      );

      // Rollback best-effort si ya hubo reemplazo de DB
      try {
        await BackupRestoreRollback.rollbackIfNeeded(
          dbReplaced: dbReplaced,
          backupPath: dbBackupPath,
          dbPath: dbPath,
          reloadDatabase: () =>
              ref.read(appDatabaseProvider.notifier).reloadFromDisk(),
        );
      } catch (_) {}

      if (context.mounted) Navigator.of(context).pop();
      if (context.mounted) {
        SnackbarUtils.showError(context, 'Error al restaurar los datos. Intenta de nuevo.');
      }
    } finally {
      // Limpieza de staging
      try {
        final incoming = File(dbIncomingPath);
        if (await incoming.exists()) await incoming.delete();
      } catch (_) {}
    }
  }

  Future<void> _importarHatoFusionar(
    BuildContext context,
    WidgetRef ref,
    Map<String, List<int>> archiveFiles,
    Map<String, dynamic>? manifest,
  ) async {
    _showProgressDialog(context, 'Fusionando datos...');

    try {
      final exportBytes = archiveFiles['ganado_export.json'];
      if (exportBytes == null) {
        if (context.mounted) Navigator.of(context).pop();
        if (context.mounted) {
          SnackbarUtils.showError(
            context,
            'El archivo no tiene datos para fusionar.\n'
            "Usa 'Reemplazar todo' para restaurar este respaldo.",
          );
        }
        return;
      }

      final manifestChecksum = manifest?['checksum'] as String?;
      if (manifestChecksum != null && manifestChecksum.isNotEmpty) {
        final isValid = BackupContractUtils.verifySha256(
          payloadBytes: exportBytes,
          expectedChecksum: manifestChecksum,
        );
        if (!isValid) {
          if (context.mounted) Navigator.of(context).pop();
          if (context.mounted) {
            SnackbarUtils.showError(
              context,
              'El archivo está corrupto o fue modificado.',
            );
          }
          return;
        }
      }

      final exportJson = jsonDecode(utf8.decode(exportBytes)) as List<dynamic>;
      final db = ref.read(appDatabaseProvider);
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(p.join(appDir.path, 'images'));
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }
      int insertados = 0;
      int omitidos = 0;

      for (final item in exportJson) {
        final gMap = item['ganado'] as Map<String, dynamic>;
        final arete = _normalizeArete(gMap['numeroArete'] as String?);

        // Skip if arete already exists — conservar el local
        if (arete != null) {
          final existing = await db.ganadoDao.getGanadoByArete(arete);
          if (existing != null) {
            omitidos++;
            continue;
          }
        }

        // Copy profile image before transaction
        String? newProfilePath;
        if (gMap['imagenUrl'] != null) {
          final imgName = p.basename(gMap['imagenUrl'].toString());
          final imgBytes = archiveFiles['images/$imgName'];
          if (imgBytes != null) {
            final targetPath = p.join(imagesDir.path, imgName);
            await File(targetPath).writeAsBytes(imgBytes);
            newProfilePath = targetPath;
          }
        }

        await db.transaction(() async {
          final companion = _ganadoCompanionFromJson(gMap).copyWith(
            imagenUrl: newProfilePath != null
                ? drift.Value(newProfilePath)
                : const drift.Value.absent(),
          );
          final ganadoId = await db.ganadoDao.insertGanado(companion);

          for (final pItem in (item['pesajes'] as List? ?? [])) {
            await db.ganadoDao.insertPesaje(
              PesajesCompanion(
                ganadoId: drift.Value(ganadoId),
                fecha: drift.Value(_parseDate(pItem['fecha'])),
                peso: drift.Value((pItem['peso'] as num).toDouble()),
                notas: drift.Value(pItem['notas'] as String?),
              ),
            );
          }

          for (final v in (item['vacunas'] as List? ?? [])) {
            final vacuna = (v as Map).cast<String, dynamic>();
            final medicamentoId = await _resolveMedicamentoId(db, vacuna);
            await db.saludDao.insertEvento(
              _sanitarioFromJson(
                vacuna,
                ganadoId,
                medicamentoIdOverride: medicamentoId,
              ),
            );
          }

          for (final r in (item['reproduccion'] as List? ?? [])) {
            await db.reproduccionDao.insertEvento(
              _reproduccionFromJson(r, ganadoId),
            );
          }

          final lactanciaRefMap = <String, int>{};
          for (final l in (item['lactancias'] as List? ?? [])) {
            final lact = (l as Map).cast<String, dynamic>();
            final inserted = await db.produccionDao.insertLactancia(
              _lactanciaFromJson(lact, ganadoId),
            );
            final ref = (lact['ref'] as String?)?.trim();
            if (ref != null && ref.isNotEmpty) {
              lactanciaRefMap[ref] = inserted;
            }
          }

          for (final prod in (item['produccion'] as List? ?? [])) {
            final p = (prod as Map).cast<String, dynamic>();
            final lactanciaId = _resolveLactanciaImportId(
              produccionJson: p,
              lactanciaRefMap: lactanciaRefMap,
            );
            await db.produccionDao.insertProduccion(
              ProduccionLecheCompanion(
                ganadoId: drift.Value(ganadoId),
                lactanciaId: drift.Value(lactanciaId),
                fecha: drift.Value(_parseDate(p['fecha'])),
                litros: drift.Value((p['litros'] as num).toDouble()),
              ),
            );
          }

          for (final fMeta in (item['fotos_meta'] as List? ?? [])) {
            final fileName = p.basename(fMeta['fileName'] as String? ?? '');
            if (fileName.isEmpty) continue;
            final imgBytes = archiveFiles['images/$fileName'];
            if (imgBytes != null) {
              final targetPath = p.join(imagesDir.path, fileName);
              await File(targetPath).writeAsBytes(imgBytes);
              await db.ganadoDao.insertFoto(
                GanadoFotosCompanion(
                  ganadoId: drift.Value(ganadoId),
                  fotoPath: drift.Value(targetPath),
                  fechaCaptura: drift.Value(_parseDate(fMeta['fechaCaptura'])),
                  nota: drift.Value(fMeta['nota'] as String?),
                ),
              );
            }
          }
        });

        insertados++;
      }

      await ImageStorageService().optimizeAndRepair(db);

      if (!context.mounted) return;
      Navigator.of(context).pop();
      SnackbarUtils.showSuccess(
        context,
        'Fusión completa: $insertados importados, $omitidos omitidos (duplicados)',
      );
    } catch (e, s) {
      AppLogger.error(
        'BackupService._importarHatoFusionar',
        'Error fusionando hato',
        error: e,
        stackTrace: s,
      );
      if (context.mounted) Navigator.of(context).pop();
      if (context.mounted) {
        SnackbarUtils.showError(context, 'Error al fusionar los datos. Intenta de nuevo.');
      }
    }
  }

  // ─── Animal: diálogo preview + Agregar / Fusionar ────────────────

  Future<void> _mostrarDialogoImportAnimal(
    BuildContext context,
    WidgetRef ref,
    Map<String, List<int>> archiveFiles,
    Map<String, dynamic>? manifest,
  ) async {
    final animalBytes =
        archiveFiles['animal.json'] ?? archiveFiles['data.json'];
    if (animalBytes == null) {
      SnackbarUtils.showError(
        context,
        'No se encontró el archivo de datos del animal',
      );
      return;
    }

    final manifestChecksum = manifest?['checksum'] as String?;
    if (manifestChecksum != null && manifestChecksum.isNotEmpty) {
      final isValid = BackupContractUtils.verifySha256(
        payloadBytes: animalBytes,
        expectedChecksum: manifestChecksum,
      );
      if (!isValid) {
        SnackbarUtils.showError(
          context,
          'El archivo del animal está corrupto o fue modificado.',
        );
        return;
      }
    }

    final jsonData =
        jsonDecode(utf8.decode(animalBytes)) as Map<String, dynamic>;
    final gMap = (jsonData['ganado'] ?? jsonData) as Map<String, dynamic>;

    final arete = _normalizeArete(gMap['numeroArete'] as String?);
    final areteLabel = arete ?? 'Sin arete';
    final nombre = gMap['nombre'] as String? ?? 'Sin nombre';
    final tipo = gMap['tipo'] as String? ?? '';
    final sexo = gMap['sexo'] as String? ?? '';

    final db = ref.read(appDatabaseProvider);
    final existing = arete != null
        ? await db.ganadoDao.getGanadoByArete(arete)
        : null;

    if (!context.mounted) return;

    final opcion = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Importar Animal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text('Arete: $areteLabel'),
                  Text('$tipo — $sexo'),
                ],
              ),
            ),
            if (existing != null) ...[
              const SizedBox(height: 12),
              const Text(
                '⚠️ Ya existe un animal con este arete.',
                style: TextStyle(
                  color: Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              '¿Cómo deseas importarlo?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          if (existing != null)
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx, 'fusionar'),
              child: const Text('Fusionar con existente'),
            ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, 'nuevo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
            ),
            child: const Text('Agregar como nuevo'),
          ),
        ],
      ),
    );

    if (opcion == null || !context.mounted) return;

    await _importarAnimalDesdeJson(
      context,
      ref,
      jsonData,
      archiveFiles,
      fusionarConExistente: opcion == 'fusionar',
      existingId: existing?.id,
    );
  }

  Future<void> _importarAnimalDesdeJson(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> jsonData,
    Map<String, List<int>> archiveFiles, {
    bool fusionarConExistente = false,
    int? existingId,
  }) async {
    _showProgressDialog(context, 'Importando animal...');

    try {
      final db = ref.read(appDatabaseProvider);
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(p.join(appDir.path, 'images'));
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      // Support new format ('ganado' key) and legacy format (flat map)
      final isLegacy = jsonData.containsKey('meta');
      final gMap = (jsonData['ganado'] ?? jsonData) as Map<String, dynamic>;

      int ganadoId;
      int registros = 0;

      // Copy profile image before DB transaction
      String? newProfilePath;
      if (gMap['imagenUrl'] != null) {
        final imgName = p.basename(gMap['imagenUrl'].toString());
        final imgBytes =
            archiveFiles['images/$imgName'] ??
            archiveFiles['profile_$imgName'] ??
            archiveFiles[imgName];
        if (imgBytes != null) {
          final targetPath = p.join(imagesDir.path, imgName);
          await File(targetPath).writeAsBytes(imgBytes);
          newProfilePath = targetPath;
        }
      }

      await db.transaction(() async {
        if (fusionarConExistente && existingId != null) {
          ganadoId = existingId;
          await db.ganadoDao.updateGanado(
            _ganadoCompanionFromJson(gMap).copyWith(
              id: drift.Value(ganadoId),
              imagenUrl: newProfilePath != null
                  ? drift.Value(newProfilePath)
                  : const drift.Value.absent(),
            ),
          );
        } else {
          ganadoId = await db.ganadoDao.insertGanado(
            _ganadoCompanionFromJson(gMap).copyWith(
              imagenUrl: newProfilePath != null
                  ? drift.Value(newProfilePath)
                  : const drift.Value.absent(),
            ),
          );
        }

        for (final pItem in (jsonData['pesajes'] as List? ?? [])) {
          await db.ganadoDao.insertPesaje(
            PesajesCompanion(
              ganadoId: drift.Value(ganadoId),
              fecha: drift.Value(_parseDate(pItem['fecha'])),
              peso: drift.Value((pItem['peso'] as num).toDouble()),
              notas: drift.Value(pItem['notas'] as String?),
            ),
          );
          registros++;
        }

        for (final v in (jsonData['vacunas'] as List? ?? [])) {
          final vacuna = (v as Map).cast<String, dynamic>();
          final medicamentoId = await _resolveMedicamentoId(db, vacuna);
          await db.saludDao.insertEvento(
            _sanitarioFromJson(
              vacuna,
              ganadoId,
              medicamentoIdOverride: medicamentoId,
            ),
          );
          registros++;
        }

        if (!isLegacy) {
          for (final r in (jsonData['reproduccion'] as List? ?? [])) {
            await db.reproduccionDao.insertEvento(
              _reproduccionFromJson(r, ganadoId),
            );
            registros++;
          }

          final lactanciaRefMap = <String, int>{};
          for (final l in (jsonData['lactancias'] as List? ?? [])) {
            final lact = (l as Map).cast<String, dynamic>();
            final inserted = await db.produccionDao.insertLactancia(
              _lactanciaFromJson(lact, ganadoId),
            );
            final ref = (lact['ref'] as String?)?.trim();
            if (ref != null && ref.isNotEmpty) {
              lactanciaRefMap[ref] = inserted;
            }
            registros++;
          }

          for (final prod in (jsonData['produccion'] as List? ?? [])) {
            final p = (prod as Map).cast<String, dynamic>();
            final lactanciaId = _resolveLactanciaImportId(
              produccionJson: p,
              lactanciaRefMap: lactanciaRefMap,
            );
            await db.produccionDao.insertProduccion(
              ProduccionLecheCompanion(
                ganadoId: drift.Value(ganadoId),
                lactanciaId: drift.Value(lactanciaId),
                fecha: drift.Value(_parseDate(p['fecha'])),
                litros: drift.Value((p['litros'] as num).toDouble()),
              ),
            );
            registros++;
          }
        }

        for (final fMeta in (jsonData['fotos_meta'] as List? ?? [])) {
          final fileName = p.basename(fMeta['fileName'] as String? ?? '');
          if (fileName.isEmpty) continue;
          final imgBytes =
              archiveFiles['images/$fileName'] ?? archiveFiles[fileName];
          if (imgBytes != null) {
            final targetPath = p.join(imagesDir.path, fileName);
            await File(targetPath).writeAsBytes(imgBytes);
            await db.ganadoDao.insertFoto(
              GanadoFotosCompanion(
                ganadoId: drift.Value(ganadoId),
                fotoPath: drift.Value(targetPath),
                fechaCaptura: drift.Value(_parseDate(fMeta['fechaCaptura'])),
                nota: drift.Value(fMeta['nota'] as String?),
              ),
            );
            registros++;
          }
        }
      });

      await ImageStorageService().optimizeAndRepair(db);

      if (!context.mounted) return;
      Navigator.of(context).pop();
      SnackbarUtils.showSuccess(
        context,
        "${fusionarConExistente ? 'Animal actualizado' : 'Animal importado'}: $registros registros",
      );
    } catch (e, s) {
      AppLogger.error(
        'BackupService._importarAnimalDesdeJson',
        'Error importando animal',
        error: e,
        stackTrace: s,
      );
      if (context.mounted) Navigator.of(context).pop();
      if (context.mounted) {
        SnackbarUtils.showError(context, 'Error al importar el animal. Intenta de nuevo.');
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // LEGACY ALIASES (backward compatibility)
  // ═══════════════════════════════════════════════════════════════

  /// Backward-compat: settings screen called this without ref.
  /// Now requires ref for building ganado_export.json.
  Future<void> restaurarBackup(BuildContext context, WidgetRef ref) =>
      importarBackup(context, ref);

  Future<void> exportarAnimalCompleto(
    BuildContext context,
    int ganadoId,
    WidgetRef ref,
  ) => exportarAnimalIndividual(context, ganadoId, ref);

  Future<void> importarAnimalCompleto(BuildContext context, WidgetRef ref) =>
      importarBackup(context, ref);

  // ═══════════════════════════════════════════════════════════════
  // SERIALIZATION HELPERS
  // ═══════════════════════════════════════════════════════════════

  Map<String, dynamic> _ganadoToJson(GanadoData g) => {
    'id': g.id,
    'numeroArete': g.numeroArete,
    'nombre': g.nombre,
    'sexo': g.sexo,
    'tipo': g.tipo,
    'color': g.color,
    'estado': g.estado,
    'notas': g.notas,
    'fechaNacimiento': g.fechaNacimiento?.toIso8601String(),
    'fechaRegistro': g.fechaRegistro.toIso8601String(),
    'imagenUrl': g.imagenUrl,
    'padreNombre': g.padreNombre,
    'areteBoton': g.areteBoton,
    'areteBandera': g.areteBandera,
    'raza': g.raza,
  };

  Map<String, dynamic> _pesajeToJson(Pesaje pe) => {
    'fecha': pe.fecha.toIso8601String(),
    'peso': pe.peso,
    'notas': pe.notas,
  };

  Map<String, dynamic> _vacunaToJson(EventosSanitario v) => {
    'fecha': v.fecha.toIso8601String(),
    'tipo': v.tipo,
    'producto': v.producto,
    'medicamentoId': v.medicamentoId,
    'dosis': v.dosis,
    'observaciones': v.observaciones,
    'proximaDosis': v.proximaDosis?.toIso8601String(),
    'esLote': v.esLote,
    'loteId': v.loteId,
  };

  Map<String, dynamic> _reproduccionToJson(EventosReproductivo r) => {
    'tipoEvento': r.tipoEvento,
    'fechaEvento': r.fechaEvento.toIso8601String(),
    'resultado': r.resultado,
    'fechaProbableParto': r.fechaProbableParto?.toIso8601String(),
    'observaciones': r.observaciones,
  };

  String _lactanciaRef(Lactancia l) =>
      '${l.fechaInicio.toIso8601String()}|${l.nombreReferencia.trim()}';

  Map<String, dynamic> _lactanciaToJson(Lactancia l) => {
    'ref': _lactanciaRef(l),
    'fechaInicio': l.fechaInicio.toIso8601String(),
    'fechaFin': l.fechaFin?.toIso8601String(),
    'nombreReferencia': l.nombreReferencia,
    'estado': l.estado,
    'notas': l.notas,
  };

  Map<String, dynamic> _produccionToJson(
    ProduccionLecheData p0, {
    Lactancia? lactancia,
  }) => {
    'fecha': p0.fecha.toIso8601String(),
    'litros': p0.litros,
    'lactanciaRef': lactancia == null ? null : _lactanciaRef(lactancia),
  };

  GanadoCompanion _ganadoCompanionFromJson(Map<String, dynamic> g) =>
      GanadoCompanion(
        numeroArete: drift.Value(_normalizeArete(g['numeroArete'] as String?)),
        nombre: drift.Value(g['nombre'] as String?),
        sexo: drift.Value(g['sexo'] as String? ?? 'hembra'),
        tipo: drift.Value(g['tipo'] as String? ?? 'vaca'),
        color: drift.Value(g['color'] as String?),
        estado: drift.Value(g['estado'] as String? ?? GanadoEstado.activo),
        notas: drift.Value(g['notas'] as String?),
        fechaNacimiento: drift.Value(
          g['fechaNacimiento'] != null
              ? DateTime.tryParse(g['fechaNacimiento'] as String)
              : null,
        ),
        fechaRegistro: g['fechaRegistro'] != null
            ? drift.Value(_parseDate(g['fechaRegistro']))
            : const drift.Value.absent(),
        padreNombre: drift.Value(g['padreNombre'] as String?),
        areteBoton: g['areteBoton'] != null
            ? drift.Value(g['areteBoton'] as bool)
            : const drift.Value.absent(),
        areteBandera: g['areteBandera'] != null
            ? drift.Value(g['areteBandera'] as bool)
            : const drift.Value.absent(),
        raza: drift.Value(g['raza'] as String?),
      );

  EventosSanitariosCompanion _sanitarioFromJson(
    Map<String, dynamic> v,
    int ganadoId, {
    int? medicamentoIdOverride,
  }) => EventosSanitariosCompanion(
    ganadoId: drift.Value(ganadoId),
    fecha: drift.Value(_parseDate(v['fecha'])),
    tipo: drift.Value(v['tipo'] as String? ?? ''),
    producto: drift.Value(v['producto'] as String? ?? ''),
    medicamentoId: drift.Value(
      medicamentoIdOverride ?? (v['medicamentoId'] as num?)?.toInt(),
    ),
    dosis: drift.Value(v['dosis'] as String?),
    observaciones: drift.Value(v['observaciones'] as String?),
    proximaDosis: drift.Value(
      v['proximaDosis'] != null
          ? DateTime.tryParse(v['proximaDosis'] as String)
          : null,
    ),
    esLote: v['esLote'] != null
        ? drift.Value(v['esLote'] as bool)
        : const drift.Value.absent(),
    loteId: v['loteId'] != null
        ? drift.Value(v['loteId'] as String)
        : const drift.Value.absent(),
  );

  Future<int?> _resolveMedicamentoId(
    AppDatabase db,
    Map<String, dynamic> vacunaJson,
  ) async {
    final producto = (vacunaJson['producto'] as String? ?? '').trim();
    if (producto.isEmpty) return null;

    final existing = await db
        .customSelect(
          '''
      SELECT id
      FROM medicamentos
      WHERE lower(trim(nombre)) = lower(trim(?))
      LIMIT 1
      ''',
          variables: [drift.Variable.withString(producto)],
          readsFrom: {db.medicamentos},
        )
        .getSingleOrNull();
    if (existing != null) {
      return existing.read<int>('id');
    }

    try {
      return await db.medicamentosDao.insertMedicamento(
        MedicamentosCompanion(nombre: drift.Value(producto)),
      );
    } catch (_) {
      // Si hubo carrera por el índice único, re-consultamos el canónico.
      final raced = await db
          .customSelect(
            '''
        SELECT id
        FROM medicamentos
        WHERE lower(trim(nombre)) = lower(trim(?))
        LIMIT 1
        ''',
            variables: [drift.Variable.withString(producto)],
            readsFrom: {db.medicamentos},
          )
          .getSingleOrNull();
      return raced?.read<int>('id');
    }
  }

  EventosReproductivosCompanion _reproduccionFromJson(
    Map<String, dynamic> r,
    int ganadoId,
  ) => EventosReproductivosCompanion(
    ganadoId: drift.Value(ganadoId),
    tipoEvento: drift.Value(r['tipoEvento'] as String? ?? ''),
    fechaEvento: drift.Value(_parseDate(r['fechaEvento'])),
    resultado: drift.Value(r['resultado'] as String?),
    fechaProbableParto: drift.Value(
      r['fechaProbableParto'] != null
          ? DateTime.tryParse(r['fechaProbableParto'] as String)
          : null,
    ),
    observaciones: drift.Value(r['observaciones'] as String?),
  );

  LactanciasCompanion _lactanciaFromJson(
    Map<String, dynamic> l,
    int ganadoId,
  ) => LactanciasCompanion(
    ganadoId: drift.Value(ganadoId),
    fechaInicio: drift.Value(_parseDate(l['fechaInicio'])),
    fechaFin: drift.Value(
      l['fechaFin'] != null ? DateTime.tryParse(l['fechaFin'] as String) : null,
    ),
    nombreReferencia: drift.Value(
      (l['nombreReferencia'] as String? ?? '').trim(),
    ),
    estado: drift.Value((l['estado'] as String? ?? 'activa').trim()),
    notas: drift.Value(l['notas'] as String?),
  );

  int? _resolveLactanciaImportId({
    required Map<String, dynamic> produccionJson,
    required Map<String, int> lactanciaRefMap,
  }) {
    final ref = (produccionJson['lactanciaRef'] as String?)?.trim();
    if (ref == null || ref.isEmpty) return null;
    return lactanciaRefMap[ref];
  }

  // ═══════════════════════════════════════════════════════════════
  // UI HELPERS
  // ═══════════════════════════════════════════════════════════════

  void _showProgressDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LinearProgressIndicator(color: Color(0xFF4CAF50)),
            const SizedBox(height: 20),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // INFRASTRUCTURE HELPERS
  // ═══════════════════════════════════════════════════════════════

  /// Returns a publicly accessible path for the given file name.
  /// Android → Downloads/Bovara/   iOS → app Documents/
  DateTime _parseDate(dynamic value, {DateTime? fallback}) {
    if (value == null) return fallback ?? DateTime.now();
    try {
      return DateTime.parse(value as String);
    } catch (_) {
      return fallback ?? DateTime.now();
    }
  }

  String? _normalizeArete(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  Future<String> _obtenerRutaPublica(String fileName) async {
    Directory targetDir;
    if (Platform.isAndroid) {
      Directory? dl;
      try {
        dl = await getDownloadsDirectory();
      } catch (_) {}
      dl ??= Directory('/storage/emulated/0/Download');
      targetDir = Directory(p.join(dl.path, 'Bovara'));
    } else {
      targetDir = await getApplicationDocumentsDirectory();
    }
    if (!await targetDir.exists()) await targetDir.create(recursive: true);
    return p.join(targetDir.path, fileName);
  }

  Future<Set<String>> _collectReferencedImagePaths(AppDatabase db) async {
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
      out.add(row.read<String>('path'));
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
      out.add(row.read<String>('path'));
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
      out.add(row.read<String>('path'));
    }

    return out;
  }
}
