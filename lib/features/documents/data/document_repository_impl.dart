import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/db/app_database.dart';
import '../../../core/error/failure.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/wire_enum.dart';
import '../../activity/domain/activity.dart';
import '../domain/document.dart';

class DocumentRepositoryImpl implements DocumentRepository {
  DocumentRepositoryImpl(this._db);

  final AppDatabase _db;

  Document _toEntity(DocumentRow r) => Document(
    id: r.id,
    userId: r.userId,
    applicationId: r.applicationId,
    type: byWire(DocType.values, r.docType),
    filePath: r.filePath,
    status: byWire(DocStatus.values, r.status),
    uploadedAt: r.uploadedAt,
  );

  SimpleSelectStatement<$DocumentsTable, DocumentRow> _byApp(String appId) =>
      _db.select(_db.documents)..where((d) => d.applicationId.equals(appId));

  @override
  Stream<List<Document>> watchForApplication(String appId) =>
      _byApp(appId).watch().map((rows) => rows.map(_toEntity).toList());

  @override
  Future<List<Document>> getForApplication(String appId) async =>
      (await _byApp(appId).get()).map(_toEntity).toList();

  @override
  Future<Document?> latestPanForUser(String userId) async {
    final row = await (_db.select(_db.documents)
          ..where(
            (d) => d.userId.equals(userId) & d.docType.equals(DocType.pan.wire),
          )
          ..orderBy([(d) => OrderingTerm.desc(d.uploadedAt)])
          ..limit(1))
        .getSingleOrNull();
    if (row == null || !await File(row.filePath).exists()) return null;
    return _toEntity(row);
  }

  @override
  Future<Result<Document>> save(
    String userId,
    String appId,
    DocType type,
    String sourcePath,
  ) async {
    String? replaced;
    final result = await guardStorage(() async {
      final now = nowMs();
      final dir = Directory(
        p.join((await getApplicationDocumentsDirectory()).path, 'documents', userId),
      );
      await dir.create(recursive: true);
      final target = p.join(dir.path, '${type.wire}_$now.jpg');
      await File(sourcePath).copy(target);
      final id = newId();
      await _db.transaction(() async {
        final old = await (_byApp(appId)
              ..where((d) => d.docType.equals(type.wire)))
            .getSingleOrNull();
        if (old != null) {
          replaced = old.filePath;
          await (_db.delete(_db.documents)..where((d) => d.id.equals(old.id)))
              .go();
        }
        await _db.into(_db.documents).insert(
          DocumentsCompanion.insert(
            id: id,
            userId: userId,
            applicationId: appId,
            docType: type.wire,
            filePath: target,
            status: DocStatus.uploaded.wire,
            uploadedAt: now,
          ),
        );
        await _db.touchAndLog(
          appId: appId,
          actor: Actor.borrower.wire,
          type: ActivityType.documentUploaded.wire,
          payload: {'docType': type.wire},
        );
      });
      return Document(
        id: id,
        userId: userId,
        applicationId: appId,
        type: type,
        filePath: target,
        status: DocStatus.uploaded,
        uploadedAt: now,
      );
    });
    if (replaced != null && result.isOk) {
      final f = File(replaced!);
      if (await f.exists()) await f.delete();
    }
    return result;
  }
}
