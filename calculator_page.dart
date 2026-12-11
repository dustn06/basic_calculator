import 'package:flutter/material.dart';

import 'calculator_engine.dart';
import 'history_store.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage>
    with SingleTickerProviderStateMixin {
  final CalculatorEngine _engine = CalculatorEngine();
  final HistoryStore _historyStore = HistoryStore();

  String _expression = '';
  String _result = '0';
  List<String> _history = [];
  bool _showHistory = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final data = await _historyStore.load();
    setState(() => _history = data);
  }

  void _input(String value) {
    setState(() {
      _expression += value;
      _result = '0';
    });
  }

  void _delete() {
    if (_expression.isEmpty) return;
    setState(() {
      _expression = _expression.substring(0, _expression.length - 1);
    });
  }

  void _clear() {
    setState(() {
      _expression = '';
      _result = '0';
    });
  }

  Future<void> _calculate() async {
    if (_expression.isEmpty) return;

    try {
      final value = _engine.calculate(_expression);
      final formatted = _engine.formatResult(value);

      setState(() => _result = formatted);

      final record = '$_expression = $formatted';
      await _historyStore.add(record);
      await _loadHistory();
    } catch (error) {
      setState(() => _result = 'Error');
    }
  }

  Future<void> _showMathTools() async {
    final expressionController = TextEditingController();
    final variableController = TextEditingController(text: 'x');
    final lowerController = TextEditingController(text: '0');
    final upperController = TextEditingController(text: '1');
    var operation = 'solve';
    String? output;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Công cụ giải toán'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: operation,
                  decoration: const InputDecoration(labelText: 'Chức năng'),
                  items: const [
                    DropdownMenuItem(
                      value: 'solve',
                      child: Text('Giải phương trình'),
                    ),
                    DropdownMenuItem(
                      value: 'differentiate',
                      child: Text('Đạo hàm ký hiệu'),
                    ),
                    DropdownMenuItem(
                      value: 'integrate',
                      child: Text('Tích phân xác định'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setDialogState(() {
                      operation = value;
                      output = null;
                    });
                  },
                ),
                TextField(
                  controller: expressionController,
                  decoration: InputDecoration(
                    labelText: operation == 'solve'
                        ? 'Phương trình (ví dụ: x^2 = 4)'
                        : 'Biểu thức',
                  ),
                ),
                TextField(
                  controller: variableController,
                  decoration: const InputDecoration(labelText: 'Biến số'),
                ),
                if (operation == 'integrate') ...[
                  TextField(
                    controller: lowerController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Cận dưới'),
                  ),
                  TextField(
                    controller: upperController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Cận trên'),
                  ),
                ],
                if (output != null) ...[
                  const SizedBox(height: 16),
                  SelectableText(output!),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Đóng'),
            ),
            FilledButton(
              onPressed: () {
                try {
                  final expression = expressionController.text.trim();
                  final variable = variableController.text.trim();
                  if (expression.isEmpty || variable.isEmpty) {
                    throw const FormatException(
                      'Vui lòng nhập biểu thức và biến số',
                    );
                  }

                  final result = switch (operation) {
                    'solve' => _formatEquationSolutions(expression, variable),
                    'differentiate' =>
                      "f'($variable) = ${_engine.differentiate(expression, variable: variable)}",
                    'integrate' => _calculateIntegral(
                      expression,
                      variable,
                      lowerController.text,
                      upperController.text,
                    ),
                    _ => throw StateError('Unknown math tool'),
                  };
                  setDialogState(() => output = result);
                } catch (error) {
                  setDialogState(() => output = 'Lỗi: $error');
                }
              },
              child: const Text('Tính'),
            ),
          ],
        ),
      ),
    );

    expressionController.dispose();
    variableController.dispose();
    lowerController.dispose();
    upperController.dispose();
  }

  String _calculateIntegral(
    String expression,
    String variable,
    String lowerText,
    String upperText,
  ) {
    final lower = double.tryParse(lowerText);
    final upper = double.tryParse(upperText);
    if (lower == null || upper == null) {
      throw const FormatException('Cận tích phân phải là số');
    }

    final result = _engine.integrate(
      expression,
      lowerBound: lower,
      upperBound: upper,
      variable: variable,
    );
    return 'Giá trị gần đúng = ${_engine.formatResult(result)}';
  }

  String _formatEquationSolutions(String equation, String variable) {
    final roots = _engine.solveEquation(equation, variable: variable);
    final solutions = roots
        .map((root) => '$variable = ${_engine.formatResult(root)}')
        .join('\n');
    return 'Nghiệm gần đúng:\n$solutions';
  }

  Future<void> _clearHistory() async {
    await _historyStore.clear();
    setState(() => _history.clear());
  }

  Widget _button(
    String label, {
    VoidCallback? onPressed,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: ElevatedButton(
        onPressed: onPressed ?? () => _input(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: EdgeInsets.zero,
        ),
        child: FittedBox(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final buttonFont = screenWidth < 360 ? 16.0 : 21.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scientific Calculator'),
        actions: [
          TextButton(
            onPressed: () {
              setState(_engine.toggleAngleMode);
            },
            child: Text(_engine.isDegree ? 'DEG' : 'RAD'),
          ),
          IconButton(
            icon: const Icon(Icons.functions),
            tooltip: 'Công cụ giải toán',
            onPressed: _showMathTools,
          ),
          IconButton(
            icon: Icon(_showHistory ? Icons.calculate : Icons.history),
            onPressed: () {
              setState(() => _showHistory = !_showHistory);
            },
          ),
          if (_showHistory)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: _clearHistory,
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              alignment: Alignment.bottomRight,
              constraints: const BoxConstraints(minHeight: 130),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FittedBox(
                    child: Text(
                      _expression,
                      style: TextStyle(
                        fontSize: 22,
                        color: Colors.grey[400],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    child: Text(
                      _result,
                      style: const TextStyle(
                        fontSize: 46,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _showHistory ? _buildHistory() : _buildKeyboard(buttonFont),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistory() {
    if (_history.isEmpty) {
      return const Center(
        child: Text(
          'Chưa có lịch sử',
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: _history.length,
      itemBuilder: (context, index) {
        final record = _history[index];
        return Card(
          child: ListTile(
            title: Text(record),
            trailing: const Icon(Icons.north_west),
            onTap: () {
              final expression = record.split(' = ').first;
              setState(() {
                _expression = expression;
                _showHistory = false;
              });
            },
          ),
        );
      },
    );
  }

  Widget _buildKeyboard(double fontSize) {
    final keys = <String>[
      'sin(', 'cos(', 'tan(', 'C',
      'asin(', 'acos(', 'atan(', 'DEL',
      'ln(', 'log(', '√(', '^',
      '(', ')', 'π', '÷',
      '7', '8', '9', '×',
      '4', '5', '6', '−',
      '1', '2', '3', '+',
      '0', '.', 'e', '=',
      'x', '!', 'abs(',
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 1.35,
      ),
      itemCount: keys.length,
      itemBuilder: (context, index) {
        final label = keys[index];

        if (label == 'C') {
          return _button(label, onPressed: _clear, color: Colors.redAccent);
        }

        if (label == 'DEL') {
          return _button(label, onPressed: _delete, color: Colors.orangeAccent);
        }

        if (label == '=') {
          return _button(label, onPressed: _calculate, color: Colors.indigo);
        }

        return _button(label);
      },
    );
  }
}
