import 'package:material_ui/material_ui.dart';
import 'features/home/home_page.dart';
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

  void toggleTheme(Brightness currentBrightness) {
    setState(() {
      _themeMode = currentBrightness == Brightness.dark
          ? ThemeMode.light
          : ThemeMode.dark;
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

      home: Builder(
        builder: (context) {
          return HomePage(
            onToggleTheme: () => toggleTheme(Theme.of(context).brightness),
          );
        },
      ),
    );
  }
}
