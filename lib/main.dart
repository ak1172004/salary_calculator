import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final initialDark = prefs.getBool('mozdyar_dark_mode') ?? true;
  runApp(MozdYarApp(initialDark: initialDark));
}

class MozdYarApp extends StatefulWidget {
  final bool initialDark;
  const MozdYarApp({super.key, required this.initialDark});

  @override
  State<MozdYarApp> createState() => _MozdYarAppState();
}

class _MozdYarAppState extends State<MozdYarApp> {
  late bool _dark;

  @override
  void initState() {
    super.initState();
    _dark = widget.initialDark;
  }

  Future<void> _toggleTheme() async {
    final next = !_dark;
    setState(() => _dark = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('mozdyar_dark_mode', next);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مزد یار',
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
      home: HomeShell(onToggleTheme: _toggleTheme),
    );
  }
}
