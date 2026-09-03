import 'package:flutter_test/flutter_test.dart';
import 'package:bovara_multiplatform/features/ganado/domain/ganado_domain_constants.dart';

void main() {
  group('GanadoEstado', () {
    test('valida valores permitidos', () {
      expect(GanadoEstado.esValido(GanadoEstado.activo), isTrue);
      expect(GanadoEstado.esValido(GanadoEstado.vendido), isTrue);
      expect(GanadoEstado.esValido(GanadoEstado.muerto), isTrue);
      expect(GanadoEstado.esValido('otro'), isFalse);
    });
  });

  group('SalidaTipoEvento', () {
    test('valida valores permitidos', () {
      expect(SalidaTipoEvento.esValido(SalidaTipoEvento.venta), isTrue);
      expect(SalidaTipoEvento.esValido(SalidaTipoEvento.muerte), isTrue);
      expect(SalidaTipoEvento.esValido('muerto'), isFalse);
    });
  });
}
