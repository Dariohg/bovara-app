import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'package:archive/archive_io.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../database/app_database.dart';
import '../utils/app_logger.dart';
import '../../features/ganado/domain/ganado_domain_constants.dart';
import '../../features/home/presentation/providers/home_providers.dart';

class LegacyMigrationService {
  final WidgetRef ref;

  LegacyMigrationService(this.ref);

  Future<MigrationResult> migrateFromLegacyBackup(File zipFile) async {
    AppLogger.info(
      'LegacyMigrationService',
      'Iniciando migración legacy V8 (mapeo 1 a 1).',
    );
    int importedGanado = 0;
    final List<String> errors = [];

    final Map<int, int> idMap = {};
    final Map<int, Map<String, int>> pendingRelations = {};

    Database? oldDb;

    try {
      // 1. CARPETAS
      final tempDir = await getTemporaryDirectory();
      final appDocDir = await getApplicationDocumentsDirectory();
      final extractionPath =
          '${tempDir.path}/migration_extract_${DateTime.now().millisecondsSinceEpoch}';
      await Directory(extractionPath).create(recursive: true);

      // 2. DESCOMPRIMIR
      final bytes = await zipFile.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);

      String? dbPath;
      for (final file in archive) {
        final filename = file.name;
        if (file.isFile) {
          final data = file.content as List<int>;
          final fullPath = '$extractionPath/$filename';
          final fileDir = Directory(p.dirname(fullPath));
          if (!await fileDir.exists()) await fileDir.create(recursive: true);
          await File(fullPath).writeAsBytes(data);

          if ((filename.endsWith('bovara_database') ||
                  filename.endsWith('.db')) &&
              !filename.endsWith('-wal') &&
              !filename.endsWith('-shm')) {
            dbPath = fullPath;
          }
        }
      }

      if (dbPath == null) {
        return MigrationResult(
          success: false,
          message: 'No se encontró DB en el ZIP',
        );
      }

      // 3. LEER DB
      oldDb = await openDatabase(dbPath, readOnly: true);
      final List<Map<String, dynamic>> oldGanadoList = await oldDb.query(
        'ganado',
      );
      AppLogger.info(
        'LegacyMigrationService',
        'Procesando ${oldGanadoList.length} registros legacy.',
      );

      final ganadoRepo = ref.read(ganadoRepositoryProvider);

      // 4. IMPORTAR GANADO
      for (var row in oldGanadoList) {
        try {
          final int oldId = _getInt(row, ['id', '_id']) ?? 0;

          // --- CORRECCIÓN LÓGICA (V8) ---
          // Mapeo directo 1 a 1. Sin inventar cruces.

          // 1. Arete va a Arete
          String rawArete =
              _getString(row, ['numeroArete', 'arete', 'numero']) ?? '';

          // 2. Nombre va a Nombre
          final String? rawNombre = _getString(row, ['apodo', 'nombre', 'alias']);

          // 3. Limpieza básica del arete
          // Si viene vacío o nulo, le ponemos 'SN' para que la base de datos no reclame,
          // pero NO le ponemos el nombre.
          if (rawArete.trim().isEmpty) {
            rawArete = 'SN';
          }

          // 4. Seguridad de longitud SOLO para el arete real
          // Si el arete REAL tiene más de 10 dígitos, lo cortamos por seguridad de DB.
          // Pero "Chileanitapp" ahora está en rawNombre, así que no será afectado aquí.
          if (rawArete.length > 10) {
            rawArete = rawArete.substring(0, 10);
          }

          // ------------------------------

          final String sexo =
              _getString(row, ['sexo', 'gender'])?.toLowerCase() ?? 'hembra';
          final String estado =
              _getString(row, ['estado', 'status'])?.toLowerCase() ??
              GanadoEstado.activo;
          final String? color = _getString(row, ['color', 'pelaje']);

          String tipoRecuperado =
              _getString(row, ['tipo', 'type'])?.toLowerCase() ?? '';
          if (tipoRecuperado.isEmpty) {
            tipoRecuperado = (sexo == 'macho') ? 'toro' : 'vaca';
          }

          final DateTime? fechaNac = _getDate(row, [
            'fechaNacimiento',
            'fecha_nacimiento',
            'birthDate',
          ]);
          final String? notas = _getString(row, [
            'nota',
            'notas',
            'descripcion',
          ]);
          final String? oldImgPath = _getString(row, [
            'imagenUrl',
            'foto',
            'imagen',
          ]);

          String? newImagePath;
          if (oldImgPath != null) {
            newImagePath = await _procesarImagenCentralizada(
              oldImgPath,
              extractionPath,
              appDocDir,
            );
          }

          final entry = GanadoCompanion(
            numeroArete: Value(rawArete), // Arete limpio
            nombre: Value(rawNombre), // Nombre original
            sexo: Value(sexo),
            tipo: Value(tipoRecuperado),
            color: Value(color),
            fechaNacimiento: Value(fechaNac),
            estado: Value(estado),
            notas: Value(notas),
            fechaRegistro: Value(DateTime.now()),
            imagenUrl: Value(newImagePath),
            madreId: const Value(null),
            padreId: const Value(null),
          );

          final newId = await ganadoRepo.insertGanado(entry);

          if (oldId != 0) {
            idMap[oldId] = newId;
            final int? oldMadreId = _getInt(row, ['madreId', 'madre_id']);
            final int? oldPadreId = _getInt(row, ['padreId', 'padre_id']);

            if (oldMadreId != null || oldPadreId != null) {
              pendingRelations[newId] = {};
              if (oldMadreId != null) {
                pendingRelations[newId]!['madre'] = oldMadreId;
              }
              if (oldPadreId != null) {
                pendingRelations[newId]!['padre'] = oldPadreId;
              }
            }
          }
          importedGanado++;
        } catch (e, s) {
          errors.add("Error ID ${row['id']}: $e");
          AppLogger.warn(
            'LegacyMigrationService',
            'Error procesando fila legacy: $e\n$s',
          );
        }
      }

      // 5. RELACIONAR PADRES
      for (final entry in pendingRelations.entries) {
        final childNewId = entry.key;
        final relations = entry.value;
        final int? newMadreId = relations['madre'] != null
            ? idMap[relations['madre']]
            : null;
        final int? newPadreId = relations['padre'] != null
            ? idMap[relations['padre']]
            : null;

        if (newMadreId != null || newPadreId != null) {
          await ganadoRepo.actualizarPadres(
            childId: childNewId,
            madreId: newMadreId,
            padreId: newPadreId,
          );
        }
      }
    } catch (e, s) {
      AppLogger.error(
        'LegacyMigrationService',
        'Error fatal en migración legacy',
        error: e,
        stackTrace: s,
      );
      return MigrationResult(success: false, message: 'Error: $e');
    } finally {
      await oldDb?.close();
    }

