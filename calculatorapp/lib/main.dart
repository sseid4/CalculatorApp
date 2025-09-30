import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// Calculator Engine - handles all calculations
class CalculatorEngine {
  static double performOperation(
    String operator,
    double operand1,
    double operand2,
  ) {
    switch (operator) {
      case '+':
        return _add(operand1, operand2);
      case '-':
        return _subtract(operand1, operand2);
      case '×':
        return _multiply(operand1, operand2);
      case '÷':
        return _divide(operand1, operand2);
      default:
        throw ArgumentError('Unknown operator: $operator');
    }
  }

  static double _add(double a, double b) => a + b;
  static double _subtract(double a, double b) => a - b;
  static double _multiply(double a, double b) => a * b;
  static double _divide(double a, double b) {
    if (b == 0) throw ArgumentError('Division by zero');
    return a / b;
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const CalculatorHomePage(title: 'Calculator'),
    );
  }
}

class CalculatorHomePage extends StatefulWidget {
  const CalculatorHomePage({super.key, required this.title});

  final String title;

  @override
  State<CalculatorHomePage> createState() => _CalculatorHomePageState();
}

class _CalculatorHomePageState extends State<CalculatorHomePage> {
  // Calculator state variables
  String display = "0";
  String operator = "";
  double firstOperand = 0;
  bool waitingForOperand = false;

  // Method to handle number input
  void _inputDigit(String digit) {
    // setState triggers UI rebuild with new values
    setState(() {
      if (waitingForOperand) {
        display = digit;
        waitingForOperand = false;
      } else {
        display = display == "0" ? digit : display + digit;
      }
    });
  }

  // Method to handle operator input
  void _inputOperator(String newOperator) {
    setState(() {
      if (operator.isNotEmpty && !waitingForOperand) {
        // Enable chained calculations: 5+3+2 = calculate 5+3 first, then +2
        _calculate();
      }

      firstOperand = double.parse(display);
      operator = newOperator;
      waitingForOperand = true;
    });
  }

  // Method to perform calculation
  void _calculate() {
    setState(() {
      if (operator.isNotEmpty && !waitingForOperand) {
        try {
          double secondOperand = double.parse(display);
          double result = CalculatorEngine.performOperation(
            operator,
            firstOperand,
            secondOperand,
          );

          // Format the result to remove unnecessary decimal places
          if (result == result.toInt()) {
            display = result.toInt().toString();
          } else {
            display = result.toString();
          }

          operator = "";
          firstOperand = result;
          waitingForOperand = true;
        } catch (e) {
          // Handle any calculation errors (like division by zero) gracefully
          display = "Error";
        }
      }
    });
  }

  // Method to clear the calculator
  void _clear() {
    setState(() {
      display = "0";
      operator = "";
      firstOperand = 0;
      waitingForOperand = false;
    });
  }

  // Custom button widget
  Widget calculatorButton({
    required String text,
    required VoidCallback onPressed,
    Color? backgroundColor,
    Color? textColor,
  }) {
    return Container(
      margin: const EdgeInsets.all(4),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? Colors.grey[200],
          foregroundColor: textColor ?? Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.all(20),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Column(
        children: [
          // Display area - takes 2/5 of screen height
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(20),
              alignment: Alignment.bottomRight,
              child: Text(
                display,
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          // Button area - takes 3/5 of screen height
          Expanded(
            flex: 3,
            child: GridView.count(
              crossAxisCount: 4, // Creates standard calculator 4x4 grid layout
              padding: const EdgeInsets.all(8),
              children: [
                // Row 1
                calculatorButton(text: "7", onPressed: () => _inputDigit("7")),
                calculatorButton(text: "8", onPressed: () => _inputDigit("8")),
                calculatorButton(text: "9", onPressed: () => _inputDigit("9")),
                calculatorButton(
                  text: "÷",
                  onPressed: () => _inputOperator("÷"),
                  backgroundColor: Colors.blue,
                  textColor: Colors.white,
                ),

                // Row 2
                calculatorButton(text: "4", onPressed: () => _inputDigit("4")),
                calculatorButton(text: "5", onPressed: () => _inputDigit("5")),
                calculatorButton(text: "6", onPressed: () => _inputDigit("6")),
                calculatorButton(
                  text: "×",
                  onPressed: () => _inputOperator("×"),
                  backgroundColor: Colors.blue,
                  textColor: Colors.white,
                ),

                // Row 3
                calculatorButton(text: "1", onPressed: () => _inputDigit("1")),
                calculatorButton(text: "2", onPressed: () => _inputDigit("2")),
                calculatorButton(text: "3", onPressed: () => _inputDigit("3")),
                calculatorButton(
                  text: "+",
                  onPressed: () => _inputOperator("+"),
                  backgroundColor: Colors.blue,
                  textColor: Colors.white,
                ),

                // Row 4
                calculatorButton(
                  text: "C",
                  onPressed: _clear,
                  backgroundColor: Colors.orange,
                  textColor: Colors.white,
                ),
                calculatorButton(text: "0", onPressed: () => _inputDigit("0")),
                calculatorButton(
                  text: "=",
                  onPressed: _calculate,
                  backgroundColor: Colors.green,
                  textColor: Colors.white,
                ),
                calculatorButton(
                  text: "-",
                  onPressed: () => _inputOperator("-"),
                  backgroundColor: Colors.blue,
                  textColor: Colors.white,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
