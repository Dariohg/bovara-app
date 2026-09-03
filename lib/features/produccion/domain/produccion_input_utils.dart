const double kLitrosMin = 0.1;
const double kLitrosMax = 200.0;

double? parseLitrosInput(String raw) {
  final normalized = raw.trim().replaceAll(',', '.');
  return double.tryParse(normalized);
}

bool isLitrosValid(double? litros) {
  if (litros == null) return false;
  return litros >= kLitrosMin && litros <= kLitrosMax;
}

String litrosValidationMessage() =>
    'Cantidad invalida (${kLitrosMin.toStringAsFixed(1)}-${kLitrosMax.toStringAsFixed(0)} litros)';
