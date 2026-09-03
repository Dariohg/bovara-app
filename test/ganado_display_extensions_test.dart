import 'package:flutter_test/flutter_test.dart';
import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_extensions.dart';

GanadoData _ganado({
  String? nombre,
  String? numeroArete,
  String tipo = 'vaca',
}) {
  return GanadoData(
    id: 1,
    numeroArete: numeroArete,
    nombre: nombre,
    sexo: 'hembra',
    tipo: tipo,
    color: null,
    fechaNacimiento: null,
    estado: 'activo',
    fechaRegistro: DateTime(2026, 1, 1),
    imagenUrl: null,
    notas: null,
    madreId: null,
    padreId: null,
    padreNombre: null,
    areteBoton: false,
    areteBandera: false,
    raza: null,
  );
}

void main() {
  group('GanadoDisplay', () {
    test('normaliza arete con trim y evita valores vacíos', () {
      final conEspacios = _ganado(numeroArete: '  1234  ');
      final vacio = _ganado(numeroArete: '   ');
      final nulo = _ganado(numeroArete: null);

      expect(conEspacios.areteLegible, '1234');
      expect(conEspacios.areteConHash, '#1234');
      expect(vacio.areteLegible, 'Sin arete');
      expect(vacio.areteConHash, 'Sin arete');
      expect(nulo.areteLegible, 'Sin arete');
    });

    test('displayTitle prioriza nombre, luego arete, luego fallback', () {
      expect(_ganado(nombre: 'Luna', numeroArete: '44').displayTitle(), 'Luna');
      expect(_ganado(nombre: null, numeroArete: '44').displayTitle(), '#44');
      expect(
        _ganado(
          nombre: null,
          numeroArete: null,
        ).displayTitle(madreName: 'Mora'),
        'Cría de Mora',
      );
      expect(_ganado(nombre: null, numeroArete: null).displayTitle(), 'Vaca');
    });

    test('displaySubtitle solo cuando hay nombre y arete', () {
      expect(_ganado(nombre: 'Luna', numeroArete: '11').displaySubtitle, '#11');
      expect(
        _ganado(nombre: 'Luna', numeroArete: null).displaySubtitle,
        isNull,
      );
      expect(_ganado(nombre: null, numeroArete: '11').displaySubtitle, isNull);
    });
  });
}
