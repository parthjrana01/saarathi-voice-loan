import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/error/failure.dart';
import '../../../core/utils/clock.dart';
import '../../activity/domain/activity.dart';
import '../domain/entities/application.dart';
import '../domain/repositories/application_repository.dart';
import 'mappers.dart';

class ApplicationRepositoryImpl implements ApplicationRepository {
  ApplicationRepositoryImpl(this._db);

  final AppDatabase _db;

  static final _activeWire = AppStatus.active.map((s) => s.wire).toList();

  SimpleSelectStatement<$ApplicationsTable, ApplicationRow> _newestFor(
    String userId,
  ) => _db.select(_db.applications)
    ..where((a) => a.userId.equals(userId))
    ..orderBy([(a) => OrderingTerm.desc(a.createdAt)])
    ..limit(1);

  @override
  Stream<Application?> watchActive(String userId) =>
      (_newestFor(userId)..where((a) => a.status.isIn(_activeWire)))
          .watchSingleOrNull()
          .map((r) => r?.toEntity());

  @override
  Stream<Application?> watchLatest(String userId) =>
      _newestFor(userId).watchSingleOrNull().map((r) => r?.toEntity());

  @override
  Stream<List<Application>> watchAllForUser(String userId) =>
      (_db.select(_db.applications)
            ..where((a) => a.userId.equals(userId))
            ..orderBy([(a) => OrderingTerm.desc(a.createdAt)]))
          .watch()
          .map((rows) => rows.map((r) => r.toEntity()).toList());

  @override
  Stream<Application?> watch(String appId) =>
      (_db.select(_db.applications)..where((a) => a.id.equals(appId)))
          .watchSingleOrNull()
          .map((r) => r?.toEntity());

  @override
  Stream<List<Application>> watchByStatus(AppStatus status) =>
      (_db.select(_db.applications)
            ..where((a) => a.status.equals(status.wire))
            ..orderBy([(a) => OrderingTerm.asc(a.lastActivityAt)]))
          .watch()
          .map((rows) => rows.map((r) => r.toEntity()).toList());

  @override
  Future<Application?> get(String appId) async =>
      (await (_db.select(_db.applications)..where((a) => a.id.equals(appId)))
              .getSingleOrNull())
          ?.toEntity();

  @override
  Future<Result<Application>> create(
    String userId,
    String loanType,
    List<String> sectionIds,
  ) => guardStorage(
    () => _db.transaction(() async {
      final count = await _db.applications.count().getSingle();
      final now = nowMs();
      final id = newId();
      await _db.into(_db.applications).insert(
        ApplicationsCompanion.insert(
          id: id,
          userId: userId,
          loanType: loanType,
          displayNo: 'SA-${1042 + count}',
          status: AppStatus.draft.wire,
          currentSectionId: Value(sectionIds.first),
          createdAt: now,
          lastActivityAt: now,
        ),
      );
      for (var i = 0; i < sectionIds.length; i++) {
        await _db.into(_db.sectionStates).insert(
          SectionStatesCompanion.insert(
            applicationId: id,
            sectionId: sectionIds[i],
            status: (i == 0 ? SectionStatus.inProgress : SectionStatus.locked).wire,
            updatedAt: now,
          ),
        );
      }
      await _db.touchAndLog(
        appId: id,
        actor: Actor.borrower.wire,
        type: ActivityType.appCreated.wire,
      );
      return (await get(id))!;
    }),
  );

  @override
  Future<Result<void>> setStatus(
    String appId,
    AppStatus to, {
    required Actor actor,
    required ActivityType event,
    String? reason,
    Map<String, dynamic>? payload,
    List<SectionChange> sectionChanges = const [],
  }) => guardStorage(
    () => _db.transaction(() async {
      await (_db.update(_db.applications)..where((a) => a.id.equals(appId)))
          .write(
            ApplicationsCompanion(
              status: Value(to.wire),
              submittedAt: to == AppStatus.submitted
                  ? Value(nowMs())
                  : const Value.absent(),
              decisionReason: reason == null
                  ? const Value.absent()
                  : Value(reason.trim()),
            ),
          );
      await _writeSections(appId, sectionChanges);
      await _db.touchAndLog(
        appId: appId,
        actor: actor.wire,
        type: event.wire,
        payload: payload,
      );
    }),
  );

  @override
  Stream<List<SectionState>> watchSections(String appId) =>
      (_db.select(_db.sectionStates)
            ..where((s) => s.applicationId.equals(appId)))
          .watch()
          .map((rows) => rows.map((r) => r.toEntity()).toList());

  @override
  Future<List<SectionState>> getSections(String appId) async =>
      (await (_db.select(_db.sectionStates)
                ..where((s) => s.applicationId.equals(appId)))
              .get())
          .map((r) => r.toEntity())
          .toList();

  @override
  Future<Result<void>> updateSections(
    String appId,
    List<SectionChange> changes, {
    required Actor actor,
    ActivityType? event,
    Map<String, dynamic>? payload,
    String? currentSectionId,
  }) => guardStorage(
    () => _db.transaction(() async {
      await _writeSections(appId, changes);
      await (_db.update(_db.applications)..where((a) => a.id.equals(appId)))
          .write(
            ApplicationsCompanion(
              currentSectionId: Value(currentSectionId),
              lastActivityAt: Value(nowMs()),
            ),
          );
      if (event != null) {
        await _db.touchAndLog(
          appId: appId,
          actor: actor.wire,
          type: event.wire,
          payload: payload,
        );
      }
    }),
  );

  Future<void> _writeSections(String appId, List<SectionChange> changes) async {
    final now = nowMs();
    for (final c in changes) {
      await (_db.update(_db.sectionStates)..where(
            (s) => s.applicationId.equals(appId) & s.sectionId.equals(c.sectionId),
          ))
          .write(
            SectionStatesCompanion(
              status: Value(c.status.wire),
              evaluatorMessage: Value(
                c.status == SectionStatus.sentBack ? c.message : null,
              ),
              updatedAt: Value(now),
            ),
          );
    }
  }
}
