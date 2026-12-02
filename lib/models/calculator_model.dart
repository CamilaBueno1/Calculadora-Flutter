import 'dart:math' as math;

class CalculationRecord {
  const CalculationRecord({required this.expression, required this.result});

  final String expression;
  final String result;
}

class CalculatorModel {
  String expression = '';
  String display = '0';
  String? preview;
  String? errorMessage;
  bool degrees = true;
  bool secondFunction = false;
  double? memory;
  final List<CalculationRecord> history = [];

  int _activeOperandStart = 0;
  bool _justCalculated = false;

  String get expressionLabel =>
      expression.replaceAll('*', '×').replaceAll('/', '÷');

  bool get hasMemory => memory != null;

  bool get justCalculated => _justCalculated;

  String? get memoryLabel {
    final value = memory;
    if (value == null) return null;
    try {
      return _format(value);
    } on FormatException {
      return null;
    }
  }

  void press(String key) {
    if (key == 'AC') {
      clear();
      return;
    }

    if (display == 'Error') {
      if (_isDigit(key) || key == '.') {
        clear();
      } else {
        return;
      }
    }

    switch (key) {
      case '⌫':
        _backspace();
      case '±':
        _toggleSign();
      case '%':
        _appendPostfix('%');
      case '+':
      case '-':
      case '×':
      case '÷':
      case '^':
      case 'mod':
        _appendOperator(
          key == '×'
              ? '*'
              : key == '÷'
              ? '/'
              : key,
        );
      case '=':
        calculate();
      case '.':
        _appendDecimal();
      case 'π':
      case 'e':
        _appendConstant(key);
      case '(':
        _appendOpenParenthesis();
      case ')':
        _appendCloseParenthesis();
      case 'x²':
        _appendPostfix('^2');
      case 'x³':
        _appendPostfix('^3');
      case 'xʸ':
        _appendOperator('^');
      case '√x':
        _applyFunction('sqrt');
      case '∛x':
        _applyFunction('cbrt');
      case '10ˣ':
        _applyFunction('pow10');
      case '2ˣ':
        _applyFunction('pow2');
      case 'eˣ':
        _applyFunction('exp');
      case 'log':
        _applyFunction('log');
      case 'log₂':
        _applyFunction('log2');
      case 'ln':
        _applyFunction('ln');
      case '1/x':
        _applyFunction('reciprocal');
      case '|x|':
        _applyFunction('abs');
      case 'Rand':
        _appendConstant(_format(math.Random().nextDouble()));
      case 'n!':
        _appendPostfix('!');
      case 'sin':
      case 'cos':
      case 'tan':
        _applyFunction(secondFunction ? 'a$key' : key);
      case 'sin⁻¹':
        _applyFunction('asin');
      case 'cos⁻¹':
        _applyFunction('acos');
      case 'tan⁻¹':
        _applyFunction('atan');
      default:
        if (_isDigit(key)) _appendDigit(key);
    }

    if (display != 'Error') _refresh();
  }

  void clear() {
    expression = '';
    display = '0';
    preview = null;
    errorMessage = null;
    _activeOperandStart = 0;
    _justCalculated = false;
  }

  void toggleDegrees() {
    degrees = !degrees;
    _refresh();
  }

  void toggleSecondFunction() {
    secondFunction = !secondFunction;
  }

  void memoryClear() {
    memory = null;
  }

  void memoryAdd() {
    final value = _currentValue();
    if (value != null) memory = (memory ?? 0) + value;
  }

  void memorySubtract() {
    final value = _currentValue();
    if (value != null) memory = (memory ?? 0) - value;
  }

  void clearHistory() {
    history.clear();
  }

  void memoryRecall() {
    final value = memory;
    if (value == null) return;
    if (_justCalculated) clear();
    _insertFactor(_format(value));
    _refresh();
  }

  void calculate() {
    if (expression.isEmpty || _justCalculated) return;
    try {
      final value = ExpressionEvaluator(degrees: degrees).evaluate(expression);
      final result = _format(value);
      history.insert(
        0,
        CalculationRecord(expression: expression, result: result),
      );
      if (history.length > 30) history.removeLast();
      display = result;
      preview = result;
      errorMessage = null;
      _justCalculated = true;
    } on FormatException catch (error) {
      display = 'Error';
      preview = null;
      errorMessage = error.message.toString();
    }
  }

