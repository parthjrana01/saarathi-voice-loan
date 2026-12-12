// Generates the guide's question audio with Sarvam text-to-speech (Bulbul).
//
//   dart run tool/generate_guide_audio.dart
//
// Writes assets/audio/<lang>/<questionId>.mp3 for every question in
// assets/config/education_loan.json, in English and Hindi. The key comes from
// the SARVAM_KEY environment variable or a git-ignored .env file at the
// project root; it is never printed or written anywhere. One speaker for both
// languages so the guide sounds the same in each.
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

const _endpoint = 'https://api.sarvam.ai/text-to-speech';
const _model = 'bulbul:v3';
const _speaker = 'shubh';

/// 1.0 is Sarvam's normal speed; a little slower is easier to follow.
const _pace = 0.85;
const _languages = {'en': 'en-IN', 'hi': 'hi-IN'};

Future<void> main() async {
  final key = Platform.environment['SARVAM_KEY'] ?? await _keyFromDotEnv();
  if (key == null || key.isEmpty) {
    stderr.writeln('Set SARVAM_KEY in the environment or in .env.');
    exit(64);
  }
  final config = jsonDecode(await File('assets/config/education_loan.json').readAsString())
      as Map<String, dynamic>;
  final questions = [
    for (final section in config['sections'] as List)
      ...((section as Map<String, dynamic>)['questions'] as List? ?? const []),
  ].cast<Map<String, dynamic>>();

  var failures = 0;
  for (final q in questions) {
    for (final MapEntry(key: lang, value: code) in _languages.entries) {
      final text = (q['label'] as Map<String, dynamic>)[lang] as String;
      final out = File('assets/audio/$lang/${q['id']}.mp3');
      try {
        await out.writeAsBytes(await _speak(key, text, code));
        stdout.writeln('ok   ${out.path}');
      } on Exception catch (e) {
        failures++;
        stderr.writeln('fail ${out.path}: $e');
      }
    }
  }
  exit(failures == 0 ? 0 : 1);
}

Future<String?> _keyFromDotEnv() async {
  final file = File('.env');
  if (!await file.exists()) return null;
  for (final line in await file.readAsLines()) {
    final match = RegExp(r'^\s*SARVAM_KEY\s*=\s*(.+?)\s*$').firstMatch(line);
    if (match != null) return match.group(1)!.replaceAll(RegExp('^["\']|["\']\$'), '');
  }
  return null;
}

Future<List<int>> _speak(String key, String text, String languageCode) async {
  final response = await http.post(
    Uri.parse(_endpoint),
    headers: {'api-subscription-key': key, 'Content-Type': 'application/json'},
    body: jsonEncode({
      'text': text,
      'language_code': languageCode,
      'speaker': _speaker,
      'model': _model,
      'pace': _pace,
      'output_audio_codec': 'mp3',
    }),
  );
  if (response.statusCode != 200) {
    throw HttpException('HTTP ${response.statusCode}: ${response.body}');
  }
  final audios = (jsonDecode(response.body) as Map<String, dynamic>)['audios'] as List;
  return base64Decode(audios.first as String);
}
