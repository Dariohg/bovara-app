import 'dart:io';

import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  group('AppDatabase migrations', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('bovara_migration_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'migrates from v14 to v22 adding raza + medicamentoId + unique index de medicamentos + bitacora links + loteId + descripcion medicamento + lactancias',
      () async {
        final dbFile = File(p.join(tempDir.path, 'v14.sqlite'));
        _seedSchemaV14(dbFile);

        final db = AppDatabase.forTesting(NativeDatabase(dbFile));
        addTearDown(db.close);

        final cols = await db.customSelect('PRAGMA table_info(ganado)').get();
        final colNames = cols.map((r) => r.read<String>('name')).toList();
        expect(colNames.contains('raza'), isTrue);

        final sanitarioCols = await db
            .customSelect("PRAGMA table_info('eventos_sanitarios')")
            .get();
        final sanitarioColNames = sanitarioCols
            .map((r) => r.read<String>('name'))
            .toList();
        // En fixtures simplificadas puede no existir la tabla sanitaria.
        // Cuando existe, debe contener la relación a medicamento.
        if (sanitarioColNames.isNotEmpty) {
          expect(sanitarioColNames.contains('medicamento_id'), isTrue);
          expect(sanitarioColNames.contains('lote_id'), isTrue);
        }

        final produccionCols = await db
            .customSelect("PRAGMA table_info('produccion_leche')")
            .get();
        final produccionColNames = produccionCols
            .map((r) => r.read<String>('name'))
            .toSet();
        expect(produccionColNames.contains('lactancia_id'), isTrue);

        final lactanciasTableExists = await db
            .customSelect(
              "SELECT 1 AS ok FROM sqlite_master WHERE type = 'table' AND name = 'lactancias' LIMIT 1",
            )
            .getSingleOrNull();
        expect(lactanciasTableExists, isNotNull);

        final medsTableExists = await db
            .customSelect(
              "SELECT 1 AS ok FROM sqlite_master WHERE type = 'table' AND name = 'medicamentos' LIMIT 1",
            )
            .getSingleOrNull();
        if (medsTableExists != null) {
          final medsCols = await db
              .customSelect("PRAGMA table_info('medicamentos')")
              .get();
          final medsColNames = medsCols
              .map((r) => r.read<String>('name'))
              .toSet();
          expect(medsColNames.contains('descripcion'), isTrue);

          final medIndexes = await db
              .customSelect("PRAGMA index_list('medicamentos')")
              .get();
          final medIndexNames = medIndexes
              .map((r) => r.read<String>('name'))
              .toSet();
          expect(
            medIndexNames.contains('medicamentos_nombre_normalized_uq_idx'),
            isTrue,
          );
        }

        final row = await (db.select(
          db.ganado,
        )..where((t) => t.id.equals(1))).getSingle();
        expect(row.nombre, 'Luna');
        expect(row.raza, isNull);

        final bitacoraLinksExists = await db
            .customSelect(
              "SELECT 1 AS ok FROM sqlite_master WHERE type = 'table' AND name = 'bitacora_event_links' LIMIT 1",
            )
            .getSingleOrNull();
        expect(bitacoraLinksExists, isNotNull);

        final bitacoraIndexes = await db
            .customSelect("PRAGMA index_list('bitacora_event_links')")
            .get();
        final bitacoraIndexNames = bitacoraIndexes
            .map((r) => r.read<String>('name'))
            .toSet();
        expect(
          bitacoraIndexNames.contains('bitacora_event_links_modulo_idx'),
          isTrue,
        );
        expect(
          bitacoraIndexNames.contains('bitacora_event_links_ganado_idx'),
          isTrue,
        );

        final pragmaVersion = await db
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(pragmaVersion.read<int>('user_version'), 23);
      },
    );

    test(
      'migrates from v13 to v22 creando índices v14 + raza v15 + medicamentoId v16 + unique index v17 + bitacora links v19 + loteId v20 + descripcion v21 + lactancias v22',
      () async {
        final dbFile = File(p.join(tempDir.path, 'v13.sqlite'));
        _seedSchemaV13(dbFile);

        final db = AppDatabase.forTesting(NativeDatabase(dbFile));
        addTearDown(db.close);

        final ganadoColumns = await db
            .customSelect('PRAGMA table_info(ganado)')
            .get();
        final ganadoColumnNames = ganadoColumns
            .map((r) => r.read<String>('name'))
            .toList();
        expect(ganadoColumnNames.contains('raza'), isTrue);

        final indexes = await db
            .customSelect("PRAGMA index_list('ganado')")
            .get();
        final indexNames = indexes.map((r) => r.read<String>('name')).toSet();
        expect(indexNames.contains('ganado_estado_idx'), isTrue);
        expect(indexNames.contains('ganado_tipo_idx'), isTrue);
        expect(indexNames.contains('ganado_numero_arete_idx'), isTrue);

        final row = await (db.select(
          db.ganado,
        )..where((t) => t.id.equals(1))).getSingle();
        expect(row.tipo, 'vaca');
        expect(row.estado, 'activo');

        final sanitarioColumns = await db
            .customSelect("PRAGMA table_info('eventos_sanitarios')")
            .get();
        final sanitarioColumnNames = sanitarioColumns
            .map((r) => r.read<String>('name'))
            .toList();
        expect(sanitarioColumnNames.contains('medicamento_id'), isTrue);
        expect(sanitarioColumnNames.contains('lote_id'), isTrue);

        final medIndexes = await db
            .customSelect("PRAGMA index_list('medicamentos')")
            .get();
        final medIndexNames = medIndexes
            .map((r) => r.read<String>('name'))
            .toSet();
        expect(
          medIndexNames.contains('medicamentos_nombre_normalized_uq_idx'),
          isTrue,
        );
        expect(sanitarioColumnNames.contains('lote_id'), isTrue);

        final medsCols = await db
            .customSelect("PRAGMA table_info('medicamentos')")
            .get();
        final medsColNames = medsCols
            .map((r) => r.read<String>('name'))
            .toSet();
        expect(medsColNames.contains('descripcion'), isTrue);

        final produccionCols = await db
            .customSelect("PRAGMA table_info('produccion_leche')")
            .get();
        final produccionColNames = produccionCols
            .map((r) => r.read<String>('name'))
            .toSet();
        expect(produccionColNames.contains('lactancia_id'), isTrue);

        final pragmaVersion = await db
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(pragmaVersion.read<int>('user_version'), 23);
      },
    );

    test(
      'migrates from v16 to v22 deduplicando medicamentos y remapeando referencias',
      () async {
        final dbFile = File(p.join(tempDir.path, 'v16.sqlite'));
        _seedSchemaV16(dbFile);

        final db = AppDatabase.forTesting(NativeDatabase(dbFile));
        addTearDown(db.close);

        final meds = await db.customSelect('''
          SELECT id, nombre
            FROM medicamentos
        ''').get();
        expect(meds.length, 1);
        expect(meds.first.read<int>('id'), 1);

        final evento = await db.customSelect('''
          SELECT medicamento_id
            FROM eventos_sanitarios
           WHERE id = 1
        ''').getSingle();
        expect(evento.read<int?>('medicamento_id'), 1);

        final pragmaVersion = await db
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(pragmaVersion.read<int>('user_version'), 23);
      },
    );

    test(
      'migrates from v17 to v22 sincronizando producto por medicamento_id, trim en legacy, loteId y descripcion + lactancias',
      () async {
        final dbFile = File(p.join(tempDir.path, 'v17.sqlite'));
        _seedSchemaV17(dbFile);

        final db = AppDatabase.forTesting(NativeDatabase(dbFile));
        addTearDown(db.close);

        final e1 = await db.customSelect('''
          SELECT producto
            FROM eventos_sanitarios
           WHERE id = 1
        ''').getSingle();
        expect(e1.read<String>('producto'), 'Suprim');

        final e2 = await db.customSelect('''
          SELECT producto
            FROM eventos_sanitarios
           WHERE id = 2
        ''').getSingle();
        expect(e2.read<String>('producto'), 'Albendazol');

        final pragmaVersion = await db
            .customSelect('PRAGMA user_version')
            .getSingle();
        final sanitarioColumns = await db
            .customSelect("PRAGMA table_info('eventos_sanitarios')")
            .get();
        final sanitarioColumnNames = sanitarioColumns
            .map((r) => r.read<String>('name'))
            .toList();
        expect(sanitarioColumnNames.contains('lote_id'), isTrue);
        final medsCols = await db
            .customSelect("PRAGMA table_info('medicamentos')")
            .get();
        final medsColNames = medsCols
            .map((r) => r.read<String>('name'))
            .toSet();
        expect(medsColNames.contains('descripcion'), isTrue);
        final produccionCols = await db
            .customSelect("PRAGMA table_info('produccion_leche')")
            .get();
        final produccionColNames = produccionCols
            .map((r) => r.read<String>('name'))
            .toSet();
        expect(produccionColNames.contains('lactancia_id'), isTrue);

        expect(pragmaVersion.read<int>('user_version'), 23);
      },
    );
  });
}

