import 'package:flutter_test/flutter_test.dart';
import 'package:calculator/calculator_engine.dart';

void main() {
  test('basic arithmetic', () {
    final engine = CalculatorEngine();
    expect(engine.formatResult(engine.calculate('2 + 3 * 4')), '14');
  });

  test('square root', () {
    final engine = CalculatorEngine();
    expect(engine.formatResult(engine.calculate('sqrt(81)')), '9');
  });

  test('power', () {
    final engine = CalculatorEngine();
    expect(engine.formatResult(engine.calculate('2^10')), '1024');
  });
}