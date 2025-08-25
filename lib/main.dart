import 'package:ai_translate_app/screen/history_screen.dart';
import 'package:ai_translate_app/screen/home_screen.dart';
import 'package:ai_translate_app/screen/liked_screen.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TranslateApp());
}

class TranslateApp extends StatelessWidget {
  const TranslateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Translate (Gemini)',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      routes: {
        '/': (_) => const HomeScreen(),
        HistoryScreen.routeName: (_) => const HistoryScreen(),
        LikedScreen.routeName: (_) => const LikedScreen(),
      },
    );
  }
}