void _seedSchemaV14(File dbFile) {
  final db = sqlite.sqlite3.open(dbFile.path);
  try {
    db.execute('PRAGMA foreign_keys = OFF;');
    db.execute('''
      CREATE TABLE ganado (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        numero_arete TEXT,
        nombre TEXT,
        sexo TEXT NOT NULL,
        tipo TEXT NOT NULL,
        color TEXT,
        fecha_nacimiento INTEGER,
        estado TEXT NOT NULL DEFAULT 'activo',
        fecha_registro INTEGER NOT NULL DEFAULT (strftime('%s','now') * 1000),
        imagen_url TEXT,
        notas TEXT,
        madre_id INTEGER REFERENCES ganado(id),
        padre_id INTEGER REFERENCES ganado(id),
        padre_nombre TEXT,
        arete_boton INTEGER NOT NULL DEFAULT 0 CHECK ("arete_boton" IN (0, 1)),
        arete_bandera INTEGER NOT NULL DEFAULT 0 CHECK ("arete_bandera" IN (0, 1))
      );
    ''');
    db.execute('''
      INSERT INTO ganado (id, numero_arete, nombre, sexo, tipo, estado, arete_boton, arete_bandera)
      VALUES (1, 'A-001', 'Luna', 'hembra', 'vaca', 'activo', 1, 0);
    ''');
    db.execute('PRAGMA user_version = 14;');
  } finally {
    db.dispose();
  }
}

