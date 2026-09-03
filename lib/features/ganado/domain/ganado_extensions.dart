import '../../../core/database/app_database.dart';

extension GanadoDisplay on GanadoData {
  bool get _hasNombre => nombre != null && nombre!.isNotEmpty;
  bool get _hasArete => numeroArete != null && numeroArete!.trim().isNotEmpty;

  String get areteLegible => _hasArete ? numeroArete!.trim() : 'Sin arete';
  String get areteConHash =>
      _hasArete ? '#${numeroArete!.trim()}' : 'Sin arete';

  /// Tipo legible en español, capitalizado.
  String get tipoLegible {
    switch (tipo.toLowerCase()) {
      case 'toro':
        return 'Toro';
      case 'vaca':
        return 'Vaca';
      case 'becerro':
        return 'Becerro';
      case 'becerra':
        return 'Becerra';
      default:
        return tipo;
    }
  }

  /// Texto principal a mostrar. Nunca retorna "null" literal.
  /// [madreName] es el nombre o arete de la madre (opcional, para fallback).
  String displayTitle({String? madreName}) {
    if (_hasNombre) return nombre!;
    if (_hasArete) return areteConHash;
    if (madreName != null && madreName.isNotEmpty) return 'Cría de $madreName';
    return tipoLegible;
  }

  /// Texto secundario (menor prominencia). Solo se muestra cuando
  /// el animal tiene nombre Y arete — el arete va de subtítulo.
  String? get displaySubtitle {
    if (_hasNombre && _hasArete) return areteConHash;
    return null;
  }
}

/// Agrupa una lista de animales en las 4 categorías estándar de la app.
/// Los tipos desconocidos son ignorados silenciosamente.
extension GanadoListGrouping on List<GanadoData> {
  Map<String, List<GanadoData>> groupByType() {
    final groups = <String, List<GanadoData>>{
      'Toros': [],
      'Vacas': [],
      'Toritos y Becerros': [],
      'Becerras': [],
    };
    for (final animal in this) {
      switch (animal.tipo.toLowerCase()) {
        case 'toro':
          groups['Toros']!.add(animal);
          break;
        case 'vaca':
          groups['Vacas']!.add(animal);
          break;
        case 'torito':
        case 'becerro':
          groups['Toritos y Becerros']!.add(animal);
          break;
        case 'becerra':
          groups['Becerras']!.add(animal);
          break;
      }
    }
    return groups;
  }
}

extension GanadoSearch on GanadoData {
  /// Texto normalizado para búsqueda por nombre y número de arete.
  String get searchText =>
      '${nombre?.toLowerCase() ?? ''} ${numeroArete?.toLowerCase() ?? ''}';
}

extension GanadoEdad on GanadoData {
  /// Texto legible de la edad calculada desde fechaNacimiento.
  /// Retorna null si fechaNacimiento es null.
  String? get edad {
    if (fechaNacimiento == null) return null;
    final now = DateTime.now();
    final fn = fechaNacimiento!;
    int years = now.year - fn.year;
    int months = now.month - fn.month;
    int days = now.day - fn.day;
    while (days < 0) {
      months--;
      days += DateTime(now.year, now.month, 0).day;
    }
    while (months < 0) {
      years--;
      months += 12;
    }
    if (years >= 1) {
      return '$years ${years == 1 ? "año" : "años"} y $months ${months == 1 ? "mes" : "meses"}';
    }
    if (months >= 1) {
      return '$months ${months == 1 ? "mes" : "meses"} y $days ${days == 1 ? "día" : "días"}';
    }
    return '$days ${days == 1 ? "día" : "días"}';
  }
}

extension GanadoReglas on GanadoData {
  bool get permiteReproduccion {
    final t = tipo.toLowerCase();
    return t == 'vaca' || t == 'becerra';
  }

  bool get permiteCrias {
    final t = tipo.toLowerCase();
    return t == 'vaca' || t == 'becerra';
  }

  bool get permiteOrde {
    return tipo.toLowerCase() == 'vaca';
  }

  bool get permitePesaje => true;
}
