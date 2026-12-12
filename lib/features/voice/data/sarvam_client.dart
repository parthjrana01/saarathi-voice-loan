import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/error/failure.dart';
import '../../journey/domain/entities/loan_config.dart';
import '../domain/voice.dart';

/// Sarvam speech-to-text (saaras:v4). Never sends `sample_rate`.
class SarvamClient implements SpeechToText {
  SarvamClient(this._keys, [http.Client? client]) : _http = client ?? http.Client();

  final SpeechKeyStore _keys;
  final http.Client _http;

  static final _url = Uri.parse('https://api.sarvam.ai/speech-to-text');
  static const _timeout = Duration(seconds: 20);

  @override
  Future<Result<SpeechResult>> understand(String wavPath, VoiceMode mode) async {
    final key = _keys.key;
    if (key == null || key.isEmpty) return const Err(MissingKeyFailure());
    try {
      final results = await Future.wait([
        _call(key, wavPath, 'transcribe'),
        _call(key, wavPath, mode == VoiceMode.translit ? 'translit' : 'translate'),
      ]);
      final transcript = '${results[0]['transcript'] ?? ''}'.trim();
      if (transcript.isEmpty) return const Err(NoSpeechFailure());
      return Ok(
        SpeechResult(
          transcript: transcript,
          translation: '${results[1]['transcript'] ?? ''}'.trim(),
          languageCode: results[0]['language_code'] as String?,
        ),
      );
    } on AppFailure catch (f) {
      return Err(f);
    }
  }

  @override
  Future<Result<void>> validate(String key) async {
    try {
      await _call(key.trim(), await _silence(), 'transcribe', retryOn429: false);
      return const Ok(null);
    } on AppFailure catch (f) {
      return Err(f);
    }
  }

  /// The bundled silent clip, copied once to a temp file for upload.
  Future<String> _silence() async {
    final file = File(p.join((await getTemporaryDirectory()).path, 'silence_1s.wav'));
    if (!await file.exists()) {
      final bytes = await rootBundle.load('assets/voice/silence_1s.wav');
      await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
    }
    return file.path;
  }

  /// One multipart request. Throws an [AppFailure] for every non-200.
  Future<Map<String, dynamic>> _call(
    String key,
    String wavPath,
    String mode, {
    bool retryOn429 = true,
  }) async {
    final request = http.MultipartRequest('POST', _url)
      ..headers['api-subscription-key'] = key
      ..fields['model'] = 'saaras:v4'
      ..fields['mode'] = mode
      ..fields['language_code'] = 'unknown'
      ..files.add(
        await http.MultipartFile.fromPath(
          'file',
          wavPath,
          contentType: MediaType('audio', 'wav'),
        ),
      );
    final http.Response res;
    try {
      res = await http.Response.fromStream(await _http.send(request).timeout(_timeout))
          .timeout(_timeout);
    } on TimeoutException {
      throw const NetworkFailure('Sarvam timed out');
    } on SocketException catch (e) {
      throw NetworkFailure(e.message);
    } on http.ClientException catch (e) {
      throw NetworkFailure(e.message);
    }
    switch (res.statusCode) {
      case 200:
        return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      case 401 || 403:
        throw const InvalidKeyFailure();
      case 429 when retryOn429:
        await Future<void>.delayed(const Duration(seconds: 2));
        return _call(key, wavPath, mode, retryOn429: false);
      case 429:
        throw const RateLimitedFailure();
      case 400 || 422:
        throw BadAudioFailure(utf8.decode(res.bodyBytes));
      default:
        throw NetworkFailure('HTTP ${res.statusCode}');
    }
  }
}