void _seedSchemaV13(File dbFile) {
  final db = sqlite.sqlite3.open(dbFile.path);
  try {
    db.execute('PRAGMA foreign_keys = OFF;');
    db.execute('''
      CREATE TABLE ganado (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        numero_arete TEXT,
        nombre TEXT,
        sexo TEXT NOT NULL,
        tipo TEXT NOT NULL,
        color TEXT,
        fecha_nacimiento INTEGER,
        estado TEXT NOT NULL DEFAULT 'activo',
        fecha_registro INTEGER NOT NULL DEFAULT (strftime('%s','now') * 1000),
        imagen_url TEXT,
        notas TEXT,
        madre_id INTEGER REFERENCES ganado(id),
        padre_id INTEGER REFERENCES ganado(id),
        padre_nombre TEXT,
        arete_boton INTEGER NOT NULL DEFAULT 0 CHECK ("arete_boton" IN (0, 1)),
        arete_bandera INTEGER NOT NULL DEFAULT 0 CHECK ("arete_bandera" IN (0, 1))
      );
    ''');
    db.execute('''
      CREATE TABLE ganado_fotos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ganado_id INTEGER NOT NULL REFERENCES ganado(id) ON DELETE CASCADE,
        foto_path TEXT NOT NULL,
        fecha_captura INTEGER NOT NULL DEFAULT (strftime('%s','now') * 1000),
        nota TEXT
      );
    ''');
    db.execute('''
      CREATE TABLE eventos_salida (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ganado_id INTEGER NOT NULL REFERENCES ganado(id) ON DELETE CASCADE,
        tipo_evento TEXT NOT NULL,
        fecha_evento INTEGER NOT NULL,
        observaciones TEXT,
        tipo_venta TEXT,
        precio_total REAL,
        peso_final REAL,
        precio_por_kilo REAL,
        comprador TEXT,
        causa_muerte TEXT
      );
    ''');
    db.execute('''
      CREATE TABLE pesajes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ganado_id INTEGER NOT NULL REFERENCES ganado(id) ON DELETE CASCADE,
        fecha INTEGER NOT NULL,
        peso REAL NOT NULL,
        notas TEXT
      );
    ''');
    db.execute('''
      CREATE TABLE eventos_sanitarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ganado_id INTEGER NOT NULL REFERENCES ganado(id) ON DELETE CASCADE,
        fecha INTEGER NOT NULL,
        tipo TEXT NOT NULL,
        producto TEXT NOT NULL,
        dosis TEXT,
        observaciones TEXT,
        proxima_dosis INTEGER,
        es_lote INTEGER NOT NULL DEFAULT 0 CHECK ("es_lote" IN (0, 1))
      );
    ''');
    db.execute('''
      CREATE TABLE eventos_reproductivos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ganado_id INTEGER NOT NULL REFERENCES ganado(id) ON DELETE CASCADE,
        tipo_evento TEXT NOT NULL,
        fecha_evento INTEGER NOT NULL,
        resultado TEXT,
        fecha_probable_parto INTEGER,
        observaciones TEXT
      );
    ''');
    db.execute('''
      CREATE TABLE produccion_leche (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ganado_id INTEGER NOT NULL REFERENCES ganado(id) ON DELETE CASCADE,
        fecha INTEGER NOT NULL,
        litros REAL NOT NULL
      );
    ''');
    db.execute('''
      CREATE TABLE bitacora (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        contenido TEXT NOT NULL,
        fecha_creacion INTEGER NOT NULL DEFAULT (strftime('%s','now') * 1000),
        ultima_edicion INTEGER NOT NULL DEFAULT (strftime('%s','now') * 1000)
      );
    ''');
    db.execute('''
      CREATE TABLE medicamentos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        imagen_url TEXT,
        fecha_registro INTEGER NOT NULL DEFAULT (strftime('%s','now') * 1000)
      );
    ''');
    db.execute('''
      INSERT INTO ganado (id, numero_arete, nombre, sexo, tipo, estado, arete_boton, arete_bandera)
      VALUES (1, 'A-010', 'Estrella', 'hembra', 'vaca', 'activo', 0, 1);
    ''');
    db.execute('''
      INSERT INTO eventos_sanitarios (id, ganado_id, fecha, tipo, producto, es_lote)
      VALUES (1, 1, 1700000000000, 'Vacuna', 'Suprim', 0);
    ''');
    db.execute('''
      INSERT INTO produccion_leche (id, ganado_id, fecha, litros)
      VALUES (1, 1, 1700000000000, 14.5);
    ''');
    db.execute('PRAGMA user_version = 13;');
  } finally {
    db.dispose();
  }
}

