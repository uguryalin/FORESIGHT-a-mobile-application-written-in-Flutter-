import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/theme/app_theme.dart';
import 'theme_manager.dart';
import 'screens/login_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print('Firebase initialization failed (IGNORING FOR DEV): $e');
  }

  final themeManager = ThemeManager();
  await themeManager.loadTheme();

  runApp(
    ChangeNotifierProvider(
      create: (_) => themeManager,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeManager = Provider.of<ThemeManager>(context);

    final baseDarkTheme = AppThemes.darkTheme;
    final baseLightTheme = AppThemes.lightTheme;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ForeSight Weather',
      theme: baseLightTheme,
      darkTheme: baseDarkTheme,
      themeMode: themeManager.themeMode,
      home: const LoginScreen(),
    );
  }
}
