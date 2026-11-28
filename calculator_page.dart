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
          return _button(
            label,
            onPressed: _calculate,
            color: Colors.indigo,
          );
        }

        return _button(label);
      },
    );
  }
}