  void loadExpression(String value) {
    expression = value;
    display = '0';
    _activeOperandStart = expression.length;
    _justCalculated = false;
    errorMessage = null;
    _refresh();
  }

  void loadResult(String value) {
    expression = value;
    display = value;
    preview = value;
    errorMessage = null;
    _activeOperandStart = 0;
    _justCalculated = true;
  }

  double? _currentValue() {
    if (expression.isEmpty) return double.tryParse(display);
    try {
      return ExpressionEvaluator(degrees: degrees).evaluate(expression);
    } on FormatException {
      return double.tryParse(display);
    }
  }

  void _appendDigit(String digit) {
    _startFreshExpressionIfNeeded();
    if (_endsInFactor && _activeOperandStart >= expression.length) {
      expression += '*';
      _activeOperandStart = expression.length;
    }

    final match = RegExp(r'(\d+(?:\.\d*)?|\.\d+)$').firstMatch(expression);
    if (match != null &&
        match.group(0) == '0' &&
        _activeOperandStart <= match.start &&
        !match.group(0)!.contains('.')) {
      expression = expression.substring(0, match.start) + digit;
      return;
    }
    if (match == null && _activeOperandStart == expression.length) {
      _activeOperandStart = expression.length;
    }
    expression += digit;
  }

  void _appendDecimal() {
    _startFreshExpressionIfNeeded();
    if (_endsInFactor && _activeOperandStart >= expression.length) {
      expression += '*';
      _activeOperandStart = expression.length;
    }

    final match = RegExp(r'(\d+(?:\.\d*)?|\.\d+)$').firstMatch(expression);
    if (match != null) {
      if (!match.group(0)!.contains('.')) expression += '.';
      return;
    }

    _activeOperandStart = expression.length;
    expression += '0.';
  }

  void _appendOperator(String operator) {
    if (_justCalculated) {
      expression = display;
      _activeOperandStart = 0;
      _justCalculated = false;
    }
    if (expression.isEmpty) {
      if (operator == '-') expression = '-';
      _activeOperandStart = expression.length;
      return;
    }

    final trimmed = expression.trimRight();
    final last = trimmed.isEmpty ? '' : trimmed.substring(trimmed.length - 1);
    if (operator == '-' && '+-*/^'.contains(last)) {
      expression = '$trimmed-';
    } else if ('+-*/^'.contains(last)) {
      expression = trimmed.substring(0, trimmed.length - 1) + operator;
    } else if (trimmed.endsWith('mod') && operator == '-') {
      expression = '$trimmed-';
    } else if (trimmed.endsWith('mod')) {
      expression = trimmed.substring(0, trimmed.length - 3) + operator;
    } else {
      expression = '$trimmed$operator';
    }
    _activeOperandStart = expression.length;
  }

  void _appendConstant(String value) {
    _startFreshExpressionIfNeeded();
    _insertFactor(value);
  }

  void _appendOpenParenthesis() {
    _startFreshExpressionIfNeeded();
    if (_endsInFactor) expression += '*';
    _activeOperandStart = expression.length;
    expression += '(';
  }

  void _appendCloseParenthesis() {
    if (_openParentheses <= 0 ||
        expression.isEmpty ||
        '+-*/^('.contains(expression.substring(expression.length - 1))) {
      return;
    }
    expression += ')';
  }

  void _appendPostfix(String suffix) {
    if (_justCalculated) {
      expression = display;
      _activeOperandStart = 0;
      _justCalculated = false;
    }
    if (expression.isEmpty) expression = '0';
    if (_endsInFactor) expression += suffix;
  }

  void _applyFunction(String function) {
    if (_justCalculated) {
      expression = display;
      _activeOperandStart = 0;
      _justCalculated = false;
    }
    if (expression.isEmpty) {
      expression = '$function(';
      _activeOperandStart = expression.length;
      return;
    }

    if (_activeOperandStart < expression.length) {
      final operand = expression.substring(_activeOperandStart);
      if (operand.isNotEmpty && !operand.endsWith('(')) {
        expression =
            '${expression.substring(0, _activeOperandStart)}$function($operand)';
        return;
      }
    }

    if (_endsInFactor) expression += '*';
    expression += '$function(';
    _activeOperandStart = expression.length;
  }

