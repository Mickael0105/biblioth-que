import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final dark = prefs.getBool('dark') ?? false;
  runApp(MyApp(initialTheme: dark ? ThemeMode.dark : ThemeMode.light));
}

class MyApp extends StatefulWidget {
  final ThemeMode initialTheme;
  const MyApp({super.key, required this.initialTheme});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ThemeMode mode;
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    mode = widget.initialTheme;
  }

  void _changeTheme(ThemeMode m) async {
    setState(() => mode = m);
    final p = await SharedPreferences.getInstance();
    await p.setBool('dark', m == ThemeMode.dark);
  }

  @override
  Widget build(BuildContext context) {
    // ── LIGHT theme uses Nunito (rounded, friendly) ──
    final lightText = GoogleFonts.nunitoTextTheme(ThemeData.light().textTheme);

    // ── DARK theme uses Poppins (sleek, geometric) ──
    final darkText = GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme);

    final lightScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6C5CE7),
      brightness: Brightness.light,
      primary: const Color(0xFF6C5CE7),
      secondary: const Color(0xFF00CEC9),
      tertiary: const Color(0xFFFD79A8),
      surface: const Color(0xFFF8F9FE),
    );

    final darkScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6C5CE7),
      brightness: Brightness.dark,
      primary: const Color(0xFFA29BFE),
      secondary: const Color(0xFF55EFC4),
      tertiary: const Color(0xFFFD79A8),
      surface: const Color(0xFF1A1A2E),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EssamApp — Bibliothèque',
      // ────────── LIGHT THEME ──────────
      theme: ThemeData(
        colorScheme: lightScheme,
        useMaterial3: true,
        textTheme: lightText,
        scaffoldBackgroundColor: const Color(0xFFF0EEFF),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: const Color(0xFF6C5CE7),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF6C5CE7), width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.nunito(
            color: const Color(0xFF2D3436),
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
          iconTheme: const IconThemeData(color: Color(0xFF2D3436)),
        ),
      ),
      // ────────── DARK THEME ──────────
      darkTheme: ThemeData(
        colorScheme: darkScheme,
        useMaterial3: true,
        textTheme: darkText,
        scaffoldBackgroundColor: const Color(0xFF0F0F23),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: const Color(0xFFA29BFE),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1A1A2E),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFA29BFE), width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF16213E),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
      ),
      themeMode: mode,
      navigatorKey: _navKey,
      home: LoginScreen(onLogin: (isAdmin) {
        _navKey.currentState?.pushReplacement(MaterialPageRoute(
            builder: (_) =>
                HomeScreen(onThemeChanged: _changeTheme, isAdmin: isAdmin)));
      }),
    );
  }
}
