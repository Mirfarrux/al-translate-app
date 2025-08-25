import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  final String apiKey;
  GeminiService({required this.apiKey});

  Future<String> translateText({
    required String text,
    required String fromLang,
    required String toLang,
  }) async {
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey',
    );

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {
              'text':
                  'You are a professional translator. Translate the following text from "$fromLang" to "$toLang". Keep meaning, tone and formatting. Only return the translation, no extra commentary.\n\nTEXT:\n$text',
            },
          ],
        },
      ],
    });

    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final candidates = data['candidates'] as List<dynamic>?;
      if (candidates != null && candidates.isNotEmpty) {
        final content = candidates.first['content'];
        final parts = content['parts'] as List<dynamic>;
        return (parts.first['text'] as String).trim();
      }
      throw Exception('No translation returned');
    } else {
      throw Exception('Gemini error: ${res.statusCode} ${res.body}');
    }
  }
}
