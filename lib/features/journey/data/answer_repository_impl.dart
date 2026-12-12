import 'dart:io';

import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/error/failure.dart';
import '../../../core/utils/clock.dart';
import '../../activity/domain/activity.dart';
import '../domain/entities/answer.dart';
import '../domain/repositories/answer_repository.dart';
import 'mappers.dart';

class AnswerRepositoryImpl implements AnswerRepository {
  AnswerRepositoryImpl(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$AnswersTable, AnswerRow> _byApp(String appId) =>
      _db.select(_db.answers)..where((a) => a.applicationId.equals(appId));

  Future<AnswerRow?> _find(String appId, String questionId) =>
      (_db.select(_db.answers)..where(
            (a) =>
                a.applicationId.equals(appId) & a.questionId.equals(questionId),
          ))
          .getSingleOrNull();

  @override
  Stream<List<Answer>> watchForApplication(String appId) => _byApp(
    appId,
  ).watch().map((rows) => rows.map((r) => r.toEntity()).toList());

  @override
  Future<List<Answer>> getForApplication(String appId) async =>
      (await _byApp(appId).get()).map((r) => r.toEntity()).toList();

  @override
  Future<Answer?> getById(String answerId) async =>
      (await (_db.select(_db.answers)..where((a) => a.id.equals(answerId)))
              .getSingleOrNull())
          ?.toEntity();

  @override
  Future<String> answerIdFor(String appId, String questionId) async =>
      (await _find(appId, questionId))?.id ?? newId();

  @override
  Future<Result<void>> saveTyped(
    String appId,
    String questionId,
    String value, {
    required String language,
  }) async {
    String? oldAudio;
    final result = await guardStorage(
      () => _db.transaction(() async {
        final existing = await _find(appId, questionId);
        oldAudio = existing?.audioPath;
        final fields = AnswersCompanion(
          inputMode: Value(InputMode.typed.wire),
          value: Value(value),
          // transcript / translation (and the language they were spoken in)
          // are kept: an edited spoken answer still records what was said.
          answerLanguage: Value(
            (existing?.transcript ?? '').isNotEmpty ? existing!.answerLanguage : language,
          ),
          audioPath: const Value(null),
          processingStatus: Value(ProcessingStatus.done.wire),
          errorMessage: const Value(null),
          verifiedValue: const Value(null),
          verifiedBy: const Value(null),
          verifiedAt: const Value(null),
          updatedAt: Value(nowMs()),
        );
        if (existing == null) {
          await _db.into(_db.answers).insert(
            fields.copyWith(
              id: Value(newId()),
              applicationId: Value(appId),
              questionId: Value(questionId),
            ),
          );
        } else {
          await (_db.update(_db.answers)..where((a) => a.id.equals(existing.id)))
              .write(fields);
        }
        await _db.touchAndLog(
          appId: appId,
          actor: Actor.borrower.wire,
          type: ActivityType.answerSaved.wire,
          payload: {'questionId': questionId, 'mode': InputMode.typed.wire},
        );
      }),
    );
    await _deleteFile(oldAudio);
    return result;
  }

  @override
  Future<Result<void>> delete(String appId, String questionId) async {
    String? oldAudio;
    final result = await guardStorage(
      () => _db.transaction(() async {
        final existing = await _find(appId, questionId);
        if (existing == null) return;
        oldAudio = existing.audioPath;
        await (_db.delete(_db.answers)..where((a) => a.id.equals(existing.id)))
            .go();
        await _db.touchAndLog(
          appId: appId,
          actor: Actor.borrower.wire,
          type: ActivityType.answerSaved.wire,
          payload: {'questionId': questionId, 'cleared': true},
        );
      }),
    );
    await _deleteFile(oldAudio);
    return result;
  }

  @override
  Future<Result<void>> startVoice(
    String answerId,
    String appId,
    String questionId,
    String audioPath,
  ) async {
    String? oldAudio;
    final result = await guardStorage(
      () => _db.transaction(() async {
        final existing = await _find(appId, questionId);
        oldAudio = existing?.audioPath;
        final fields = AnswersCompanion(
          inputMode: Value(InputMode.voice.wire),
          value: const Value(null),
          transcript: const Value(null),
          translation: const Value(null),
          answerLanguage: const Value(null),
          audioPath: Value(audioPath),
          processingStatus: Value(ProcessingStatus.uploading.wire),
          errorMessage: const Value(null),
          verifiedValue: const Value(null),
          verifiedBy: const Value(null),
          verifiedAt: const Value(null),
          updatedAt: Value(nowMs()),
        );
        if (existing == null) {
          await _db.into(_db.answers).insert(
            fields.copyWith(
              id: Value(answerId),
              applicationId: Value(appId),
              questionId: Value(questionId),
            ),
          );
        } else {
          await (_db.update(_db.answers)..where((a) => a.id.equals(existing.id)))
              .write(fields);
        }
        await _touch(appId);
      }),
    );
    if (oldAudio != audioPath) await _deleteFile(oldAudio);
    return result;
  }

  @override
  Future<Result<void>> updateVoice(String answerId, VoicePatch patch) =>
      guardStorage(
        () => _db.transaction(() async {
          final row = await (_db.select(_db.answers)
                ..where((a) => a.id.equals(answerId)))
              .getSingleOrNull();
          // The borrower may have typed over the voice answer meanwhile.
          if (row == null || row.inputMode != InputMode.voice.wire) return;
          final done = patch.status == ProcessingStatus.done;
          await (_db.update(_db.answers)..where((a) => a.id.equals(answerId)))
              .write(
                AnswersCompanion(
                  processingStatus: Value(patch.status.wire),
                  transcript: done ? Value(patch.transcript) : const Value.absent(),
                  translation: done ? Value(patch.translation) : const Value.absent(),
                  answerLanguage: done
                      ? Value(patch.answerLanguage)
                      : const Value.absent(),
                  errorMessage: Value(patch.errorMessage),
                  updatedAt: Value(nowMs()),
                ),
              );
          if (done) {
            await _db.touchAndLog(
              appId: row.applicationId,
              actor: Actor.borrower.wire,
              type: ActivityType.answerSaved.wire,
              payload: {'questionId': row.questionId, 'mode': InputMode.voice.wire},
            );
          } else {
            await _touch(row.applicationId);
          }
        }),
      );

  @override
  Future<Result<void>> setVerified(
    String answerId,
    String value,
    String verifier,
  ) => guardStorage(
    () => _db.transaction(() async {
      final row = await (_db.select(_db.answers)
            ..where((a) => a.id.equals(answerId)))
          .getSingle();
      await (_db.update(_db.answers)..where((a) => a.id.equals(answerId))).write(
        AnswersCompanion(
          verifiedValue: Value(value.trim()),
          verifiedBy: Value(verifier),
          verifiedAt: Value(nowMs()),
        ),
      );
      await _db.touchAndLog(
        appId: row.applicationId,
        actor: Actor.verifier.wire,
        type: ActivityType.answerVerified.wire,
        payload: {'questionId': row.questionId},
      );
    }),
  );

  Future<void> _touch(String appId) =>
      (_db.update(_db.applications)..where((a) => a.id.equals(appId))).write(
        ApplicationsCompanion(lastActivityAt: Value(nowMs())),
      );

  Future<void> _deleteFile(String? path) async {
    if (path == null) return;
    final f = File(path);
    if (await f.exists()) await f.delete();
  }
}