  void _toggleSign() {
    if (_justCalculated) {
      expression = display;
      _activeOperandStart = 0;
      _justCalculated = false;
    }
    if (expression.isEmpty) {
      expression = '-0';
      _activeOperandStart = 0;
      return;
    }

    final number = RegExp(r'(\d+(?:\.\d*)?|\.\d+)$').firstMatch(expression);
    if (number != null && number.start >= _activeOperandStart) {
      final prefix = expression.substring(0, number.start);
      final value = number.group(0)!;
      if (prefix.endsWith('-') &&
          (prefix.length == 1 ||
              '+-*/^('.contains(prefix[prefix.length - 2]))) {
        expression = '${prefix.substring(0, prefix.length - 1)}$value';
        _activeOperandStart = math.min(_activeOperandStart, expression.length);
      } else {
        expression = '$prefix-$value';
      }
      return;
    }

    if (_endsInFactor && _activeOperandStart < expression.length) {
      final operand = expression.substring(_activeOperandStart);
      expression = '${expression.substring(0, _activeOperandStart)}-($operand)';
    } else if ('+-*/^('.contains(expression[expression.length - 1])) {
      expression += '-0';
    }
  }

  void _backspace() {
    if (_justCalculated) {
      expression = '';
      display = '0';
      preview = null;
      _activeOperandStart = 0;
      _justCalculated = false;
      return;
    }
    if (expression.isEmpty) return;
    expression = expression.substring(0, expression.length - 1);
    _activeOperandStart = math.min(_activeOperandStart, expression.length);
  }

  void _insertFactor(String factor) {
    if (_endsInFactor) expression += '*';
    _activeOperandStart = expression.length;
    expression += factor;
  }

  void _startFreshExpressionIfNeeded() {
    if (!_justCalculated) return;
    expression = '';
    display = '0';
    preview = null;
    _activeOperandStart = 0;
    _justCalculated = false;
  }

  bool get _endsInFactor {
    if (expression.isEmpty) return false;
    final last = expression[expression.length - 1];
    return RegExp(r'[\d.)%!πe]').hasMatch(last);
  }

  int get _openParentheses {
    var count = 0;
    for (final character in expression.split('')) {
      if (character == '(') count++;
      if (character == ')') count--;
    }
    return count;
  }

  void _refresh() {
    errorMessage = null;
    if (expression.isEmpty) {
      preview = null;
      display = '0';
      return;
    }

    try {
      preview = _format(
        ExpressionEvaluator(degrees: degrees).evaluate(expression),
      );
    } on FormatException {
      preview = null;
    }

    if (_justCalculated) return;
    final number = RegExp(r'(\d+(?:\.\d*)?|\.\d+)$').firstMatch(expression);
    if (number != null) {
      display = number.group(0)!;
    } else if (expression.endsWith('π') || expression.endsWith('e')) {
      display = expression.substring(expression.length - 1);
    } else if (_endsInFactor && preview != null) {
      display = preview!;
    } else {
      display = '0';
    }
  }

  static bool _isDigit(String value) =>
      value.length == 1 &&
      value.codeUnitAt(0) >= 48 &&
      value.codeUnitAt(0) <= 57;

  static String _format(double value) {
    if (!value.isFinite) throw const FormatException('Resultado no definido');
    final absolute = value.abs();
    if (absolute >= 1e12 || (absolute != 0 && absolute < 1e-8)) {
      return value.toStringAsExponential(7);
    }
    final fixed = value.toStringAsFixed(10);
    if (!fixed.contains('.')) return fixed;
    return fixed
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
}

class ExpressionEvaluator {
  ExpressionEvaluator({required this.degrees});

  final bool degrees;
  late List<String> _tokens;
  int _position = 0;

