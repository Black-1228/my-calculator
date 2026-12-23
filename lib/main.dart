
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
  bool startNewNumber = true;

  void calculate(String value) {
    setState(() {
      // 全部清除
      if (value == 'AC') {
        display = '0';
        firstNumber = null;
        operator = null;
        startNewNumber = true;
        return;
      }

      // 正負切換
      if (value == '+/-') {
        if (display != '0' && display != '錯誤') {
          display = display.startsWith('-')
              ? display.substring(1)
              : '-$display';
        }
        return;
      }

      // 百分比
      if (value == '%') {
        double? number = double.tryParse(display);
        if (number != null) {
          display = formatNumber(number / 100);
        }
        return;
      }

      // 選擇運算符號
      if (['+', '-', '×', '÷'].contains(value)) {
        firstNumber = double.tryParse(display);
        operator = value;
        startNewNumber = true;
        return;
      }

      // 計算結果
      if (value == '=') {
        if (firstNumber == null || operator == null) return;

        double secondNumber = double.tryParse(display) ?? 0;
        double result = 0;

        switch (operator) {
          case '+':
            result = firstNumber! + secondNumber;
            break;
          case '-':
            result = firstNumber! - secondNumber;
            break;
          case '×':
            result = firstNumber! * secondNumber;
            break;
          case '÷':
            if (secondNumber == 0) {
              display = '錯誤';
              firstNumber = null;
              operator = null;
              startNewNumber = true;
              return;
            }
            result = firstNumber! / secondNumber;
            break;
        }

        display = formatNumber(result);
        firstNumber = null;
        operator = null;
        startNewNumber = true;
        return;
      }

      // 小數點
      if (value == '.') {
        if (startNewNumber) {
          display = '0.';
          startNewNumber = false;
        } else if (!display.contains('.')) {
          display += '.';
        }
        return;
      }

      // 數字輸入
      if (RegExp(r'^[0-9]$').hasMatch(value)) {
        if (startNewNumber || display == '0' || display == '錯誤') {
          display = value;
          startNewNumber = false;
        } else if (display.length < 15) {
          display += value;
        }
      }
    });
  }

  // 數字格式化
  String formatNumber(double number) {
    if (!number.isFinite) return '錯誤';

    if (number.abs() >= 1e15) {
      return number.toStringAsExponential(6);
    }

    if (number == number.truncateToDouble()) {
      return number.toInt().toString();
    }

    return number.toStringAsPrecision(10)
        .replaceFirst(RegExp(r'\.?0+$'), '');
  }

  // 建立計算機按鈕
  Widget buildButton(String value) {
    bool isOperator = ['÷', '×', '-', '+', '='].contains(value);
    bool isSpecial = ['AC', '+/-', '%'].contains(value);

    Color backgroundColor;

    if (isOperator) {
      backgroundColor = const Color(0xFFFF9500);
    } else if (isSpecial) {
      backgroundColor = const Color(0xFFA5A5A5);
    } else {
      backgroundColor = const Color(0xFF333333);
    }

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: AspectRatio(
          aspectRatio: 1,
          child: ElevatedButton(
            onPressed: () => calculate(value),
            style: ElevatedButton.styleFrom(
              backgroundColor: backgroundColor,
              foregroundColor:
                  isSpecial ? Colors.black : Colors.white,
              shape: const CircleBorder(),
              padding: EdgeInsets.zero,
              elevation: 0,
            ),
            child: FittedBox(
              child: Text(
                value,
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

  // 建立按鈕列
  Widget buildRow(List<String> values) {
    return Expanded(
      child: Row(
        children: values.map(buildButton).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            children: [
              const Spacer(),

              // 顯示計算數字
              Container(
                width: double.infinity,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 25,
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

              const SizedBox(height: 15),

              // 計算機按鈕
              buildRow(['AC', '+/-', '%', '÷']),
              buildRow(['7', '8', '9', '×']),
              buildRow(['4', '5', '6', '-']),
              buildRow(['1', '2', '3', '+']),
              buildRow(['0', '.', '=']),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
