import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/voice.dart';

class AudioFileStoreImpl implements AudioFileStore {
  @override
  Future<String> keep(String tempPath, String answerId) async {
    final dir = Directory(p.join((await getApplicationDocumentsDirectory()).path, 'audio'));
    await dir.create(recursive: true);
    // A new name per clip, so the previous clip of this answer can be deleted.
    final target = p.join(dir.path, '${answerId}_${DateTime.now().millisecondsSinceEpoch}.wav');
    try {
      await File(tempPath).rename(target);
    } on FileSystemException {
      await File(tempPath).copy(target);
      await File(tempPath).delete();
    }
    return target;
  }
}