  double evaluate(String expression) {
    _tokens = _tokenize(expression);
    _position = 0;
    if (_tokens.isEmpty) throw const FormatException('Escribe una expresión');
    final result = _parseAddition();
    if (_position != _tokens.length) {
      throw const FormatException('Revisa la expresión');
    }
    if (!result.isFinite) {
      throw const FormatException('Resultado fuera de rango');
    }
    return result;
  }

  List<String> _tokenize(String expression) {
    final rawTokens = <String>[];
    var index = 0;
    while (index < expression.length) {
      final character = expression[index];
      if (character.trim().isEmpty) {
        index++;
        continue;
      }
      if (_isDigit(character) || character == '.') {
        final start = index;
        var sawDigit = false;
        while (index < expression.length && _isDigit(expression[index])) {
          sawDigit = true;
          index++;
        }
        if (index < expression.length && expression[index] == '.') {
          index++;
          while (index < expression.length && _isDigit(expression[index])) {
            sawDigit = true;
            index++;
          }
        }
        if (!sawDigit) throw const FormatException('Número inválido');
        if (index < expression.length &&
            (expression[index] == 'e' || expression[index] == 'E')) {
          var exponentEnd = index + 1;
          if (exponentEnd < expression.length &&
              (expression[exponentEnd] == '+' ||
                  expression[exponentEnd] == '-')) {
            exponentEnd++;
          }
          final digitsStart = exponentEnd;
          while (exponentEnd < expression.length &&
              _isDigit(expression[exponentEnd])) {
            exponentEnd++;
          }
          if (exponentEnd > digitsStart) index = exponentEnd;
        }
        rawTokens.add(expression.substring(start, index));
        continue;
      }
      if (character == 'π') {
        rawTokens.add(character);
        index++;
        continue;
      }
      if (_isLetter(character)) {
        final start = index;
        while (index < expression.length && _isLetter(expression[index])) {
          index++;
        }
        var identifier = expression.substring(start, index);
        if (identifier == 'pow') {
          while (index < expression.length && _isDigit(expression[index])) {
            identifier += expression[index];
            index++;
          }
        } else if (identifier == 'log' &&
            index < expression.length &&
            expression[index] == '2') {
          identifier += '2';
          index++;
        }
        rawTokens.add(identifier);
        continue;
      }
      if ('+-*/^()%!'.contains(character)) {
        rawTokens.add(character);
        index++;
        continue;
      }
      throw const FormatException('Hay un símbolo no reconocido');
    }

    final tokens = <String>[];
    for (var i = 0; i < rawTokens.length; i++) {
      final current = rawTokens[i];
      if (i > 0 && _endsFactor(rawTokens[i - 1]) && _startsFactor(current)) {
        tokens.add('*');
      }
      tokens.add(current);
    }
    return tokens;
  }

  double _parseAddition() {
    var result = _parseMultiplication();
    while (_match('+') || _match('-')) {
      final operator = _previous;
      final right = _parseMultiplication();
      result = operator == '+' ? result + right : result - right;
    }
    return result;
  }

  double _parseMultiplication() {
    var result = _parseUnary();
    while (_match('*') || _match('/') || _match('mod')) {
      final operator = _previous;
      final right = _parseUnary();
      if ((operator == '/' || operator == 'mod') && right == 0) {
        throw const FormatException('No se puede dividir entre cero');
      }
      switch (operator) {
        case '*':
          result *= right;
        case '/':
          result /= right;
        case 'mod':
          result %= right;
      }
    }
    return result;
  }

  double _parseUnary() {
    if (_match('+')) return _parseUnary();
    if (_match('-')) return -_parseUnary();
    return _parsePower();
  }

  double _parsePower() {
    final base = _parsePostfix();
    if (_match('^')) {
      final exponent = _parseUnary();
      return math.pow(base, exponent).toDouble();
    }
    return base;
  }

  double _parsePostfix() {
    var value = _parsePrimary();
    while (_match('!') || _match('%')) {
      final operator = _previous;
      if (operator == '%') {
        value /= 100;
      } else {
        if (value < 0 || value > 170 || value.roundToDouble() != value) {
          throw const FormatException(
            'El factorial requiere un entero de 0 a 170',
          );
        }
        var factorial = 1.0;
        for (var factor = 2; factor <= value; factor++) {
          factorial *= factor;
        }
        value = factorial;
      }
    }
    return value;
  }

