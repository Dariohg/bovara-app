class GanadoEstado {
  static const activo = 'activo';
  static const vendido = 'vendido';
  static const muerto = 'muerto';
  static const values = [activo, vendido, muerto];

  static bool esValido(String value) {
    return values.contains(value);
  }
}

class SalidaTipoEvento {
  static const venta = 'venta';
  static const muerte = 'muerte';
  static const values = [venta, muerte];

  static bool esValido(String value) {
    return values.contains(value);
  }
}
