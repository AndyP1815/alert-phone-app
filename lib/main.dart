import 'package:material_ui/material_ui.dart';

import 'core/di/app_dependencies.dart';
import 'core/theme/dark_theme.dart';
import 'core/theme/light_theme.dart';
import 'features/api_demo/api_demo_page.dart';
import 'features/home/home_page.dart';

void main() {
  runApp(MyApp(dependencies: AppDependencies.create()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.dependencies});

  final AppDependencies? dependencies;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  late final AppDependencies _dependencies;
  late final bool _ownsDependencies;

  @override
  void initState() {
    super.initState();
    _dependencies = widget.dependencies ?? AppDependencies.create();
    _ownsDependencies = widget.dependencies == null;
  }

  @override
  void dispose() {
    if (_ownsDependencies) {
      _dependencies.dispose();
    }
    super.dispose();
  }

  void toggleTheme(Brightness currentBrightness) {
    setState(() {
      _themeMode = currentBrightness == Brightness.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  void _openApiDemo(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ApiDemoPage(
          postRepository: _dependencies.postRepository,
          userRepository: _dependencies.userRepository,
          authService: _dependencies.authService,
        ),
      ),
    );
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
            onOpenApiDemo: () => _openApiDemo(context),
          );
        },
      ),
    );
  }
}
