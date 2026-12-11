import 'dart:math' as math;

import 'package:math_expressions/math_expressions.dart';

class CalculatorEngine {
  final Parser _parser = Parser();
  bool isDegree = true;

  void toggleAngleMode() {
    isDegree = !isDegree;
  }

  double calculate(String expression) {
    final parsed = _parser.parse(_normalize(expression));
    final result = parsed.evaluate(EvaluationType.REAL, ContextModel());

    if (result is num && result.isFinite) {
      return result.toDouble();
    }

    throw const FormatException('Kết quả không hợp lệ');
  }

  String differentiate(String expression, {String variable = 'x'}) {
    final parsed = _parser.parse(_normalize(expression));
    return parsed.derive(variable).simplify().toString();
  }

  List<double> solveEquation(String equation, {String variable = 'x'}) {
    final equality = equation.indexOf('=');
    if (equality < 0 || equality != equation.lastIndexOf('=')) {
      throw const FormatException('Nhập phương trình dạng vế trái = vế phải');
    }

    final left = equation.substring(0, equality).trim();
    final right = equation.substring(equality + 1).trim();
    final difference = _parser.parse(
      '(${_normalize(left)})-(${_normalize(right)})',
    );

    double? evaluateAt(double value) {
      final context = ContextModel()
        ..bindVariable(Variable(variable), Number(value));
      final result = difference.evaluate(EvaluationType.REAL, context);
      if (result is num && result.isFinite) {
        return result.toDouble();
      }
      return null;
    }

    const minX = -100.0;
    const maxX = 100.0;
    const step = 0.25;
    const tolerance = 1e-8;
    final roots = <double>[];
    var olderX = minX;
    double? olderY;
    var previousX = minX;
    var previousY = evaluateAt(previousX);

    void addRoot(double root) {
      if (roots.every((existing) => (existing - root).abs() > 1e-5)) {
        roots.add(root);
      }
    }

    for (var x = minX + step; x <= maxX; x += step) {
      final y = evaluateAt(x);
      if (y != null && y.abs() <= tolerance) {
        addRoot(x);
      }

      if (previousY != null && y != null && previousY * y < 0) {
        var low = previousX;
        var high = x;
        var lowValue = previousY;

        for (var iteration = 0; iteration < 60; iteration++) {
          final middle = (low + high) / 2;
          final middleValue = evaluateAt(middle);
          if (middleValue == null) break;
          if (middleValue.abs() <= tolerance) {
            low = middle;
            high = middle;
            break;
          }
          if (lowValue * middleValue < 0) {
            high = middle;
          } else {
            low = middle;
            lowValue = middleValue;
          }
        }

        addRoot((low + high) / 2);
      }

      if (olderY != null &&
          previousY != null &&
          y != null &&
          previousY.abs() <= olderY.abs() &&
          previousY.abs() <= y.abs()) {
        var low = olderX;
        var high = x;
        final ratio = (math.sqrt(5) - 1) / 2;
        var first = high - ratio * (high - low);
        var second = low + ratio * (high - low);
        double absoluteValue(double point) =>
            evaluateAt(point)?.abs() ?? double.infinity;
        var firstValue = absoluteValue(first);
        var secondValue = absoluteValue(second);

        for (var iteration = 0; iteration < 60; iteration++) {
          if (firstValue <= secondValue) {
            high = second;
            second = first;
            secondValue = firstValue;
            first = high - ratio * (high - low);
            firstValue = absoluteValue(first);
          } else {
            low = first;
            first = second;
            firstValue = secondValue;
            second = low + ratio * (high - low);
            secondValue = absoluteValue(second);
          }
        }

        final minimum = (low + high) / 2;
        final minimumValue = evaluateAt(minimum);
        if (minimumValue != null && minimumValue.abs() <= tolerance) {
          addRoot(minimum);
        }
      }

      olderX = previousX;
      olderY = previousY;
      previousX = x;
      previousY = y;
    }

    if (roots.isEmpty) {
      throw const FormatException(
        'Không tìm thấy nghiệm thực trong khoảng [-100, 100]',
      );
    }
    roots.sort();
    return roots;
  }

