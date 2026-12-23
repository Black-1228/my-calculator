
import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '我的計算機',
      theme: ThemeData.dark(),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String display = '0';
  double? firstNumber;
  String? operator;
  bool newNumber = true;

  void press(String value) {
    setState(() {
      if (value == 'AC') {
        display = '0';
        firstNumber = null;
        operator = null;
        newNumber = true;
        return;
      }

      if (value == '+/-') {
        if (display != '0') {
          display = display.startsWith('-')
              ? display.substring(1)
              : '-$display';
        }
        return;
      }

      if (value == '%') {
        final n = double.tryParse(display) ?? 0;
        display = format(n / 100);
        return;
      }

      if (['+', '-', '×', '÷'].contains(value)) {
        firstNumber = double.tryParse(display) ?? 0;
        operator = value;
        newNumber = true;
        return;
      }

      if (value == '=') {
        if (firstNumber == null || operator == null) return;

        final second = double.tryParse(display) ?? 0;
        double result = 0;

        switch (operator) {
          case '+':
            result = firstNumber! + second;
            break;
          case '-':
            result = firstNumber! - second;
            break;
          case '×':
            result = firstNumber! * second;
            break;
          case '÷':
            if (second == 0) {
              display = '錯誤';
              firstNumber = null;
              operator = null;
              newNumber = true;
              return;
            }
            result = firstNumber! / second;
            break;
        }

        display = format(result);
        firstNumber = null;
        operator = null;
        newNumber = true;
        return;
      }

      if (value == '.') {
        if (newNumber) {
          display = '0.';
          newNumber = false;
        } else if (!display.contains('.')) {
          display += '.';
        }
        return;
      }

      if (int.tryParse(value) != null) {
        if (newNumber || display == '0' || display == '錯誤') {
          display = value;
          newNumber = false;
        } else if (display.length < 15) {
          display += value;
        }
      }
    });
  }

  String format(double value) {
    if (!value.isFinite) return '錯誤';
    if (value.abs() >= 1e15) return value.toStringAsExponential(6);
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsPrecision(10)
        .replaceFirst(RegExp(r'\.?0+$'), '');
  }

  Widget calcButton(String text, {Color? color, Color? textColor}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: SizedBox.expand(
          child: ElevatedButton(
            onPressed: () => press(text),
            style: ElevatedButton.styleFrom(
              backgroundColor: color ?? const Color(0xFF333333),
              foregroundColor: textColor ?? Colors.white,
              shape: const CircleBorder(),
              padding: EdgeInsets.zero,
              elevation: 0,
            ),
            child: FittedBox(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buttonRow(List<String> values) {
    return Expanded(
      child: Row(
        children: values.map((v) {
          final isOperator = ['÷', '×', '-', '+', '='].contains(v);
          final isSpecial = ['AC', '+/-', '%'].contains(v);

          return calcButton(
            v,
            color: isOperator
                ? const Color(0xFFFF9500)
                : isSpecial
                    ? const Color(0xFFA5A5A5)
                    : const Color(0xFF333333),
            textColor: isSpecial ? Colors.black : Colors.white,
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: double.infinity,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    display,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 72,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              buttonRow(['AC', '+/-', '%', '÷']),
              buttonRow(['7', '8', '9', '×']),
              buttonRow(['4', '5', '6', '-']),
              buttonRow(['1', '2', '3', '+']),
              buttonRow(['0', '.', '=']),
            ],
          ),
        ),
      ),
    );
  }
}
