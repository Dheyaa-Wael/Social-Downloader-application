import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  // Run with: flutter run --dart-define=GEMINI_API_KEY=your_key
  static const _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const _model = 'gemini-3.8-flash';

  static String? videoId(String input) {
    final match = RegExp(
      r'(?:youtube\.com/(?:watch\?(?:.*&)?v=|shorts/|live/|embed/)|youtu\.be/)([\w-]{11})',
    ).firstMatch(input.trim());
    return match?.group(1);
  }

  static Future<String> ask(String url, String prompt) async {
    if (_apiKey.isEmpty) throw Exception('The Gemini API key is missing.');

    final response = await http
        .post(
          Uri.parse(
              'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent'),
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': _apiKey,
          },
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {
                    'file_data': {
                      'file_uri':
                          'https://www.youtube.com/watch?v=${videoId(url)}'
                    }
                  },
                  {'text': prompt},
                ]
              }
            ]
          }),
        )
        .timeout(const Duration(minutes: 5));

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode != 200) {
      throw Exception(data['error']?['message'] ?? 'Request failed.');
    }

    final candidate = (data['candidates'] as List?)?.firstOrNull;
    final parts = candidate?['content']?['parts'] as List? ?? [];
    final text = parts
        .where((p) => p['thought'] != true)
        .map((p) => p['text'] ?? '')
        .join();

    if (text.isEmpty) throw Exception('Gemini returned no text for this video.');
    if (candidate['finishReason'] == 'MAX_TOKENS') {
      return '$text\n\n[The result was cut off because it is too long.]';
    }
    return text;
  }
}
