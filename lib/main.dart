import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'src/providers.dart';
import 'models/book.dart';
import 'pages/splash_screen.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/modern_home_page.dart';
import 'pages/modern_book_detail_page.dart';
import 'pages/history_page.dart';
import 'pages/checkout_page.dart';
import 'pages/my_addresses_page.dart';
import 'services/storage_service.dart';
import 'services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize storage service
  await StorageService.instance.init();

  // Initialize database
  await DatabaseService.instance.database;

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider);

    // Load saved theme from storage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final storage = StorageService.instance;
      final savedDarkMode = storage.getDarkMode();
      if (savedDarkMode != isDark) {
        ref.read(themeProvider.notifier).state = savedDarkMode;
      }
    });

    return MaterialApp(
      title: 'BookShelf App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFF6366F1),
          brightness: Brightness.light,
          primary: Color(0xFF6366F1),
          secondary: Color(0xFFEC4899),
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.white,
        ),
        appBarTheme: AppBarTheme(
          elevation: 0,
          centerTitle: false,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.black87,
        ),
        scaffoldBackgroundColor: Color(0xFFF8FAFC),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFF6366F1),
          brightness: Brightness.dark,
          primary: Color(0xFF818CF8),
          secondary: Color(0xFFF472B6),
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Color(0xFF1E293B),
        ),
        appBarTheme: AppBarTheme(
          elevation: 0,
          centerTitle: false,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
        ),
        scaffoldBackgroundColor: Color(0xFF0F172A),
      ),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const ModernHomePage(),
        '/checkout': (context) => const CheckoutPage(),
        '/history': (context) => const HistoryPage(),
        '/addresses': (context) => const MyAddressesPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/book-detail') {
          final book = settings.arguments as Book;
          return MaterialPageRoute(
            builder: (context) => ModernBookDetailPage(book: book),
          );
        }
        return null;
      },
    );
  }
}