void _seedSchemaV16(File dbFile) {
  final db = sqlite.sqlite3.open(dbFile.path);
  try {
    db.execute('PRAGMA foreign_keys = OFF;');
    db.execute('''
      CREATE TABLE ganado (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        numero_arete TEXT,
        nombre TEXT,
        sexo TEXT NOT NULL,
        tipo TEXT NOT NULL,
        color TEXT,
        fecha_nacimiento INTEGER,
        estado TEXT NOT NULL DEFAULT 'activo',
        fecha_registro INTEGER NOT NULL DEFAULT (strftime('%s','now') * 1000),
        imagen_url TEXT,
        notas TEXT,
        madre_id INTEGER REFERENCES ganado(id),
        padre_id INTEGER REFERENCES ganado(id),
        padre_nombre TEXT,
        arete_boton INTEGER NOT NULL DEFAULT 0 CHECK ("arete_boton" IN (0, 1)),
        arete_bandera INTEGER NOT NULL DEFAULT 0 CHECK ("arete_bandera" IN (0, 1)),
        raza TEXT
      );
    ''');
    db.execute('''
      CREATE TABLE medicamentos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        imagen_url TEXT,
        fecha_registro INTEGER NOT NULL DEFAULT (strftime('%s','now') * 1000)
      );
    ''');
    db.execute('''
      CREATE TABLE eventos_sanitarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ganado_id INTEGER NOT NULL REFERENCES ganado(id) ON DELETE CASCADE,
        medicamento_id INTEGER REFERENCES medicamentos(id) ON DELETE SET NULL,
        fecha INTEGER NOT NULL,
        tipo TEXT NOT NULL,
        producto TEXT NOT NULL,
        dosis TEXT,
        observaciones TEXT,
        proxima_dosis INTEGER,
        es_lote INTEGER NOT NULL DEFAULT 0 CHECK ("es_lote" IN (0, 1))
      );
    ''');
    db.execute('''
      INSERT INTO ganado (id, numero_arete, nombre, sexo, tipo, estado, arete_boton, arete_bandera)
      VALUES (1, 'A-999', 'Prueba', 'hembra', 'vaca', 'activo', 0, 0);
    ''');
    db.execute('''
      INSERT INTO medicamentos (id, nombre) VALUES
      (1, 'Suprim'),
      (2, '  suprim  ');
    ''');
    db.execute('''
      INSERT INTO eventos_sanitarios (id, ganado_id, medicamento_id, fecha, tipo, producto, es_lote)
      VALUES (1, 1, 2, 1700000000000, 'Vacuna', 'Suprim', 0);
    ''');
    db.execute('PRAGMA user_version = 16;');
  } finally {
    db.dispose();
  }
}

