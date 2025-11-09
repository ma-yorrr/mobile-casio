import 'package:flutter/material.dart';

enum AppSkin { light, dark, colorful }

ThemeData appThemeForSkin(AppSkin skin) {
  switch (skin) {
    case AppSkin.dark:
      return ThemeData.dark().copyWith(
        primaryColor: Colors.tealAccent,
        colorScheme: ColorScheme.dark(primary: Colors.tealAccent),
        toggleableActiveColor: Colors.tealAccent,
      );
    case AppSkin.colorful:
      return ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.deepPurple,
        colorScheme:
            ColorScheme.fromSwatch(primarySwatch: Colors.deepPurple).copyWith(
          secondary: Colors.orangeAccent,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            primary: Colors.deepPurple,
            onPrimary: Colors.white,
          ),
        ),
      );
    case AppSkin.light:
    default:
      return ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blueGrey,
        colorScheme:
            ColorScheme.fromSwatch(primarySwatch: Colors.blueGrey).copyWith(
          secondary: Colors.cyan,
        ),
      );
  }
}