  double _parsePrimary() {
    if (_match('(')) {
      final value = _parseAddition();
      _expect(')');
      return value;
    }

    if (_position >= _tokens.length) {
      throw const FormatException('Expresión incompleta');
    }
    final token = _tokens[_position++];
    final number = double.tryParse(token);
    if (number != null) return number;
    if (token == 'π') return math.pi;
    if (token == 'e') return math.e;
    if (_match('(')) {
      final argument = _parseAddition();
      _expect(')');
      return _evaluateFunction(token, argument);
    }
    throw const FormatException('Falta un número o una función');
  }

  double _evaluateFunction(String function, double value) {
    final radians = degrees ? value * math.pi / 180 : value;
    switch (function) {
      case 'sin':
        return _cleanTrig(math.sin(radians));
      case 'cos':
        return _cleanTrig(math.cos(radians));
      case 'tan':
        if (math.cos(radians).abs() < 1e-12) {
          throw const FormatException('La tangente no está definida');
        }
        return math.tan(radians);
      case 'asin':
        _requireRange(value, -1, 1);
        return _fromRadians(math.asin(value));
      case 'acos':
        _requireRange(value, -1, 1);
        return _fromRadians(math.acos(value));
      case 'atan':
        return _fromRadians(math.atan(value));
      case 'sqrt':
        if (value < 0) {
          throw const FormatException('No existe raíz real');
        }
        return math.sqrt(value);
      case 'cbrt':
        return value < 0
            ? -math.pow(-value, 1 / 3).toDouble()
            : math.pow(value, 1 / 3).toDouble();
      case 'pow10':
        return math.pow(10, value).toDouble();
      case 'pow2':
        return math.pow(2, value).toDouble();
      case 'exp':
        return math.exp(value);
      case 'log':
        if (value <= 0) {
          throw const FormatException('log requiere un valor positivo');
        }
        return math.log(value) / math.ln10;
      case 'log2':
        if (value <= 0) {
          throw const FormatException('log₂ requiere un valor positivo');
        }
        return math.log(value) / math.ln2;
      case 'ln':
        if (value <= 0) {
          throw const FormatException('ln requiere un valor positivo');
        }
        return math.log(value);
      case 'reciprocal':
        if (value == 0) {
          throw const FormatException('No se puede dividir entre cero');
        }
        return 1 / value;
      case 'abs':
        return value.abs();
      default:
        throw const FormatException('Función no reconocida');
    }
  }

  double _fromRadians(double value) => degrees ? value * 180 / math.pi : value;

  double _cleanTrig(double value) => value.abs() < 1e-14 ? 0 : value;

  void _requireRange(double value, double minimum, double maximum) {
    if (value < minimum || value > maximum) {
      throw const FormatException('Valor fuera del dominio de la función');
    }
  }

  bool _match(String token) {
    if (_position >= _tokens.length || _tokens[_position] != token) {
      return false;
    }
    _position++;
    return true;
  }

  String get _previous => _tokens[_position - 1];

  void _expect(String token) {
    if (!_match(token)) {
      throw const FormatException('Paréntesis incompletos');
    }
  }

  static bool _endsFactor(String token) =>
      double.tryParse(token) != null ||
      token == 'π' ||
      token == 'e' ||
      token == ')' ||
      token == '!' ||
      token == '%';

  static bool _startsFactor(String token) =>
      double.tryParse(token) != null ||
      token == 'π' ||
      token == 'e' ||
      token == '(' ||
      _functions.contains(token);

  static const _functions = {
    'sin',
    'cos',
    'tan',
    'asin',
    'acos',
    'atan',
    'sqrt',
    'cbrt',
    'pow10',
    'pow2',
    'exp',
    'log',
    'log2',
    'ln',
    'reciprocal',
    'abs',
  };

  static bool _isDigit(String character) =>
      character.codeUnitAt(0) >= 48 && character.codeUnitAt(0) <= 57;

  static bool _isLetter(String character) {
    final code = character.codeUnitAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }
}
