import 'package:ai_translate_app/model/translation_modeld.dart';
import 'package:ai_translate_app/service/db_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class LikedScreen extends StatefulWidget {
  static const routeName = '/liked';
  const LikedScreen({super.key});

  @override
  State<LikedScreen> createState() => _LikedScreenState();
}

class _LikedScreenState extends State<LikedScreen> {
  late Future<List<TranslationModel>> _future;
  final _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _reload();
    _tts.setSpeechRate(0.5);
  }

  void _reload() {
    _future = DBService.getLiked();
    setState(() {});
  }

  Future<void> _unlike(TranslationModel m) async {
    await DBService.setLike(m.id!, false);
    _reload();
  }

  Future<void> _speak(String text) async {
    await _tts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Liked')),
      body: FutureBuilder<List<TranslationModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(child: Text('No liked translations yet'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final m = items[i];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${m.fromLang} → ${m.toLang}',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      SelectableText(m.translatedText,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Speak',
                            onPressed: () => _speak(m.translatedText),
                            icon: const Icon(Icons.volume_up),
                          ),
                          IconButton(
                            tooltip: 'Remove from Liked',
                            onPressed: () => _unlike(m),
                            icon: const Icon(Icons.favorite),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
