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

  test('scientific functions respect degree mode', () {
    final engine = CalculatorEngine();
    expect(engine.calculate('sin(30)'), closeTo(0.5, 1e-10));

    engine.toggleAngleMode();
    expect(engine.calculate('sin(30)'), closeTo(-0.9880316241, 1e-9));
  });

  test('constants, logarithm, and factorial', () {
    final engine = CalculatorEngine();
    expect(engine.calculate('π'), closeTo(3.141592653589793, 1e-12));
    expect(engine.calculate('e^2'), closeTo(7.38905609893065, 1e-10));
    expect(engine.calculate('log(100)'), closeTo(2, 1e-12));
    expect(engine.calculate('5!'), 120);
    expect(engine.calculate('asin(1)'), closeTo(90, 1e-10));
  });

  test('solves equations with multiple real roots', () {
    final engine = CalculatorEngine();
    final roots = engine.solveEquation('x^2 = 4');
    expect(roots, hasLength(2));
    expect(roots[0], closeTo(-2, 1e-6));
    expect(roots[1], closeTo(2, 1e-6));
  });

  test('finds repeated roots between scan points', () {
    final roots = CalculatorEngine().solveEquation('(x-0.1)^2 = 0');
    expect(roots, hasLength(1));
    expect(roots.single, closeTo(0.1, 1e-6));
  });

  test('calculates symbolic derivatives and definite integrals', () {
    final engine = CalculatorEngine();
    final derivative = engine.differentiate('x^2');
    expect(derivative, contains('x'));
    expect(derivative, contains('2'));
    expect(
      engine.integrate('x^2', lowerBound: 0, upperBound: 3),
      closeTo(9, 1e-9),
    );
  });
}
