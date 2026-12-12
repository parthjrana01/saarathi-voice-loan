import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/utils/wire_enum.dart';
import '../domain/activity.dart';

class ActivityRepositoryImpl implements ActivityRepository {
  ActivityRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<void> log(
    String appId,
    Actor actor,
    ActivityType type, {
    Map<String, dynamic>? payload,
  }) => _db.transaction(
    () => _db.touchAndLog(
      appId: appId,
      actor: actor.wire,
      type: type.wire,
      payload: payload,
    ),
  );

  @override
  Stream<List<ActivityEvent>> watch(String appId) =>
      (_db.select(_db.activityEvents)
            ..where((e) => e.applicationId.equals(appId))
            ..orderBy([
              (e) => OrderingTerm.desc(e.createdAt),
              (e) => OrderingTerm.desc(e.rowId),
            ]))
          .watch()
          .map(
            (rows) => rows
                .map(
                  (r) => ActivityEvent(
                    id: r.id,
                    applicationId: r.applicationId,
                    actor: byWire(Actor.values, r.actor),
                    type: byWire(ActivityType.values, r.type),
                    payload: r.payloadJson == null
                        ? const {}
                        : jsonDecode(r.payloadJson!) as Map<String, dynamic>,
                    createdAt: r.createdAt,
                  ),
                )
                .toList(),
          );
}