    return MigrationResult(
      success: true,
      message: 'Migración finalizada. $importedGanado importados.',
      errors: errors.isNotEmpty ? errors : null,
    );
  }

  // --- HELPERS ---
  String? _getString(Map row, List<String> keys) {
    for (var k in keys) {
      if (row[k] != null && row[k].toString().isNotEmpty) {
        return row[k].toString();
      }
    }
    return null;
  }

  int? _getInt(Map row, List<String> keys) {
    for (var k in keys) {
      if (row[k] != null) return int.tryParse(row[k].toString());
    }
    return null;
  }

  DateTime? _getDate(Map row, List<String> keys) {
    for (var k in keys) {
      final val = row[k];
      if (val == null) continue;
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      if (val is String) return DateTime.tryParse(val);
    }
    return null;
  }

  // Lógica centralizada de imágenes (Documents/)
  Future<String?> _procesarImagenCentralizada(
    String oldPath,
    String extractPath,
    Directory appDocDir,
  ) async {
    try {
      final filename = p.basename(oldPath);

      final candidates = [
        '$extractPath/$oldPath',
        '$extractPath/images/$filename',
        '$extractPath/$filename',
      ];

      File? source;
      for (var c in candidates) {
        if (await File(c).exists()) {
          source = File(c);
          break;
        }
      }

      if (source == null) return null;

      // GUARDAR EN RAÍZ
      final newPath = '${appDocDir.path}/$filename';

      await source.copy(newPath);

      return newPath;
    } catch (_) {
      return null;
    }
  }
}

class MigrationResult {
  final bool success;
  final String message;
  final List<String>? errors;

  MigrationResult({required this.success, required this.message, this.errors});
}
