import '../../../core/database/app_database.dart';

class GanadoNodo {
  final GanadoData animal;
  final GanadoNodo? madre;
  final GanadoNodo? padre;
  final String? padreExternoNombre;
  final List<GanadoNodo> hijos;

  const GanadoNodo({
    required this.animal,
    this.madre,
    this.padre,
    this.padreExternoNombre,
    this.hijos = const [],
  });
}
