import 'package:uuid/uuid.dart';

/// UTC epoch milliseconds, the only timestamp format stored in the database.
int nowMs() => DateTime.now().toUtc().millisecondsSinceEpoch;

DateTime fromMs(int ms) =>
    DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();

const _uuid = Uuid();

/// UUID v4, used for every row id.
String newId() => _uuid.v4();
