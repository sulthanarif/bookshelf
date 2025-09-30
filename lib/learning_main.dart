import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/home_screen.dart';
import 'screens/concepts/dart_concepts_screen.dart';
import 'screens/concepts/widget_concepts_screen.dart';
import 'screens/concepts/layout_concepts_screen.dart';
import 'screens/concepts/forms_screen.dart';
import 'screens/concepts/state_management_screen.dart';
import 'screens/concepts/navigation_screen.dart';
import 'screens/concepts/http_screen.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Flutter Learning App',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
      routes: {
        '/dart-concepts': (context) => const DartConceptsScreen(),
        '/widget-concepts': (context) => const WidgetConceptsScreen(),
        '/layout-concepts': (context) => const LayoutConceptsScreen(),
        '/forms': (context) => const FormsScreen(),
        '/state-management': (context) => const StateManagementScreen(),
        '/navigation': (context) => const NavigationScreen(),
        '/http': (context) => const HttpScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}