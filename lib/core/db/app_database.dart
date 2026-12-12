import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../utils/clock.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    AppSession,
    Applications,
    SectionStates,
    Answers,
    Documents,
    ActivityEvents,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'saarathi'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// Bumps `applications.last_activity_at` and writes one activity row.
  /// Call inside the same transaction as the change it describes.
  Future<void> touchAndLog({
    required String appId,
    required String actor,
    required String type,
    Map<String, dynamic>? payload,
  }) async {
    final now = nowMs();
    await (update(applications)..where((a) => a.id.equals(appId))).write(
      ApplicationsCompanion(lastActivityAt: Value(now)),
    );
    await into(activityEvents).insert(
      ActivityEventsCompanion.insert(
        id: newId(),
        applicationId: appId,
        actor: actor,
        type: type,
        payloadJson: Value(payload == null ? null : jsonEncode(payload)),
        createdAt: now,
      ),
    );
  }
}
