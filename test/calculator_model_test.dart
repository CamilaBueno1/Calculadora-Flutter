import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/calculator_model.dart';

void main() {
  group('ExpressionEvaluator', () {
    test('respects precedence and right-associative powers', () {
      final evaluator = ExpressionEvaluator(degrees: true);

      expect(evaluator.evaluate('2+3*4'), 14);
      expect(evaluator.evaluate('-2^2'), -4);
      expect(evaluator.evaluate('2^3^2'), 512);
    });

    test('supports parentheses and implicit multiplication', () {
      final evaluator = ExpressionEvaluator(degrees: true);

      expect(evaluator.evaluate('3(4+1)+2π'), closeTo(15 + 2 * math.pi, 1e-10));
    });

    test('evaluates trigonometry using the selected angle unit', () {
      expect(
        ExpressionEvaluator(degrees: true).evaluate('sin(30)'),
        closeTo(0.5, 1e-12),
      );
      expect(
        ExpressionEvaluator(degrees: false).evaluate('sin(π/2)'),
        closeTo(1, 1e-12),
      );
      expect(
        ExpressionEvaluator(degrees: true).evaluate('asin(1)'),
        closeTo(90, 1e-12),
      );
    });

    test('supports factorial and modulo', () {
      final evaluator = ExpressionEvaluator(degrees: true);

      expect(evaluator.evaluate('5!'), 120);
      expect(evaluator.evaluate('17mod5'), 2);
    });

    test('reports division-by-zero and invalid function domains', () {
      final evaluator = ExpressionEvaluator(degrees: true);

      expect(() => evaluator.evaluate('1/0'), throwsFormatException);
      expect(() => evaluator.evaluate('sqrt(-1)'), throwsFormatException);
      expect(() => evaluator.evaluate('asin(2)'), throwsFormatException);
    });
  });

  test('continues from the displayed result after equals', () {
    final calculator = CalculatorModel();

    for (final key in ['2', '+', '3', '=', '×', '4', '=']) {
      calculator.press(key);
    }

    expect(calculator.display, '20');
  });

  test('applies a scientific function to the previous result', () {
    final calculator = CalculatorModel();

    for (final key in ['5', '+', '4', '=', '√x', '=']) {
      calculator.press(key);
    }

    expect(calculator.display, '3');
  });

  test('stores calculations in history and supports memory recall', () {
    final calculator = CalculatorModel();
    for (final key in ['2', '+', '3', '=']) {
      calculator.press(key);
    }

    expect(calculator.history, hasLength(1));
    expect(calculator.history.first.expression, '2+3');
    expect(calculator.history.first.result, '5');

    calculator.memoryAdd();
    calculator.clear();
    calculator.memoryRecall();

    expect(calculator.display, '5');

    calculator.memorySubtract();
    calculator.clear();
    calculator.memoryRecall();
    expect(calculator.display, '0');

    calculator.clearHistory();
    expect(calculator.history, isEmpty);
  });

  test('evaluates 2^x and log2 scientific functions', () {
    final evaluator = ExpressionEvaluator(degrees: true);

    expect(evaluator.evaluate('pow2(5)'), 32);
    expect(evaluator.evaluate('log2(8)'), closeTo(3, 1e-12));
  });
}
