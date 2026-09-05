import 'package:drift/drift.dart' as drift;
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';

class AutoBitacoraLogger {
  AutoBitacoraLogger(this._db);

  final AppDatabase _db;
  static const _kAnimalesLoteMarker = '[[ANIMALES_LOTE:';
  static const _kAnimalesAgregadosMarker = '[[ANIMALES_AGREGADOS:';
  static const _kAnimalesPendientesMarker = '[[ANIMALES_PENDIENTES:';

  Future<void> logReproduccionResultado({
    required int eventoId,
    required int ganadoId,
    required String tipoEvento,
    required DateTime fechaEvento,
    String? observaciones,
  }) async {
    final tipo = tipoEvento.toLowerCase();
    if (tipo != 'parto' && tipo != 'aborto') return;

    final animal = await _db.ganadoDao.getGanadoByIdOnce(ganadoId);
    final tag = _animalTag(ganadoId, animal);
    final fechaLabel = DateFormat('dd/MM/yyyy', 'es_MX').format(fechaEvento);
    final note = StringBuffer()
      ..writeln(tag)
      ..writeln('Fecha: $fechaLabel');
    if ((observaciones ?? '').trim().isNotEmpty) {
      note.writeln('Observaciones: ${observaciones!.trim()}');
    }

    final titulo = tipo == 'parto' ? 'Parto registrado' : 'Aborto registrado';
    await _upsertByEventKey(
      eventKey: 'repro:$eventoId',
      modulo: 'reproduccion',
      ganadoId: ganadoId,
      fechaEvento: fechaEvento,
      titulo: titulo,
      contenido: note.toString().trim(),
    );
  }

  Future<void> logVacunacionLote({
    required List<int> eventoIds,
    required List<int> ganadoIds,
    required DateTime fechaEvento,
    required String tipo,
    required String producto,
    required String loteId,
    List<int>? ganadoIdsPendientesOriginales,
    bool registradoDesdeAlertaHome = false,
    String? dosis,
    String? observaciones,
  }) async {
    if (eventoIds.isEmpty || ganadoIds.isEmpty) return;
    final normalizedIds = [...ganadoIds]..sort();
    final animales = await _db.ganadoDao.getAllGanado();
    final byId = {for (final a in animales) a.id: a};
    final tags = normalizedIds
        .take(6)
        .map((id) => _animalTag(id, byId[id]))
        .toList(growable: false);
    final allTags = normalizedIds
        .map((id) => _animalTag(id, byId[id]))
        .toList(growable: false);
    final extra = normalizedIds.length - tags.length;
    final fechaLabel = DateFormat('dd/MM/yyyy', 'es_MX').format(fechaEvento);
    final pendientesOriginales = (ganadoIdsPendientesOriginales ?? ganadoIds)
        .toSet();
    final aplicados = normalizedIds.toSet();
    final agregados = aplicados.difference(pendientesOriginales).toList()
      ..sort();
    final omitidos = pendientesOriginales.difference(aplicados).toList()
      ..sort();

    final note = StringBuffer()
      ..writeln('Tipo de aplicación: ${tipo.trim()}')
      ..writeln('Producto: ${producto.trim()}')
      ..writeln('Fecha de aplicación: $fechaLabel')
      ..writeln('Aplicados: ${normalizedIds.length} animales')
      ..writeln('Seleccionados: ${tags.join(', ')}');
    if (extra > 0) {
      note.writeln('Y $extra más (ver lista completa abajo).');
    }
    if ((dosis ?? '').trim().isNotEmpty) {
      note.writeln('Dosis: ${dosis!.trim()}');
    }
    if ((observaciones ?? '').trim().isNotEmpty) {
      note.writeln('Observaciones: ${observaciones!.trim()}');
    }
    if (registradoDesdeAlertaHome) {
      note.writeln('Origen: Alerta de inicio');
    }
    if (agregados.isNotEmpty) {
      final tagsAgregados = agregados
          .take(6)
          .map((id) => _animalTag(id, byId[id]))
          .join(', ');
      note.writeln('Agregados al lote: $tagsAgregados');
      if (agregados.length > 6) {
        note.writeln(
          'Y ${agregados.length - 6} agregados más (ver lista completa abajo).',
        );
      }
    }
    if (omitidos.isNotEmpty) {
      final tagsOmitidos = omitidos
          .take(6)
          .map((id) => _animalTag(id, byId[id]))
          .join(', ');
      note.writeln('Pendientes no aplicados: $tagsOmitidos');
      if (omitidos.length > 6) {
        note.writeln(
          'Y ${omitidos.length - 6} pendientes más (ver lista completa abajo).',
        );
      }
    }
    note.writeln('$_kAnimalesLoteMarker${allTags.join(';')}]]');
    if (agregados.isNotEmpty) {
      final agregadosTags = agregados
          .map((id) => _animalTag(id, byId[id]))
          .toList(growable: false);
      note.writeln('$_kAnimalesAgregadosMarker${agregadosTags.join(';')}]]');
    }
    if (omitidos.isNotEmpty) {
      final omitidosTags = omitidos
          .map((id) => _animalTag(id, byId[id]))
          .toList(growable: false);
      note.writeln('$_kAnimalesPendientesMarker${omitidosTags.join(';')}]]');
    }

    await _upsertByEventKey(
      eventKey: 'salud_lote:$loteId',
      modulo: 'salud_lote',
      ganadoId: null,
      fechaEvento: fechaEvento,
      titulo: '${_displayTipoSalud(tipo)} por lote registrada',
      contenido: note.toString().trim(),
    );
  }

