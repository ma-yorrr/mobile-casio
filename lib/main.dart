import 'package:flutter/material.dart';
import 'package:mobile_casio/screens/calculator_screen.dart';
import 'package:mobile_casio/theme.dart';

void main() {
  runApp(CasioCalcApp());
}

class CasioCalcApp extends StatefulWidget {
  @override
  State<CasioCalcApp> createState() => _CasioCalcAppState();
}

class _CasioCalcAppState extends State<CasioCalcApp> {
  AppSkin _skin = AppSkin.colorful;

  void _setSkin(AppSkin s) => setState(() => _skin = s);

  @override
  Widget build(BuildContext context) {
    final theme = appThemeForSkin(_skin);
    return MaterialApp(
      title: 'mobile-casio',
      theme: theme,
      home: CalculatorScreen(currentSkin: _skin, onSkinChanged: _setSkin),
      debugShowCheckedModeBanner: false,
    );
  }
}