import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SalaryCalculatorApp());
}

class SalaryCalculatorApp extends StatefulWidget {
  const SalaryCalculatorApp({super.key});

  @override
  State<SalaryCalculatorApp> createState() => _SalaryCalculatorAppState();
}

class _SalaryCalculatorAppState extends State<SalaryCalculatorApp> {
  bool _dark = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Salary Calculator',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: HomeShell(onToggleTheme: () => setState(() => _dark = !_dark)),
    );
  }
}
