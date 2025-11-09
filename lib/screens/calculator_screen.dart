import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:mobile_casio/widgets/keypad.dart';
import 'package:mobile_casio/theme.dart';

enum CalcMode { basic, scientific, casio }

class CalculatorScreen extends StatefulWidget {
  final AppSkin currentSkin;
  final ValueChanged<AppSkin> onSkinChanged;
  CalculatorScreen({required this.currentSkin, required this.onSkinChanged});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  CalcMode _mode = CalcMode.basic;
  String _expr = '';
  String _output = '0';
  String _graphExpr = 'sin(x)';

  void _onKey(String v) {
    setState(() {
      if (v == 'C') {
        _expr = '';
        _output = '0';
      } else if (v == '=') {
        _evaluate();
      } else {
        _expr += v;
      }
    });
  }

  void _evaluate() {
    try {
      final expString = _expr
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('^', '^');

      Parser p = Parser();
      Expression exp = p.parse(expString);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      _output = eval.toString();
    } catch (e) {
      _output = 'Error';
    }
  }

  void _setMode(CalcMode m) => setState(() => _mode = m);

  Widget _buildDisplay(BuildContext ctx) {
    final theme = Theme.of(ctx);
    return Container(
      color: theme.colorScheme.primary.withOpacity(0.03),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Text(
              _expr.isEmpty ? '0' : _expr,
              style: theme.textTheme.bodyText1?.copyWith(fontSize: 22),
            ),
          ),
          SizedBox(height: 8),
          Text(
            _output,
            style:
                theme.textTheme.headline4?.copyWith(fontWeight: FontWeight.bold),
          )
        ],
      ),
    );
  }

  Widget _buildModeTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          ChoiceChip(
            label: Text('Basic'),
            selected: _mode == CalcMode.basic,
            onSelected: (_) => _setMode(CalcMode.basic),
          ),
          ChoiceChip(
            label: Text('Scientific'),
            selected: _mode == CalcMode.scientific,
            onSelected: (_) => _setMode(CalcMode.scientific),
          ),
          ChoiceChip(
            label: Text('Casio Mode'),
            selected: _mode == CalcMode.casio,
            onSelected: (_) => _setMode(CalcMode.casio),
          ),
        ],
      ),
    );
  }

  Widget _buildCasioPane() {
    final modules = [
      'Fractions & Complex',
      'Matrices',
      'Statistics',
      'Graphing',
      'Base-n & Programming',
      'Equation Solver',
      'Financial',
    ];

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: modules
                .map((m) => ElevatedButton(
                    onPressed: () {
                      if (m == 'Graphing') {
                        _showGraphExample();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text('Module "$m" coming soon — add it here.')),
                        );
                      }
                    },
                    child: Text(m)))
                .toList(),
          ),
        ],
      ),
    );
  }

  void _showGraphExample() {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) {
          final controller = TextEditingController(text: _graphExpr);
          return FractionallySizedBox(
            heightFactor: 0.85,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Text('Graph: y = $_graphExpr',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 12),
                  Expanded(child: _GraphView(expression: _graphExpr)),
                  TextField(
                    decoration: InputDecoration(
                        labelText: 'Expression in x (e.g. sin(x), x^2-3)'),
                    onChanged: (s) => _graphExpr = s,
                    onSubmitted: (_) => setState(() {}),
                    controller: controller,
                  ),
                  SizedBox(height: 8),
                  ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('Close'))
                ],
              ),
            ),
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    final skin = widget.currentSkin;
    return Scaffold(
      appBar: AppBar(
        title: Text('mobile-casio'),
        actions: [
          PopupMenuButton<AppSkin>(
            onSelected: widget.onSkinChanged,
            itemBuilder: (_) => [
              PopupMenuItem(value: AppSkin.light, child: Text('Light')),
              PopupMenuItem(value: AppSkin.dark, child: Text('Dark')),
              PopupMenuItem(value: AppSkin.colorful, child: Text('Colorful')),
            ],
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildModeTabs(),
            SizedBox(height: 8),
            _buildDisplay(context),
            if (_mode == CalcMode.casio)
              Padding(padding: EdgeInsets.all(12), child: _buildCasioPane()),
            Expanded(
              child: Keypad(
                mode: _mode,
                onKey: _onKey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GraphView extends StatefulWidget {
  final String expression;
  _GraphView({required this.expression});
  @override
  State<_GraphView> createState() => _GraphViewState();
}

class _GraphViewState extends State<_GraphView> {
  List<FlSpot> _points = [];

  @override
  void initState() {
    super.initState();
    _recalc();
  }

  void _recalc() {
    final points = <FlSpot>[];
    try {
      final parser = Parser();
      final exp = parser.parse(widget.expression);
      final cm = ContextModel();
      for (double x = -10; x <= 10; x += 0.25) {
        cm.bindVariable(Variable('x'), Number(x));
        final y = exp.evaluate(EvaluationType.REAL, cm);
        if (y.isFinite) points.add(FlSpot(x, y.toDouble()));
      }
    } catch (e) {
      // parse errors ignored (show empty)
    }
    setState(() => _points = points);
  }

  @override
  void didUpdateWidget(covariant _GraphView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expression != widget.expression) _recalc();
  }

  @override
  Widget build(BuildContext context) {
    if (_points.isEmpty) {
      return Center(child: Text('No data to plot or parse error'));
    }
    final minX = _points.first.x;
    final maxX = _points.last.x;
    double minY = _points.map((p) => p.y).reduce((a, b) => a < b ? a : b);
    double maxY = _points.map((p) => p.y).reduce((a, b) => a > b ? a : b);
    if (minY == maxY) {
      minY -= 1;
      maxY += 1;
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: LineChart(LineChartData(
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
              spots: _points,
              isCurved: true,
              color: Theme.of(context).colorScheme.secondary),
        ],
        gridData: FlGridData(show: true),
        borderData: FlBorderData(show: true),
      )),
    );
  }
}