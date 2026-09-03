import 'package:flutter_test/flutter_test.dart';
import 'package:bovara_multiplatform/features/produccion/domain/produccion_input_utils.dart';

void main() {
  test('parsea litros con punto y coma decimal', () {
    expect(parseLitrosInput('3.5'), 3.5);
    expect(parseLitrosInput('3,5'), 3.5);
  });

  test('valida rango permitido de litros', () {
    expect(isLitrosValid(0.1), isTrue);
    expect(isLitrosValid(200), isTrue);
    expect(isLitrosValid(0.09), isFalse);
    expect(isLitrosValid(201), isFalse);
    expect(isLitrosValid(null), isFalse);
  });
}
