
import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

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
  double? first;
  String? operation;
  bool newNumber = true;

  String format(double n) {
    if (!n.isFinite) return '錯誤';
    if (n.abs() >= 1e15) return n.toStringAsExponential(6);
    if (n == n.truncateToDouble()) return n.toInt().toString();
    return n.toStringAsPrecision(10)
        .replaceFirst(RegExp(r'\.?0+$'), '');
  }

  void press(String v) {
    setState(() {
      if (v == 'AC') {
        display = '0';
        first = null;
        operation = null;
        newNumber = true;
        return;
      }

      if (v == '+/-') {
        if (display != '0' && display != '錯誤') {
          display = display.startsWith('-')
              ? display.substring(1)
              : '-$display';
        }
        return;
      }

      if (v == '%') {
        final n = double.tryParse(display);
        if (n != null) display = format(n / 100);
        return;
      }

      if (['+', '-', '×', '÷'].contains(v)) {
        first = double.tryParse(display);
        operation = v;
        newNumber = true;
        return;
      }

      if (v == '=') {
        if (first == null || operation == null) return;
        final second = double.tryParse(display) ?? 0;
        double result;

        switch (operation) {
          case '+':
            result = first! + second;
          case '-':
            result = first! - second;
          case '×':
            result = first! * second;
          case '÷':
            if (second == 0) {
              display = '錯誤';
              first = null;
              operation = null;
              newNumber = true;
              return;
            }
            result = first! / second;
          default:
            return;
        }

        display = format(result);
        first = null;
        operation = null;
        newNumber = true;
        return;
      }

      if (v == '.') {
        if (newNumber) {
          display = '0.';
          newNumber = false;
        } else if (!display.contains('.')) {
          display += '.';
        }
        return;
      }

      if (RegExp(r'^[0-9]$').hasMatch(v)) {
        if (newNumber || display == '0' || display == '錯誤') {
          display = v;
          newNumber = false;
        } else if (display.length < 15) {
          display += v;
        }
      }
    });
  }

  Widget button(String value) {
    final isOperator = ['÷', '×', '-', '+', '='].contains(value);
    final isSpecial = ['AC', '+/-', '%'].contains(value);

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: ElevatedButton(
          onPressed: () => press(value),
          style: ElevatedButton.styleFrom(
            backgroundColor: isOperator
                ? const Color(0xFFFF9500)
                : isSpecial
                    ? const Color(0xFFA5A5A5)
                    : const Color(0xFF333333),
            foregroundColor: isSpecial ? Colors.black : Colors.white,
            shape: const CircleBorder(),
            padding: EdgeInsets.zero,
          ),
          child: FittedBox(
            child: Text(value, style: const TextStyle(fontSize: 28)),
          ),
        ),
      ),
    );
  }

  Widget row(List<String> values) {
    return Expanded(
      child: Row(children: values.map(button).toList()),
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
                alignment: Alignment.centerRight,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 24),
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
              row(['AC', '+/-', '%', '÷']),
              row(['7', '8', '9', '×']),
              row(['4', '5', '6', '-']),
              row(['1', '2', '3', '+']),
              row(['0', '.', '=']),
            ],
          ),
        ),
      ),
    );
  }
}
