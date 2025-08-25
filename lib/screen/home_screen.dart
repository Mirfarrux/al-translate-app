import 'package:ai_translate_app/model/translation_modeld.dart';
import 'package:ai_translate_app/service/db_service.dart';
import 'package:ai_translate_app/service/gemini_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'history_screen.dart';
import 'liked_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _inputController = TextEditingController();
  final _fromLangController = TextEditingController(text: 'English');
  final _toLangController = TextEditingController(text: 'Uzbek');
  final _tts = FlutterTts();

  String translatedText = '';
  bool _loading = false;

  late final GeminiService _gemini;

  @override
  void initState() {
    super.initState();
    _gemini = GeminiService(
      apiKey: "AIzaSyDhQp_Rh6qadDHG1qsrPPWpCDJD3z8sYXA",
    ); // <-- Set API key
    _tts.setSpeechRate(0.5);
  }

  Future<void> _translate() async {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    setState(() => _loading = true);
    try {
      final result = await _gemini.translateText(
        text: text,
        fromLang: _fromLangController.text.trim(),
        toLang: _toLangController.text.trim(),
      );
      setState(() => translatedText = result);

      await DBService.insert(
        TranslationModel(
          fromLang: _fromLangController.text.trim(),
          toLang: _toLangController.text.trim(),
          inputText: text,
          translatedText: result,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Translate error: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _speak() async {
    if (translatedText.isEmpty) return;
    await _tts.speak(translatedText);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Translate App'),
        actions: [
          IconButton(
            tooltip: 'History',
            icon: const Icon(Icons.history),
            onPressed: () =>
                Navigator.pushNamed(context, HistoryScreen.routeName),
          ),
          IconButton(
            tooltip: 'Liked',
            icon: const Icon(Icons.favorite),
            onPressed: () =>
                Navigator.pushNamed(context, LikedScreen.routeName),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _fromLangController,
                    decoration: const InputDecoration(
                      labelText: 'From Language',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _toLangController,
                    decoration: const InputDecoration(
                      labelText: 'To Language',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _inputController,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Enter text',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _loading ? null : _translate,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.translate),
              label: const Text('Translate'),
            ),
            const SizedBox(height: 18),
            if (translatedText.isNotEmpty)
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Colors.black12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Result',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        translatedText,
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Speak',
                            icon: const Icon(Icons.volume_up),
                            onPressed: _speak,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
