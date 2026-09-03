import '../../../core/database/app_database.dart';

class LactanciaData {
  final List<ProduccionLecheData> registrosCiclo;
  final List<ProduccionLecheData> registrosHistoricos;
  final DateTime? fechaInicioCiclo;
  final String nombreCria;
  final int? lactanciaId;

  LactanciaData({
    required this.registrosCiclo,
    required this.registrosHistoricos,
    this.fechaInicioCiclo,
    this.nombreCria = '',
    this.lactanciaId,
  });
}

extension LactanciaCalculo on List<ProduccionLecheData> {
  /// Calcula el ciclo de lactancia actual a partir de la cría más reciente.
  /// Si existe evento de parto, se usa como fecha de corte principal.
  /// Si no existe, usa la cría más reciente como fallback.
  LactanciaData calcularLactancia({
    required List<GanadoData> crias,
    List<EventosReproductivo> eventosReproductivos = const [],
  }) {
    final ultimoParto = _latestParto(eventosReproductivos);

    if (ultimoParto != null) {
      final criaParto = _closestCriaToParto(crias, ultimoParto.fechaEvento);
      final nombreCria = criaParto?.nombre ?? criaParto?.numeroArete ?? '';
      return LactanciaData(
        registrosCiclo: where(
          (r) => r.fecha.isAfter(ultimoParto.fechaEvento),
        ).toList(),
        registrosHistoricos: this,
        fechaInicioCiclo: ultimoParto.fechaEvento,
        nombreCria: nombreCria.isEmpty ? 'Ultimo parto' : nombreCria,
      );
    }

    if (crias.isEmpty) {
      return LactanciaData(
        registrosCiclo: this,
        registrosHistoricos: this,
      );
    }

    final sortedCrias = List<GanadoData>.from(crias)
      ..sort((a, b) {
        final fA = a.fechaNacimiento ?? a.fechaRegistro;
        final fB = b.fechaNacimiento ?? b.fechaRegistro;
        return fB.compareTo(fA);
      });

    final ultimaCria = sortedCrias.first;
    DateTime fechaCorte =
        ultimaCria.fechaNacimiento ?? ultimaCria.fechaRegistro;

    if (ultimaCria.fechaNacimiento != null) {
      final nac = ultimaCria.fechaNacimiento!;
      final reg = ultimaCria.fechaRegistro;
      if (nac.year == reg.year &&
          nac.month == reg.month &&
          nac.day == reg.day) {
        fechaCorte = reg;
      }
    }

    return LactanciaData(
      registrosCiclo: where((r) => r.fecha.isAfter(fechaCorte)).toList(),
      registrosHistoricos: this,
      fechaInicioCiclo: ultimaCria.fechaNacimiento ?? ultimaCria.fechaRegistro,
      nombreCria: ultimaCria.nombre ?? ultimaCria.numeroArete ?? 'Sin Arete',
    );
  }
}

EventosReproductivo? _latestParto(List<EventosReproductivo> eventos) {
  final partos =
      eventos.where((e) => e.tipoEvento.toLowerCase() == 'parto').toList()
        ..sort((a, b) => b.fechaEvento.compareTo(a.fechaEvento));
  return partos.isEmpty ? null : partos.first;
}

GanadoData? _closestCriaToParto(List<GanadoData> crias, DateTime fechaParto) {
  if (crias.isEmpty) return null;
  final candidates = crias.where((c) => c.fechaNacimiento != null).toList()
    ..sort((a, b) {
      final ad = _diffDays(fechaParto, a.fechaNacimiento!);
      final bd = _diffDays(fechaParto, b.fechaNacimiento!);
      return ad.compareTo(bd);
    });
  return candidates.isEmpty ? null : candidates.first;
}

int _diffDays(DateTime a, DateTime b) =>
    a.difference(DateTime(b.year, b.month, b.day)).inDays.abs();
