import 'package:material_ui/material_ui.dart';

import 'features/home/home_screen.dart';
import 'theme/app_theme.dart';

class MadrasatiApp extends StatefulWidget {
  const MadrasatiApp({super.key});

  @override
  State<MadrasatiApp> createState() => _MadrasatiAppState();
}

class _MadrasatiAppState extends State<MadrasatiApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مدرستي اليمنية',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: HomeScreen(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
