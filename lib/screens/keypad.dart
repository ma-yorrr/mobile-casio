import 'package:flutter/material.dart';
import 'package:mobile_casio/screens/calculator_screen.dart';

class Keypad extends StatelessWidget {
  final Function(String) onKey;
  final CalcMode mode;
  Keypad({required this.onKey, required this.mode});

  Widget _btn(String label, {double flex = 1}) {
    return Expanded(
      flex: (flex * 10).toInt(),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          onPressed: () => onKey(label),
          style: ElevatedButton.styleFrom(padding: EdgeInsets.all(16)),
          child: Text(label, style: TextStyle(fontSize: 18)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scientificRow = Column(
      children: [
        Row(children: [_btn('sin('), _btn('cos('), _btn('tan('), _btn('^')]),
        Row(children: [_btn('ln('), _btn('log('), _btn('√('), _btn('(')]),
      ],
    );

    final basic = Column(
      children: [
        Row(children: [_btn('7'), _btn('8'), _btn('9'), _btn('÷')]),
        Row(children: [_btn('4'), _btn('5'), _btn('6'), _btn('×')]),
        Row(children: [_btn('1'), _btn('2'), _btn('3'), _btn('-')]),
        Row(children: [_btn('0', flex: 2), _btn('.'), _btn('+')]),
        Row(children: [_btn('C'), _btn('=')]),
      ],
    );

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: mode == CalcMode.scientific
          ? Column(children: [scientificRow, SizedBox(height: 8), basic])
          : basic,
    );
  }
}