  Future<void> logSalida({
    required int eventoSalidaId,
    required int ganadoId,
    required String tipoEvento,
    required DateTime fechaEvento,
    String? observaciones,
    String? tipoVenta,
    double? precioTotal,
    String? comprador,
    String? causaMuerte,
  }) async {
    final animal = await _db.ganadoDao.getGanadoByIdOnce(ganadoId);
    final tag = _animalTag(ganadoId, animal);
    final fechaLabel = DateFormat('dd/MM/yyyy', 'es_MX').format(fechaEvento);
    final tipo = tipoEvento.toLowerCase();

    final note = StringBuffer()
      ..writeln(tag)
      ..writeln('Fecha: $fechaLabel');

    late final String titulo;
    if (tipo == 'venta') {
      titulo = 'Salida por venta registrada';
      if ((tipoVenta ?? '').trim().isNotEmpty) {
        note.writeln('Tipo de venta: ${tipoVenta!.trim()}');
      }
      if (precioTotal != null) {
        note.writeln('Monto: ${NumberFormat('#,##0.00', 'es_MX').format(precioTotal)}');
      }
      if ((comprador ?? '').trim().isNotEmpty) {
        note.writeln('Comprador: ${comprador!.trim()}');
      }
    } else {
      titulo = 'Salida por muerte registrada';
      if ((causaMuerte ?? '').trim().isNotEmpty) {
        note.writeln('Causa: ${causaMuerte!.trim()}');
      }
    }

    if ((observaciones ?? '').trim().isNotEmpty) {
      note.writeln('Observaciones: ${observaciones!.trim()}');
    }

    await _upsertByEventKey(
      eventKey: 'salida:$eventoSalidaId',
      modulo: 'salida',
      ganadoId: ganadoId,
      fechaEvento: fechaEvento,
      titulo: titulo,
      contenido: note.toString().trim(),
    );
  }

  String _displayTipoSalud(String tipo) {
    switch (tipo.trim().toLowerCase()) {
      case 'vacuna':
        return 'Vacunación';
      case 'desparasitación':
      case 'desparasitacion':
        return 'Desparasitación';
      case 'vitamina':
        return 'Vitamina';
      default:
        final t = tipo.trim();
        return t.isEmpty ? t : '${t[0].toUpperCase()}${t.substring(1)}';
    }
  }

  String _animalTag(int ganadoId, GanadoData? animal) {
    final name = (animal?.nombre ?? animal?.numeroArete ?? 'Animal #$ganadoId')
        .trim();
    return '@{$ganadoId|$name}';
  }

  Future<void> _upsertByEventKey({
    required String eventKey,
    required String modulo,
    required int? ganadoId,
    required DateTime fechaEvento,
    required String titulo,
    required String contenido,
  }) async {
    await _db.transaction(() async {
      final existing = await _db
          .customSelect(
            '''
        SELECT bitacora_id
        FROM bitacora_event_links
        WHERE event_key = ?
        LIMIT 1
        ''',
            variables: [drift.Variable.withString(eventKey)],
          )
          .getSingleOrNull();

      if (existing != null) {
        final bitacoraId = existing.read<int>('bitacora_id');
        await _db.bitacoraDao.updateNota(
          BitacoraCompanion(
            id: drift.Value(bitacoraId),
            titulo: drift.Value(titulo),
            contenido: drift.Value(contenido),
            ultimaEdicion: drift.Value(DateTime.now()),
          ),
        );
        return;
      }

      final bitacoraId = await _db.bitacoraDao.insertNota(
        BitacoraCompanion(
          titulo: drift.Value(titulo),
          contenido: drift.Value(contenido),
          fechaCreacion: drift.Value(fechaEvento),
          ultimaEdicion: drift.Value(DateTime.now()),
        ),
      );

      await _db.customStatement(
        '''
        INSERT INTO bitacora_event_links
          (event_key, modulo, bitacora_id, ganado_id, fecha_evento)
        VALUES (?, ?, ?, ?, ?)
        ''',
        [
          eventKey,
          modulo,
          bitacoraId,
          ganadoId,
          fechaEvento.millisecondsSinceEpoch,
        ],
      );
    });
  }
}
