import 'package:math_expressions/math_expressions.dart';

class CalculatorEngine {
  final Parser _parser = Parser();
  bool isDegree = true;

  double calculate(String expression) {
    var normalized = expression
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll(',', '.')
        .replaceAll('π', '${pi}')
        .replaceAll('e', '${e}')
        .replaceAll('√(', 'sqrt(')
        .replaceAll('×10^', '*10^');

    final parsed = _parser.parse(normalized);
    final context = ContextModel();
    final result = parsed.evaluate(EvaluationType.REAL, context);

    if (result is num) {
      return result.toDouble();
    }

    throw Exception('Không thể tính kết quả');
  }

  String formatResult(double value) {
    if (value.isNaN || value.isInfinite) {
      throw Exception('Kết quả không hợp lệ');
    }

    if (value == 0) return '0';
    if (value.abs() >= 1e12 || value.abs() < 1e-9) {
      return value.toStringAsExponential(10);
    }

    return value
        .toStringAsFixed(12)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
}