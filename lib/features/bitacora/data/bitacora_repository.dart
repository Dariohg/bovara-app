import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import 'bitacora_dao.dart';

class BitacoraEventLinkInfo {
  final int bitacoraId;
  final String modulo;
  final String eventKey;
  final int? ganadoId;
  final DateTime fechaEvento;

  const BitacoraEventLinkInfo({
    required this.bitacoraId,
    required this.modulo,
    required this.eventKey,
    required this.ganadoId,
    required this.fechaEvento,
  });
}

class BitacoraListItem {
  final BitacoraData nota;
  final BitacoraEventLinkInfo? link;

  const BitacoraListItem({required this.nota, required this.link});

  bool get isAutomatica => link != null;
  DateTime get fechaReferencia => link?.fechaEvento ?? nota.fechaCreacion;
  String? get modulo => link?.modulo;
}

class BitacoraRepository {
  final BitacoraDao _dao;

  BitacoraRepository(this._dao);

  Stream<List<BitacoraData>> watchAllNotas() => _dao.watchAllNotas();

  Stream<List<BitacoraListItem>> watchAllNotasConOrigen() async* {
    await for (final notas in _dao.watchAllNotas()) {
      if (notas.isEmpty) {
        yield const [];
        continue;
      }

      final linksMap = await _getLinksByNotaIds(
        notas.map((n) => n.id).toList(growable: false),
      );
      final items = notas
          .map((n) => BitacoraListItem(nota: n, link: linksMap[n.id]))
          .toList();
      items.sort((a, b) {
        final cmp = b.fechaReferencia.compareTo(a.fechaReferencia);
        if (cmp != 0) return cmp;
        return b.nota.id.compareTo(a.nota.id);
      });
      yield items;
    }
  }

  Future<Map<int, BitacoraEventLinkInfo>> _getLinksByNotaIds(
    List<int> notaIds,
  ) async {
    if (notaIds.isEmpty) return const {};

    final placeholders = List.filled(notaIds.length, '?').join(',');
    final rows = await _dao.db.customSelect('''
      SELECT bitacora_id, modulo, event_key, ganado_id, fecha_evento
      FROM bitacora_event_links
      WHERE bitacora_id IN ($placeholders)
      ''', variables: notaIds.map((id) => Variable.withInt(id)).toList()).get();

    return {
      for (final row in rows)
        row.read<int>('bitacora_id'): BitacoraEventLinkInfo(
          bitacoraId: row.read<int>('bitacora_id'),
          modulo: row.read<String>('modulo'),
          eventKey: row.read<String>('event_key'),
          ganadoId: row.read<int?>('ganado_id'),
          fechaEvento: DateTime.fromMillisecondsSinceEpoch(
            row.read<int>('fecha_evento'),
          ),
        ),
    };
  }

  Future<void> saveNota(BitacoraCompanion entry) async {
    if (entry.id.present) {
      await _dao.updateNota(entry);
    } else {
      await _dao.insertNota(entry);
    }
  }

  Future<void> deleteNota(int id) => _dao.deleteNota(id);
}
