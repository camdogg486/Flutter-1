import 'package:flutter/material.dart';

void main() {
  runApp(const PhoneCalculatorApp());
}

class PhoneCalculatorApp extends StatelessWidget {
  const PhoneCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF000000),
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0';
  String _expression = '';
  double? _firstOperand;
  String? _operator;
  bool _shouldResetDisplay = false;

  void _onDigitPress(String digit) {
    setState(() {
      if (_display == 'Error' || _shouldResetDisplay) {
        _display = digit == '.' ? '0.' : digit;
        _shouldResetDisplay = false;
      } else if (_display == '0' && digit != '.') {
        _display = digit;
      } else {
        if (digit == '.' && _display.contains('.')) return;
        if (_display.replaceAll(RegExp(r'[-.]'), '').length >= 12) return;
        _display += digit;
      }
    });
  }

  void _onClear() {
    setState(() {
      if (_display != '0' && !_shouldResetDisplay && _operator != null) {
        _display = '0';
      } else {
        _display = '0';
        _expression = '';
        _firstOperand = null;
        _operator = null;
        _shouldResetDisplay = false;
      }
    });
  }

  void _onToggleSign() {
    if (_display == '0' || _display == 'Error') return;
    setState(() {
      _display =
          _display.startsWith('-') ? _display.substring(1) : '-$_display';
    });
  }

  void _onPercent() {
    final current = double.tryParse(_display);
    if (current == null || _display == 'Error') return;

    setState(() {
      final result = (_firstOperand != null && _operator != null)
          ? (_firstOperand! * current) / 100
          : current / 100;
      _display = _formatNumber(result);
      _shouldResetDisplay = true;
    });
  }

  void _onBackspace() {
    if (_display == 'Error' || _shouldResetDisplay) {
      setState(() {
        _display = '0';
        _shouldResetDisplay = false;
      });
      return;
    }
    setState(() {
      if (_display.length <= 1 ||
          (_display.length == 2 && _display.startsWith('-'))) {
        _display = '0';
      } else {
        _display = _display.substring(0, _display.length - 1);
      }
    });
  }

  void _onOperatorPress(String nextOperator) {
    final current = double.tryParse(_display);
    if (current == null || _display == 'Error') return;

    setState(() {
      if (_firstOperand == null) {
        _firstOperand = current;
      } else if (_operator != null && !_shouldResetDisplay) {
        final result = _evaluate(_firstOperand!, current, _operator!);
        if (result == null) {
          _setError();
          return;
        }
        _firstOperand = result;
        _display = _formatNumber(result);
      }
      _operator = nextOperator;
      _expression = '${_formatNumber(_firstOperand!)} $nextOperator';
      _shouldResetDisplay = true;
    });
  }

  void _onEqualsPress() {
    if (_firstOperand == null || _operator == null || _display == 'Error') {
      return;
    }
    final second = double.tryParse(_display);
    if (second == null) return;

    setState(() {
      final result = _evaluate(_firstOperand!, second, _operator!);
      if (result == null) {
        _setError();
        return;
      }
      _expression =
          '${_formatNumber(_firstOperand!)} $_operator ${_formatNumber(second)} =';
      _display = _formatNumber(result);
      _firstOperand = null;
      _operator = null;
      _shouldResetDisplay = true;
    });
  }

  void _setError() {
    _display = 'Error';
    _expression = '';
    _firstOperand = null;
    _operator = null;
    _shouldResetDisplay = true;
  }

  double? _evaluate(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return b == 0 ? null : a / b;
      default:
        return b;
    }
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble() && value.abs() < 1e12) {
      return value.toInt().toString();
    }
    final fixed = value.toStringAsFixed(8);
    return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  Widget _buildKey({
    required String label,
    required Color bgColor,
    required Color textColor,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: AspectRatio(
          aspectRatio: 1,
          child: Material(
            color: bgColor,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: Center(
                child: icon != null
                    ? Icon(icon, color: textColor, size: 28)
                    : Text(
                        label,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 30,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const numBg = Color(0xFF2B2B2E);
    const funcBg = Color(0xFFA5A5A7);
    const opBg = Color(0xFFFF9F0A);

    final clearLabel =
        (_display != '0' || _expression.isNotEmpty) ? 'C' : 'AC';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _expression,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF8E8E93),
                        fontSize: 22,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        _display,
                        maxLines: 1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 72,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      _buildKey(
                        label: clearLabel,
                        bgColor: funcBg,
                        textColor: Colors.black,
                        onTap: _onClear,
                      ),
                      _buildKey(
                        label: '+/-',
                        bgColor: funcBg,
                        textColor: Colors.black,
                        onTap: _onToggleSign,
                      ),
                      _buildKey(
                        label: '%',
                        bgColor: funcBg,
                        textColor: Colors.black,
                        onTap: _onPercent,
                      ),
                      _buildKey(
                        label: '÷',
                        bgColor: _operator == '÷' && _shouldResetDisplay
                            ? Colors.white
                            : opBg,
                        textColor: _operator == '÷' && _shouldResetDisplay
                            ? opBg
                            : Colors.white,
                        onTap: () => _onOperatorPress('÷'),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      _buildKey(
                        label: '7',
                        bgColor: numBg,
                        textColor: Colors.white,
                        onTap: () => _onDigitPress('7'),
                      ),
                      _buildKey(
                        label: '8',
                        bgColor: numBg,
                        textColor: Colors.white,
                        onTap: () => _onDigitPress('8'),
                      ),
                      _buildKey(
                        label: '9',
                        bgColor: numBg,
                        textColor: Colors.white,
                        onTap: () => _onDigitPress('9'),
                      ),
                      _buildKey(
                        label: '×',
                        bgColor: _operator == '×' && _shouldResetDisplay
                            ? Colors.white
                            : opBg,
                        textColor: _operator == '×' && _shouldResetDisplay
                            ? opBg
                            : Colors.white,
                        onTap: () => _onOperatorPress('×'),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      _buildKey(
                        label: '4',
                        bgColor: numBg,
                        textColor: Colors.white,
                        onTap: () => _onDigitPress('4'),
                      ),
                      _buildKey(
                        label: '5',
                        bgColor: numBg,
                        textColor: Colors.white,
                        onTap: () => _onDigitPress('5'),
                      ),
                      _buildKey(
                        label: '6',
                        bgColor: numBg,
                        textColor: Colors.white,
                        onTap: () => _onDigitPress('6'),
                      ),
                      _buildKey(
                        label: '-',
                        bgColor: _operator == '-' && _shouldResetDisplay
                            ? Colors.white
                            : opBg,
                        textColor: _operator == '-' && _shouldResetDisplay
                            ? opBg
                            : Colors.white,
                        onTap: () => _onOperatorPress('-'),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      _buildKey(
                        label: '1',
                        bgColor: numBg,
                        textColor: Colors.white,
                        onTap: () => _onDigitPress('1'),
                      ),
                      _buildKey(
                        label: '2',
                        bgColor: numBg,
                        textColor: Colors.white,
                        onTap: () => _onDigitPress('2'),
                      ),
                      _buildKey(
                        label: '3',
                        bgColor: numBg,
                        textColor: Colors.white,
                        onTap: () => _onDigitPress('3'),
                      ),
                      _buildKey(
                        label: '+',
                        bgColor: _operator == '+' && _shouldResetDisplay
                            ? Colors.white
                            : opBg,
                        textColor: _operator == '+' && _shouldResetDisplay
                            ? opBg
                            : Colors.white,
                        onTap: () => _onOperatorPress('+'),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      _buildKey(
                        label: '⌫',
                        icon: Icons.backspace_outlined,
                        bgColor: numBg,
                        textColor: Colors.white,
                        onTap: _onBackspace,
                      ),
                      _buildKey(
                        label: '0',
                        bgColor: numBg,
                        textColor: Colors.white,
                        onTap: () => _onDigitPress('0'),
                      ),
                      _buildKey(
                        label: '.',
                        bgColor: numBg,
                        textColor: Colors.white,
                        onTap: () => _onDigitPress('.'),
                      ),
                      _buildKey(
                        label: '=',
                        bgColor: opBg,
                        textColor: Colors.white,
                        onTap: _onEqualsPress,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}