import 'package:ai_translate_app/model/translation_modeld.dart';
import 'package:ai_translate_app/service/db_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

class HistoryScreen extends StatefulWidget {
  static const routeName = '/history';
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<TranslationModel>> _future;
  final _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _reload();
    _tts.setSpeechRate(0.5);
  }

  void _reload() {
    _future = DBService.getAll();
    setState(() {});
  }

  Future<void> _toggleLike(TranslationModel m) async {
    await DBService.setLike(m.id!, !m.isLiked);
    _reload();
  }

  Future<void> _speak(String text) async {
    await _tts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            tooltip: 'Clear All',
            icon: const Icon(Icons.delete_sweep),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Clear history?'),
                  content: const Text(
                    'This will remove all saved translations.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('No'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Yes'),
                    ),
                  ],
                ),
              );
              if (ok == true) {
                await DBService.deleteAll();
                _reload();
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<List<TranslationModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(child: Text('No history yet'));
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
                      Text(
                        '${m.fromLang} → ${m.toLang}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Source:',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      SelectableText(m.inputText),
                      const SizedBox(height: 6),
                      Text(
                        'Translation:',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      SelectableText(
                        m.translatedText,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Speak',
                            onPressed: () => _speak(m.translatedText),
                            icon: const Icon(Icons.volume_up),
                          ),
                          IconButton(
                            tooltip: m.isLiked ? 'Unlike' : 'Like',
                            onPressed: () => _toggleLike(m),
                            icon: Icon(
                              m.isLiked
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Copy',
                            icon: const Icon(Icons.copy),
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: m.translatedText),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Copied')),
                              );
                            },
                          ),
                        ],
                      ),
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