void _seedSchemaV17(File dbFile) {
  final db = sqlite.sqlite3.open(dbFile.path);
  try {
    db.execute('PRAGMA foreign_keys = OFF;');
    db.execute('''
      CREATE TABLE ganado (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        numero_arete TEXT,
        nombre TEXT,
        sexo TEXT NOT NULL,
        tipo TEXT NOT NULL,
        color TEXT,
        fecha_nacimiento INTEGER,
        estado TEXT NOT NULL DEFAULT 'activo',
        fecha_registro INTEGER NOT NULL DEFAULT (strftime('%s','now') * 1000),
        imagen_url TEXT,
        notas TEXT,
        madre_id INTEGER REFERENCES ganado(id),
        padre_id INTEGER REFERENCES ganado(id),
        padre_nombre TEXT,
        arete_boton INTEGER NOT NULL DEFAULT 0 CHECK ("arete_boton" IN (0, 1)),
        arete_bandera INTEGER NOT NULL DEFAULT 0 CHECK ("arete_bandera" IN (0, 1)),
        raza TEXT
      );
    ''');
    db.execute('''
      CREATE TABLE medicamentos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        imagen_url TEXT,
        fecha_registro INTEGER NOT NULL DEFAULT (strftime('%s','now') * 1000)
      );
    ''');
    db.execute('''
      CREATE TABLE eventos_sanitarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ganado_id INTEGER NOT NULL REFERENCES ganado(id) ON DELETE CASCADE,
        medicamento_id INTEGER REFERENCES medicamentos(id) ON DELETE SET NULL,
        fecha INTEGER NOT NULL,
        tipo TEXT NOT NULL,
        producto TEXT NOT NULL,
        dosis TEXT,
        observaciones TEXT,
        proxima_dosis INTEGER,
        es_lote INTEGER NOT NULL DEFAULT 0 CHECK ("es_lote" IN (0, 1))
      );
    ''');
    db.execute('''
      CREATE UNIQUE INDEX medicamentos_nombre_normalized_uq_idx
      ON medicamentos (lower(trim(nombre)));
    ''');
    db.execute('''
      INSERT INTO ganado (id, numero_arete, nombre, sexo, tipo, estado, arete_boton, arete_bandera)
      VALUES (1, 'A-888', 'Legacy', 'hembra', 'vaca', 'activo', 0, 0);
    ''');
    db.execute('''
      INSERT INTO medicamentos (id, nombre) VALUES (1, 'Suprim');
    ''');
    db.execute('''
      INSERT INTO eventos_sanitarios (id, ganado_id, medicamento_id, fecha, tipo, producto, es_lote)
      VALUES
      (1, 1, 1, 1700000000000, 'Vacuna', '  texto viejo  ', 0),
      (2, 1, NULL, 1700000001000, 'Vacuna', '  Albendazol  ', 0);
    ''');
    db.execute('PRAGMA user_version = 17;');
  } finally {
    db.dispose();
  }
}
