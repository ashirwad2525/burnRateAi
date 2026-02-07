import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/splash_page.dart';

void main() {
  runApp(const BurnRateApp());
}

class BurnRateApp extends StatefulWidget {
  const BurnRateApp({super.key});

  static _BurnRateAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_BurnRateAppState>()!;

  @override
  State<BurnRateApp> createState() => _BurnRateAppState();
}

class _BurnRateAppState extends State<BurnRateApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void toggleTheme() {
    setState(() {
      _themeMode =
      _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  ThemeMode get themeMode => _themeMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BurnRate AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: const SplashPage(),
    );
  }
}