  double integrate(
    String expression, {
    required double lowerBound,
    required double upperBound,
    String variable = 'x',
  }) {
    final parsed = _parser.parse(_normalize(expression));
    const intervals = 1000;
    final step = (upperBound - lowerBound) / intervals;

    double evaluateAt(double value) {
      final context = ContextModel()
        ..bindVariable(Variable(variable), Number(value));
      final result = parsed.evaluate(EvaluationType.REAL, context);
      if (result is! num || !result.isFinite) {
        throw const FormatException(
          'Biểu thức không xác định trong khoảng này',
        );
      }
      return result.toDouble();
    }

    var sum = evaluateAt(lowerBound) + evaluateAt(upperBound);
    for (var index = 1; index < intervals; index++) {
      final coefficient = index.isEven ? 2 : 4;
      sum += coefficient * evaluateAt(lowerBound + index * step);
    }
    return sum * step / 3;
  }

  String formatResult(double value) {
    if (value.isNaN || value.isInfinite) {
      throw const FormatException('Kết quả không hợp lệ');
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

  String _normalize(String expression) {
    var normalized = expression
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll(',', '.')
        .replaceAll('√(', 'sqrt(');

    normalized = _rewriteCalls(normalized, {
      'sin': (argument) =>
          'sin((${argument})${isDegree ? '*${math.pi}/180' : ''})',
      'cos': (argument) =>
          'cos((${argument})${isDegree ? '*${math.pi}/180' : ''})',
      'tan': (argument) =>
          'tan((${argument})${isDegree ? '*${math.pi}/180' : ''})',
      'asin': (argument) =>
          '(arcsin($argument)${isDegree ? '*180/${math.pi}' : ''})',
      'acos': (argument) =>
          '(arccos($argument)${isDegree ? '*180/${math.pi}' : ''})',
      'atan': (argument) =>
          '(arctan($argument)${isDegree ? '*180/${math.pi}' : ''})',
      'arcsin': (argument) =>
          '(arcsin($argument)${isDegree ? '*180/${math.pi}' : ''})',
      'arccos': (argument) =>
          '(arccos($argument)${isDegree ? '*180/${math.pi}' : ''})',
      'arctan': (argument) =>
          '(arctan($argument)${isDegree ? '*180/${math.pi}' : ''})',
      'log': (argument) => '(ln($argument)/ln(10))',
    });

    normalized = normalized
        .replaceAllMapped(
          RegExp(r'(?<![A-Za-z0-9_])π(?![A-Za-z0-9_])'),
          (_) => '(${math.pi})',
        )
        .replaceAllMapped(
          RegExp(r'(?<![A-Za-z0-9_])e(?![A-Za-z0-9_])'),
          (_) => '(${math.e})',
        );

    return normalized;
  }

  String _rewriteCalls(
    String source,
    Map<String, String Function(String argument)> rewrites,
  ) {
    final names = rewrites.keys.toList()
      ..sort((first, second) => second.length.compareTo(first.length));
    final output = StringBuffer();
    var index = 0;

    while (index < source.length) {
      String? matchedName;
      var openingParenthesis = -1;

      for (final name in names) {
        if (!source.startsWith(name, index)) continue;
        if (index > 0 && RegExp(r'[A-Za-z0-9_]').hasMatch(source[index - 1])) {
          continue;
        }

        var next = index + name.length;
        while (next < source.length && source[next].trim().isEmpty) {
          next++;
        }
        if (next < source.length && source[next] == '(') {
          matchedName = name;
          openingParenthesis = next;
          break;
        }
      }

      if (matchedName == null) {
        output.write(source[index]);
        index++;
        continue;
      }

      var depth = 1;
      var closingParenthesis = openingParenthesis + 1;
      while (closingParenthesis < source.length && depth > 0) {
        if (source[closingParenthesis] == '(') depth++;
        if (source[closingParenthesis] == ')') depth--;
        closingParenthesis++;
      }
      if (depth != 0) {
        output.write(source.substring(index));
        break;
      }

      final argument = source.substring(
        openingParenthesis + 1,
        closingParenthesis - 1,
      );
      final rewrittenArgument = _rewriteCalls(argument, rewrites);
      output.write(rewrites[matchedName]!(rewrittenArgument));
      index = closingParenthesis;
    }

    return output.toString();
  }
}
