/// Utilidades de validación declarativa para formularios.
///
/// Cada método devuelve `null` cuando el valor es válido,
/// o un mensaje de error en español cuando no lo es.
class FormValidators {
  FormValidators._();

  /// Valida que el campo no esté vacío.
  /// [fieldName] se usa opcionalmente en el mensaje de error.
  static String? required(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null ? '$fieldName es requerido' : 'Campo requerido';
    }
    return null;
  }

  /// Valida longitud mínima.
  static String? minLength(String? value, int min) {
    if (value == null || value.trim().length < min) {
      return 'Mínimo $min caracteres';
    }
    return null;
  }

  /// Valida longitud máxima.
  static String? maxLength(String? value, int max) {
    if (value != null && value.trim().length > max) {
      return 'Máximo $max caracteres';
    }
    return null;
  }

  /// Valida que el valor sea numérico.
  static String? numeric(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cleaned = value.replaceAll(',', '.');
    if (double.tryParse(cleaned) == null) {
      return 'Debe ser un valor numérico';
    }
    return null;
  }

  /// Valida que el valor sea un número positivo.
  static String? positiveNumber(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cleaned = value.replaceAll(',', '.');
    final number = double.tryParse(cleaned);
    if (number == null) {
      return 'Debe ser un valor numérico';
    }
    if (number <= 0) {
      return 'Debe ser mayor a cero';
    }
    return null;
  }
}
