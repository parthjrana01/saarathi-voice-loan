import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/voice.dart';

/// Held in memory. Written to the Android Keystore-backed secure storage only
/// when the borrower turns on "Remember on this device".
class SarvamKeyStore implements SpeechKeyStore {
  SarvamKeyStore(this._secure);

  static const _storageKey = 'sarvam_api_key';

  final FlutterSecureStorage _secure;
  String? _key;
  bool _remembered = false;

  @override
  String? get key => _key;

  @override
  bool get hasKey => (_key ?? '').isNotEmpty;

  @override
  bool get remembered => _remembered;

  @override
  Future<void> restore() async {
    try {
      final stored = await _secure.read(key: _storageKey);
      if ((stored ?? '').isEmpty) return;
      _key = stored;
      _remembered = true;
    } on Exception {
      // Unreadable storage (e.g. restored backup): start without a key.
      await _secure.delete(key: _storageKey);
    }
  }

  @override
  Future<void> set(String key, {required bool remember}) async {
    _key = key.trim();
    _remembered = remember;
    if (remember) {
      await _secure.write(key: _storageKey, value: _key);
    } else {
      await _secure.delete(key: _storageKey);
    }
  }

  @override
  Future<void> clear() async {
    _key = null;
    _remembered = false;
    await _secure.delete(key: _storageKey);
  }
}
