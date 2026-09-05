import 'dart:async';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import '../../features/ganado/data/ganado_tables.dart';
import '../../features/ganado/data/ganado_dao.dart';
import '../../features/salud/data/salud_tables.dart';
import '../../features/salud/data/salud_dao.dart';
import '../../features/salud/data/medicamentos_dao.dart';
import '../../features/reproduccion/data/reproduccion_tables.dart';
import '../../features/reproduccion/data/reproduccion_dao.dart';
import '../../features/produccion/data/produccion_tables.dart';
import '../../features/produccion/data/produccion_dao.dart';
import '../../features/bitacora/data/bitacora_tables.dart';
import '../../features/bitacora/data/bitacora_dao.dart';
import '../../features/finanzas/data/finanzas_tables.dart';
import '../../features/finanzas/data/finanzas_dao.dart';
import '../../features/lotes/data/lotes_tables.dart';
import '../../features/lotes/data/lotes_dao.dart';
import '../utils/app_logger.dart';
import '../services/encryption_service.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Ganado,
    GanadoFotos,
    EventosSalida,
    Pesajes,
    EventosSanitarios,
    EventosReproductivos,
    Lactancias,
    ProduccionLeche,
    Bitacora,
    Medicamentos,
    MovimientosFinancieros,
    Potreros,
    Lotes,
    GanadoLotes,
  ],
  daos: [
    GanadoDao,
    SaludDao,
    ReproduccionDao,
    ProduccionDao,
    MedicamentosDao,
    BitacoraDao,
    FinanzasDao,
    LotesDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 28;

  /// Creates BEFORE INSERT/UPDATE triggers that enforce data integrity rules
  /// the Drift schema alone cannot express (cross-column checks, enums, etc.).
  Future<void> _createValidationTriggers() async {
    // ── ganado ──────────────────────────────────────────────────────────
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS ganado_validate_insert
      BEFORE INSERT ON ganado
      BEGIN
        SELECT RAISE(ABORT, 'sexo must be macho or hembra')
        WHERE NEW.sexo NOT IN ('macho', 'hembra');
        SELECT RAISE(ABORT, 'estado must be activo, vendido, or muerto')
        WHERE NEW.estado NOT IN ('activo', 'vendido', 'muerto');
        SELECT RAISE(ABORT, 'madre must be hembra')
        WHERE NEW.madre_id IS NOT NULL
          AND EXISTS (SELECT 1 FROM ganado WHERE id = NEW.madre_id AND sexo != 'hembra');
        SELECT RAISE(ABORT, 'padre must be macho')
        WHERE NEW.padre_id IS NOT NULL
          AND EXISTS (SELECT 1 FROM ganado WHERE id = NEW.padre_id AND sexo != 'macho');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS ganado_validate_update
      BEFORE UPDATE ON ganado
      BEGIN
        SELECT RAISE(ABORT, 'sexo must be macho or hembra')
        WHERE NEW.sexo NOT IN ('macho', 'hembra');
        SELECT RAISE(ABORT, 'estado must be activo, vendido, or muerto')
        WHERE NEW.estado NOT IN ('activo', 'vendido', 'muerto');
        SELECT RAISE(ABORT, 'animal cannot be its own mother')
        WHERE NEW.madre_id IS NOT NULL AND NEW.madre_id = NEW.id;
        SELECT RAISE(ABORT, 'animal cannot be its own father')
        WHERE NEW.padre_id IS NOT NULL AND NEW.padre_id = NEW.id;
        SELECT RAISE(ABORT, 'madre must be hembra')
        WHERE NEW.madre_id IS NOT NULL
          AND EXISTS (SELECT 1 FROM ganado WHERE id = NEW.madre_id AND sexo != 'hembra');
        SELECT RAISE(ABORT, 'padre must be macho')
        WHERE NEW.padre_id IS NOT NULL
          AND EXISTS (SELECT 1 FROM ganado WHERE id = NEW.padre_id AND sexo != 'macho');
      END;
    ''');

    // ── pesajes ─────────────────────────────────────────────────────────
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS pesajes_validate_insert
      BEFORE INSERT ON pesajes
      BEGIN
        SELECT RAISE(ABORT, 'peso must be greater than 0')
        WHERE NEW.peso <= 0;
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS pesajes_validate_update
      BEFORE UPDATE ON pesajes
      BEGIN
        SELECT RAISE(ABORT, 'peso must be greater than 0')
        WHERE NEW.peso <= 0;
      END;
    ''');

    // ── produccion_leche ────────────────────────────────────────────────
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS produccion_validate_insert
      BEFORE INSERT ON produccion_leche
      BEGIN
        SELECT RAISE(ABORT, 'litros must be greater than 0')
        WHERE NEW.litros <= 0;
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS produccion_validate_update
      BEFORE UPDATE ON produccion_leche
      BEGIN
        SELECT RAISE(ABORT, 'litros must be greater than 0')
        WHERE NEW.litros <= 0;
      END;
    ''');

    // ── movimientos_financieros ─────────────────────────────────────────
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS finanzas_validate_insert
      BEFORE INSERT ON movimientos_financieros
      BEGIN
        SELECT RAISE(ABORT, 'monto must be greater than 0')
        WHERE NEW.monto <= 0;
        SELECT RAISE(ABORT, 'tipo must be ingreso or gasto')
        WHERE NEW.tipo NOT IN ('ingreso', 'gasto');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS finanzas_validate_update
      BEFORE UPDATE ON movimientos_financieros
      BEGIN
        SELECT RAISE(ABORT, 'monto must be greater than 0')
        WHERE NEW.monto <= 0;
        SELECT RAISE(ABORT, 'tipo must be ingreso or gasto')
        WHERE NEW.tipo NOT IN ('ingreso', 'gasto');
      END;
    ''');

    // ── eventos_salida ──────────────────────────────────────────────────
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS eventos_salida_validate_insert
      BEFORE INSERT ON eventos_salida
      BEGIN
        SELECT RAISE(ABORT, 'tipo_evento must be venta or muerte')
        WHERE NEW.tipo_evento NOT IN ('venta', 'muerte');
        SELECT RAISE(ABORT, 'precio_total must be >= 0')
        WHERE NEW.precio_total IS NOT NULL AND NEW.precio_total < 0;
        SELECT RAISE(ABORT, 'peso_final must be > 0')
        WHERE NEW.peso_final IS NOT NULL AND NEW.peso_final <= 0;
        SELECT RAISE(ABORT, 'precio_por_kilo must be >= 0')
        WHERE NEW.precio_por_kilo IS NOT NULL AND NEW.precio_por_kilo < 0;
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS eventos_salida_validate_update
      BEFORE UPDATE ON eventos_salida
      BEGIN
        SELECT RAISE(ABORT, 'tipo_evento must be venta or muerte')
        WHERE NEW.tipo_evento NOT IN ('venta', 'muerte');
        SELECT RAISE(ABORT, 'precio_total must be >= 0')
        WHERE NEW.precio_total IS NOT NULL AND NEW.precio_total < 0;
        SELECT RAISE(ABORT, 'peso_final must be > 0')
        WHERE NEW.peso_final IS NOT NULL AND NEW.peso_final <= 0;
        SELECT RAISE(ABORT, 'precio_por_kilo must be >= 0')
        WHERE NEW.precio_por_kilo IS NOT NULL AND NEW.precio_por_kilo < 0;
      END;
    ''');

    // ── potreros ────────────────────────────────────────────────────────
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS potreros_validate_insert
      BEFORE INSERT ON potreros
      BEGIN
        SELECT RAISE(ABORT, 'superficie must be greater than 0')
        WHERE NEW.superficie IS NOT NULL AND NEW.superficie <= 0;
        SELECT RAISE(ABORT, 'capacidad must be greater than 0')
        WHERE NEW.capacidad IS NOT NULL AND NEW.capacidad <= 0;
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS potreros_validate_update
      BEFORE UPDATE ON potreros
      BEGIN
        SELECT RAISE(ABORT, 'superficie must be greater than 0')
        WHERE NEW.superficie IS NOT NULL AND NEW.superficie <= 0;
        SELECT RAISE(ABORT, 'capacidad must be greater than 0')
        WHERE NEW.capacidad IS NOT NULL AND NEW.capacidad <= 0;
      END;
    ''');

    // ── lactancias ──────────────────────────────────────────────────────
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS lactancias_validate_insert
      BEFORE INSERT ON lactancias
      BEGIN
        SELECT RAISE(ABORT, 'estado must be activa or cerrada')
        WHERE NEW.estado NOT IN ('activa', 'cerrada');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS lactancias_validate_update
      BEFORE UPDATE ON lactancias
      BEGIN
        SELECT RAISE(ABORT, 'estado must be activa or cerrada')
        WHERE NEW.estado NOT IN ('activa', 'cerrada');
      END;
    ''');
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS medicamentos_nombre_normalized_uq_idx '
        'ON medicamentos (lower(trim(nombre)));',
      );
      await customStatement('''
        CREATE TABLE IF NOT EXISTS bitacora_event_links (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          event_key TEXT NOT NULL UNIQUE,
          modulo TEXT NOT NULL,
          bitacora_id INTEGER NOT NULL REFERENCES bitacora(id) ON DELETE CASCADE,
          ganado_id INTEGER REFERENCES ganado(id) ON DELETE SET NULL,
          fecha_evento INTEGER NOT NULL,
          created_at INTEGER NOT NULL DEFAULT (strftime('%s','now') * 1000)
        );
      ''');
      await customStatement(
        'CREATE INDEX IF NOT EXISTS bitacora_event_links_modulo_idx '
        'ON bitacora_event_links (modulo);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS bitacora_event_links_ganado_idx '
        'ON bitacora_event_links (ganado_id);',
      );
      await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS ganado_lotes_unique_idx '
        'ON ganado_lotes (ganado_id, lote_id)',
      );
      // v28 indexes
      await customStatement(
        'CREATE INDEX IF NOT EXISTS ganado_fecha_registro_idx '
        'ON ganado (fecha_registro)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS eventos_sanitarios_fecha_idx '
        'ON eventos_sanitarios (fecha)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS eventos_sanitarios_proxima_dosis_idx '
        'ON eventos_sanitarios (proxima_dosis)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS eventos_reproductivos_fecha_probable_parto_idx '
        'ON eventos_reproductivos (fecha_probable_parto)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS eventos_salida_fecha_evento_idx '
        'ON eventos_salida (fecha_evento)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS produccion_leche_fecha_ganado_idx '
        'ON produccion_leche (fecha, ganado_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS eventos_sanitarios_es_lote_idx '
        'ON eventos_sanitarios (es_lote)',
      );
      await _createValidationTriggers();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Source of truth:
      // - Table definitions live in lib/features/**/data/*_tables.dart
      // - This migration section is the only place that upgrades persisted schema.
      // - schemaVersion must match the latest migration block.
      if (from < 5) {
        try {
          await m.createTable(eventosSanitarios);
        } catch (e) {
          // Table may already exist from a previous migration — safe to ignore.
        }
      }

      if (from < 6) {
        await m.addColumn(eventosSanitarios, eventosSanitarios.esLote);
      }

      if (from < 7) {
        await m.addColumn(eventosSanitarios, eventosSanitarios.dosis);
      }

      if (from < 8) {
        await m.createTable(eventosReproductivos);
      }

      if (from < 9) {
        await m.createTable(produccionLeche);
      }

      // CAMBIO: Migración para la versión 10 (Aretes visuales)
      if (from < 10) {
        await m.addColumn(ganado, ganado.areteBoton);
        await m.addColumn(ganado, ganado.areteBandera);
      }

      if (from < 11) {
        await m.createTable(bitacora); // Crear tabla Bitacora
      }

      // v12: Permitir NULL en numero_arete (SQLite no soporta ALTER COLUMN,
      // se recrea la tabla conservando todos los datos existentes)
      if (from < 12) {
        await m.alterTable(TableMigration(ganado));
      }

      // v13: Tabla de catálogo de Medicamentos
      if (from < 13) {
        await m.createTable(medicamentos);
      }

      // v14: Índices en columnas críticas para mejorar rendimiento de queries
      if (from < 14) {
        await m.createIndex(
          Index(
            'ganado_estado_idx',
            'CREATE INDEX IF NOT EXISTS ganado_estado_idx ON ganado (estado)',
          ),
        );
        await m.createIndex(
          Index(
            'ganado_tipo_idx',
            'CREATE INDEX IF NOT EXISTS ganado_tipo_idx ON ganado (tipo)',
          ),
        );
        await m.createIndex(
          Index(
            'ganado_numero_arete_idx',
            'CREATE INDEX IF NOT EXISTS ganado_numero_arete_idx ON ganado (numero_arete)',
          ),
        );
        await m.createIndex(
          Index(
            'ganado_fotos_ganado_id_idx',
            'CREATE INDEX IF NOT EXISTS ganado_fotos_ganado_id_idx ON ganado_fotos (ganado_id)',
          ),
        );
        await m.createIndex(
          Index(
            'eventos_salida_ganado_id_idx',
            'CREATE INDEX IF NOT EXISTS eventos_salida_ganado_id_idx ON eventos_salida (ganado_id)',
          ),
        );
        await m.createIndex(
          Index(
            'pesajes_ganado_id_idx',
            'CREATE INDEX IF NOT EXISTS pesajes_ganado_id_idx ON pesajes (ganado_id)',
          ),
        );
        await m.createIndex(
          Index(
            'eventos_sanitarios_ganado_id_idx',
            'CREATE INDEX IF NOT EXISTS eventos_sanitarios_ganado_id_idx ON eventos_sanitarios (ganado_id)',
          ),
        );
        await m.createIndex(
          Index(
            'eventos_reproductivos_ganado_id_idx',
            'CREATE INDEX IF NOT EXISTS eventos_reproductivos_ganado_id_idx ON eventos_reproductivos (ganado_id)',
          ),
        );
        await m.createIndex(
          Index(
            'produccion_leche_ganado_id_idx',
            'CREATE INDEX IF NOT EXISTS produccion_leche_ganado_id_idx ON produccion_leche (ganado_id)',
          ),
        );
      }

      // v15: Campo raza del animal
      if (from < 15) {
        await m.addColumn(ganado, ganado.raza);
      }

      // v16: Relación de evento sanitario con catálogo de medicamentos
      // Se agrega de forma defensiva para soportar fixtures de pruebas simplificadas.
      if (from < 16) {
        final hasSanitarioTable = await customSelect(
          "SELECT 1 AS ok FROM sqlite_master WHERE type = 'table' AND name = 'eventos_sanitarios' LIMIT 1",
        ).getSingleOrNull();
        final hasMedicamentosTable = await customSelect(
          "SELECT 1 AS ok FROM sqlite_master WHERE type = 'table' AND name = 'medicamentos' LIMIT 1",
        ).getSingleOrNull();
        if (hasSanitarioTable != null) {
          final cols = await customSelect(
            "PRAGMA table_info('eventos_sanitarios')",
          ).get();
          final hasMedicamentoId = cols.any(
            (r) => r.read<String>('name') == 'medicamento_id',
          );
          if (!hasMedicamentoId) {
            await m.addColumn(
              eventosSanitarios,
              eventosSanitarios.medicamentoId,
            );
          }
          if (hasMedicamentosTable != null) {
            await customStatement('''
              UPDATE eventos_sanitarios
                 SET medicamento_id = (
                   SELECT m.id
                     FROM medicamentos m
                    WHERE lower(trim(m.nombre)) = lower(trim(eventos_sanitarios.producto))
                    LIMIT 1
                 )
               WHERE medicamento_id IS NULL
                 AND producto IS NOT NULL
                 AND trim(producto) != '';
            ''');
          }
        }
      }

      // v17: Unicidad robusta en catálogo de medicamentos (nombre normalizado).
      // - Reasigna eventos sanitarios a un medicamento canónico por nombre.
      // - Elimina duplicados del catálogo.
      // - Crea índice UNIQUE case-insensitive y trim-safe.
      if (from < 17) {
        final hasMedicamentosTable = await customSelect(
          "SELECT 1 AS ok FROM sqlite_master WHERE type = 'table' AND name = 'medicamentos' LIMIT 1",
        ).getSingleOrNull();
        if (hasMedicamentosTable != null) {
          final hasSanitarioTable = await customSelect(
            "SELECT 1 AS ok FROM sqlite_master WHERE type = 'table' AND name = 'eventos_sanitarios' LIMIT 1",
          ).getSingleOrNull();
          if (hasSanitarioTable != null) {
            await customStatement('''
              UPDATE eventos_sanitarios
                 SET medicamento_id = (
                   SELECT MIN(m2.id)
                     FROM medicamentos m1
                     JOIN medicamentos m2
                       ON lower(trim(m2.nombre)) = lower(trim(m1.nombre))
                    WHERE m1.id = eventos_sanitarios.medicamento_id
                 )
               WHERE medicamento_id IS NOT NULL;
            ''');
          }

          await customStatement('''
            DELETE FROM medicamentos
             WHERE id NOT IN (
               SELECT MIN(id)
                 FROM medicamentos
                GROUP BY lower(trim(nombre))
             );
          ''');

          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS medicamentos_nombre_normalized_uq_idx '
            'ON medicamentos (lower(trim(nombre)));',
          );
        }
      }

      // v18: Coherencia entre snapshot de evento y catálogo + normalización de texto.
      // - Recorta espacios en producto.
      // - Si hay medicamento_id, sincroniza producto con nombre canónico actual.
      if (from < 18) {
        final hasSanitarioTable = await customSelect(
          "SELECT 1 AS ok FROM sqlite_master WHERE type = 'table' AND name = 'eventos_sanitarios' LIMIT 1",
        ).getSingleOrNull();
        if (hasSanitarioTable != null) {
          await customStatement('''
            UPDATE eventos_sanitarios
               SET producto = trim(producto)
             WHERE producto IS NOT NULL
               AND producto != trim(producto);
          ''');

          final hasMedicamentosTable = await customSelect(
            "SELECT 1 AS ok FROM sqlite_master WHERE type = 'table' AND name = 'medicamentos' LIMIT 1",
          ).getSingleOrNull();
          if (hasMedicamentosTable != null) {
            await customStatement('''
              UPDATE eventos_sanitarios
                 SET producto = (
                   SELECT m.nombre
                     FROM medicamentos m
                    WHERE m.id = eventos_sanitarios.medicamento_id
                    LIMIT 1
                 )
               WHERE medicamento_id IS NOT NULL;
            ''');
          }
        }
      }

      // v19: Bitácora automática ligada a eventos de negocio.
      if (from < 19) {
        await customStatement('''
          CREATE TABLE IF NOT EXISTS bitacora_event_links (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            event_key TEXT NOT NULL UNIQUE,
            modulo TEXT NOT NULL,
            bitacora_id INTEGER NOT NULL REFERENCES bitacora(id) ON DELETE CASCADE,
            ganado_id INTEGER REFERENCES ganado(id) ON DELETE SET NULL,
            fecha_evento INTEGER NOT NULL,
            created_at INTEGER NOT NULL DEFAULT (strftime('%s','now') * 1000)
          );
        ''');
        await customStatement(
          'CREATE INDEX IF NOT EXISTS bitacora_event_links_modulo_idx '
          'ON bitacora_event_links (modulo);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS bitacora_event_links_ganado_idx '
          'ON bitacora_event_links (ganado_id);',
        );
      }

      // v20: Identificador explícito de lote sanitario para trazabilidad.
      if (from < 20) {
        final hasSanitarioTable = await customSelect(
          "SELECT 1 AS ok FROM sqlite_master WHERE type = 'table' AND name = 'eventos_sanitarios' LIMIT 1",
        ).getSingleOrNull();
        if (hasSanitarioTable != null) {
          final cols = await customSelect(
            "PRAGMA table_info('eventos_sanitarios')",
          ).get();
          final hasLoteId = cols.any(
            (r) => r.read<String>('name') == 'lote_id',
          );
          if (!hasLoteId) {
            await m.addColumn(eventosSanitarios, eventosSanitarios.loteId);
          }
          await customStatement(
            'CREATE INDEX IF NOT EXISTS eventos_sanitarios_lote_id '
            'ON eventos_sanitarios (lote_id)',
          );
        }
      }

      // v21: Descripción opcional en catálogo de medicamentos.
      if (from < 21) {
        final hasMedicamentosTable = await customSelect(
          "SELECT 1 AS ok FROM sqlite_master WHERE type = 'table' AND name = 'medicamentos' LIMIT 1",
        ).getSingleOrNull();
        if (hasMedicamentosTable != null) {
          final cols = await customSelect(
            "PRAGMA table_info('medicamentos')",
          ).get();
          final hasDescripcion = cols.any(
            (r) => r.read<String>('name') == 'descripcion',
          );
          if (!hasDescripcion) {
            await m.addColumn(medicamentos, medicamentos.descripcion);
          }
        }
      }

      // v22: Ciclos de lactancia fijos + vínculo de ordeña a lactancia.
      if (from < 22) {
        await customStatement('''
          CREATE TABLE IF NOT EXISTS lactancias (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            ganado_id INTEGER NOT NULL REFERENCES ganado(id) ON DELETE CASCADE,
            fecha_inicio INTEGER NOT NULL,
            fecha_fin INTEGER,
            cria_id INTEGER REFERENCES ganado(id) ON DELETE SET NULL,
            parto_evento_id INTEGER REFERENCES eventos_reproductivos(id) ON DELETE SET NULL,
            nombre_referencia TEXT NOT NULL DEFAULT '',
            estado TEXT NOT NULL DEFAULT 'activa',
            notas TEXT,
            fecha_creacion INTEGER NOT NULL DEFAULT (strftime('%s','now') * 1000)
          );
        ''');
        await customStatement(
          'CREATE INDEX IF NOT EXISTS lactancias_ganado_id_idx '
          'ON lactancias (ganado_id);',
        );

        final hasProduccionTable = await customSelect(
          "SELECT 1 AS ok FROM sqlite_master WHERE type = 'table' AND name = 'produccion_leche' LIMIT 1",
        ).getSingleOrNull();
        if (hasProduccionTable == null) {
          await m.createTable(produccionLeche);
        }

        final produccionCols = await customSelect(
          "PRAGMA table_info('produccion_leche')",
        ).get();
        final hasLactanciaId = produccionCols.any(
          (r) => r.read<String>('name') == 'lactancia_id',
        );
        if (!hasLactanciaId) {
          await customStatement('''
            ALTER TABLE produccion_leche
            ADD COLUMN lactancia_id INTEGER REFERENCES lactancias(id) ON DELETE SET NULL
          ''');
        }
        await customStatement(
          'CREATE INDEX IF NOT EXISTS produccion_leche_lactancia_id_idx '
          'ON produccion_leche (lactancia_id);',
        );

        // Data migration wrapped in transaction for atomicity
        await transaction(() async {
          try {
          final ganadoConProduccion = await customSelect('''
            SELECT DISTINCT ganado_id
            FROM produccion_leche
            WHERE ganado_id IS NOT NULL
            ORDER BY ganado_id ASC
          ''').get();

          for (final row in ganadoConProduccion) {
            final ganadoId = row.read<int>('ganado_id');

            final producciones = await customSelect(
              '''
              SELECT id, fecha
              FROM produccion_leche
              WHERE ganado_id = ?
              ORDER BY fecha ASC, id ASC
              ''',
              variables: [Variable.withInt(ganadoId)],
            ).get();
            if (producciones.isEmpty) continue;

            final partos = await customSelect(
              '''
              SELECT id, fecha_evento
              FROM eventos_reproductivos
              WHERE ganado_id = ?
                AND lower(tipo_evento) = 'parto'
              ORDER BY fecha_evento ASC, id ASC
              ''',
              variables: [Variable.withInt(ganadoId)],
            ).get();

            final lactanciasCreadas = <Map<String, Object?>>[];

            Future<int> crearLactancia({
              required DateTime inicio,
              DateTime? fin,
              int? partoEventoId,
              required String nombre,
              required String estado,
            }) async {
              await customStatement(
                '''
                INSERT INTO lactancias
                  (ganado_id, fecha_inicio, fecha_fin, parto_evento_id, nombre_referencia, estado, fecha_creacion)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                ''',
                [
                  ganadoId,
                  inicio.millisecondsSinceEpoch ~/ 1000,
                  fin != null ? fin.millisecondsSinceEpoch ~/ 1000 : null,
                  partoEventoId,
                  nombre,
                  estado,
                  DateTime.now().millisecondsSinceEpoch ~/ 1000,
                ],
              );
              final inserted = await customSelect(
                'SELECT last_insert_rowid() AS id',
              ).getSingle();
              final id = inserted.read<int>('id');
              lactanciasCreadas.add({'id': id, 'inicio': inicio, 'fin': fin});
              return id;
            }

            final primeraFechaProduccion = DateTime.fromMillisecondsSinceEpoch(
              producciones.first.read<int>('fecha') * 1000,
            );

            if (partos.isEmpty) {
              await crearLactancia(
                inicio: primeraFechaProduccion,
                nombre: 'Lactancia histórica',
                estado: 'activa',
              );
            } else {
              final primerPartoFecha = DateTime.fromMillisecondsSinceEpoch(
                partos.first.read<int>('fecha_evento') * 1000,
              );
              if (primeraFechaProduccion.isBefore(primerPartoFecha)) {
                await crearLactancia(
                  inicio: primeraFechaProduccion,
                  fin: primerPartoFecha.subtract(const Duration(milliseconds: 1)),
                  nombre: 'Lactancia histórica',
                  estado: 'cerrada',
                );
              }

              for (var i = 0; i < partos.length; i++) {
                final parto = partos[i];
                final partoFecha = DateTime.fromMillisecondsSinceEpoch(
                  parto.read<int>('fecha_evento') * 1000,
                );
                DateTime? fin;
                var estado = 'activa';
                if (i < partos.length - 1) {
                  final nextPartoFecha = DateTime.fromMillisecondsSinceEpoch(
                    partos[i + 1].read<int>('fecha_evento') * 1000,
                  );
                  fin = nextPartoFecha.subtract(const Duration(milliseconds: 1));
                  estado = 'cerrada';
                }
                await crearLactancia(
                  inicio: partoFecha,
                  fin: fin,
                  partoEventoId: parto.read<int>('id'),
                  nombre:
                      'Parto ${partoFecha.day}/${partoFecha.month}/${partoFecha.year}',
                  estado: estado,
                );
              }
            }

            if (lactanciasCreadas.isEmpty) continue;
            lactanciasCreadas.sort((a, b) {
              final ai = a['inicio'] as DateTime;
              final bi = b['inicio'] as DateTime;
              return ai.compareTo(bi);
            });

            for (final prod in producciones) {
              final prodId = prod.read<int>('id');
              final fecha = DateTime.fromMillisecondsSinceEpoch(
                prod.read<int>('fecha') * 1000,
              );

              int selectedId = lactanciasCreadas.last['id'] as int;
              for (final l in lactanciasCreadas) {
                final inicio = l['inicio'] as DateTime;
                final fin = l['fin'] as DateTime?;
                final afterStart = !fecha.isBefore(
                  DateTime(inicio.year, inicio.month, inicio.day),
                );
                final beforeEnd = fin == null || !fecha.isAfter(fin);
                if (afterStart && beforeEnd) {
                  selectedId = l['id'] as int;
                  break;
                }
              }

              await customStatement(
                'UPDATE produccion_leche SET lactancia_id = ? WHERE id = ?',
                [selectedId, prodId],
              );
            }
          }
          } catch (e, st) {
            AppLogger.error(
              'AppDatabase.migration.v22',
              'Lactancia data migration failed',
              error: e,
              stackTrace: st,
            );
            rethrow;
          }
        });
      }

      // v23: FK constraints on madreId/padreId with ON DELETE SET NULL
      if (from < 23) {
        await m.alterTable(TableMigration(ganado));
      }

      // v24: Modulo financiero — movimientos de ingresos y gastos.
      if (from < 24) {
        await m.createTable(movimientosFinancieros);
      }

      // v25: Modulo de Lotes y Potreros
      if (from < 25) {
        await m.createTable(potreros);
        await m.createTable(lotes);
        await m.createTable(ganadoLotes);
      }

      // v27: Data integrity triggers — enforce business rules at DB level
      if (from < 27) {
        await _createValidationTriggers();
      }

      // v28: Additional indexes for common query patterns
      if (from < 28) {
        await customStatement(
          'CREATE INDEX IF NOT EXISTS ganado_fecha_registro_idx '
          'ON ganado (fecha_registro)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS eventos_sanitarios_fecha_idx '
          'ON eventos_sanitarios (fecha)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS eventos_sanitarios_proxima_dosis_idx '
          'ON eventos_sanitarios (proxima_dosis)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS eventos_reproductivos_fecha_probable_parto_idx '
          'ON eventos_reproductivos (fecha_probable_parto)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS eventos_salida_fecha_evento_idx '
          'ON eventos_salida (fecha_evento)',
        );
        // Composite indexes for report queries
        await customStatement(
          'CREATE INDEX IF NOT EXISTS produccion_leche_fecha_ganado_idx '
          'ON produccion_leche (fecha, ganado_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS eventos_sanitarios_es_lote_idx '
          'ON eventos_sanitarios (es_lote)',
        );
      }

      // v26: UNIQUE constraint en ganado_lotes + limpieza de huerfanos
      if (from < 26) {
        // Eliminar duplicados existentes antes de crear el indice
        await customStatement(
          'DELETE FROM ganado_lotes WHERE id NOT IN '
          '(SELECT MIN(id) FROM ganado_lotes GROUP BY ganado_id, lote_id)',
        );
        await customStatement(
          'CREATE UNIQUE INDEX IF NOT EXISTS ganado_lotes_unique_idx '
          'ON ganado_lotes (ganado_id, lote_id)',
        );
        // Limpieza de registros huerfanos de animales eliminados
        await customStatement(
          'DELETE FROM pesajes WHERE ganado_id NOT IN (SELECT id FROM ganado)',
        );
        await customStatement(
          'DELETE FROM eventos_sanitarios WHERE ganado_id NOT IN (SELECT id FROM ganado)',
        );
        await customStatement(
          'DELETE FROM eventos_reproductivos WHERE ganado_id NOT IN (SELECT id FROM ganado)',
        );
        await customStatement(
          'DELETE FROM produccion_leche WHERE ganado_id NOT IN (SELECT id FROM ganado)',
        );
        await customStatement(
          'DELETE FROM ganado_lotes WHERE ganado_id NOT IN (SELECT id FROM ganado)',
        );
        await customStatement(
          'UPDATE movimientos_financieros SET ganado_id = NULL '
          'WHERE ganado_id IS NOT NULL AND ganado_id NOT IN (SELECT id FROM ganado)',
        );
      }
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'bovara_db.sqlite'));

    // Detect key loss: DB exists but encryption key was wiped from secure storage.
    // In this case the DB is unrecoverable — delete it and start fresh.
    final dbExists = await file.exists();
    final keyExists = await EncryptionService.hasDbKey();
    if (dbExists && !keyExists) {
      AppLogger.warn(
        'AppDatabase',
        'Encryption key lost from secure storage. '
        'Existing DB is unrecoverable — starting fresh.',
      );
      await file.delete();
      for (final suffix in ['-wal', '-shm']) {
        final f = File('${file.path}$suffix');
        try {
          if (await f.exists()) await f.delete();
        } catch (_) {}
      }
    }

    final hexKey = await EncryptionService.getOrCreateDbKey();

    // Migrate existing unencrypted DB to SQLCipher if needed
    if (await file.exists()) {
      await _migrateToEncryptedIfNeeded(file.path, hexKey);
    }

    try {
      return NativeDatabase.createInBackground(
        file,
        setup: (rawDb) {
          rawDb.execute("PRAGMA key = \"x'$hexKey'\";");
          rawDb.execute('PRAGMA foreign_keys = ON;');
        },
      );
    } catch (e, st) {
      AppLogger.error(
        'AppDatabase._openConnection',
        'Failed to create database connection',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  });
}

/// Checks if the DB file is unencrypted (starts with "SQLite format 3")
/// and encrypts it in-place using SQLCipher's sqlcipher_export.
Future<void> _migrateToEncryptedIfNeeded(String dbPath, String hexKey) async {
  final file = File(dbPath);
  final headerBytes = <int>[];
  await for (final chunk in file.openRead(0, 16)) {
    headerBytes.addAll(chunk);
    if (headerBytes.length >= 15) break;
  }
  if (headerBytes.length < 15) return;
  if (String.fromCharCodes(headerBytes.take(15)) != 'SQLite format 3') return;

  // DB is unencrypted — export to an encrypted copy via SQLCipher
  final encPath = '$dbPath.enc';
  AppLogger.info('AppDatabase', 'Migrating unencrypted DB to SQLCipher…');

  final db = sql.sqlite3.open(dbPath);
  try {
    db.execute("ATTACH DATABASE '$encPath' AS encrypted KEY \"x'$hexKey'\";");
    db.execute("SELECT sqlcipher_export('encrypted');");
    db.execute('DETACH DATABASE encrypted;');
  } finally {
    db.dispose();
  }

  // Replace original with encrypted copy, clean up WAL/SHM
  await File(encPath).rename(dbPath);
  for (final suffix in ['-wal', '-shm']) {
    final f = File('$dbPath$suffix');
    try {
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
  AppLogger.info('AppDatabase', 'SQLCipher migration complete.');
}

class AppDatabaseController extends StateNotifier<AppDatabase> {
  AppDatabaseController() : super(AppDatabase());

  /// Cierra la conexión actual para liberar file handles durante restore.
  Future<void> closeCurrentConnection() async {
    try {
      await state.close();
    } catch (e, s) {
      AppLogger.warn(
        'AppDatabaseController',
        'No se pudo cerrar la conexión actual: $e\n$s',
      );
    }
  }

  /// Reabre la base desde disco y actualiza todos los providers dependientes.
  Future<void> reloadFromDisk() async {
    final oldDb = state;
    final newDb = AppDatabase();
    state = newDb;
    try {
      await oldDb.close();
    } catch (e, s) {
      AppLogger.warn(
        'AppDatabaseController',
        'No se pudo cerrar la conexión anterior al recargar: $e\n$s',
      );
    }
  }

  @override
  void dispose() {
    unawaited(state.close().catchError((e, st) {
      AppLogger.warn('AppDatabaseController', 'Error al cerrar la BD: $e');
    }));
    super.dispose();
  }
}

final appDatabaseProvider =
    StateNotifierProvider<AppDatabaseController, AppDatabase>(
      (ref) => AppDatabaseController(),
    );
