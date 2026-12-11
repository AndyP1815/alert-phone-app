import 'package:flutter/material.dart';
import 'package:alertphone/pages/home_page.dart';
import 'core/theme/light_theme.dart';
import 'core/theme/dark_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'News App',

      theme: LightTheme.theme,
      darkTheme: DarkTheme.theme,
      themeMode: _themeMode,

      home: HomePage(
        onToggleTheme: toggleTheme,
      ),
    );
  }
}