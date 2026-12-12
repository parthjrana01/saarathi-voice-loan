import '../../../activity/domain/activity.dart';
import '../entities/application.dart';
import '../entities/loan_config.dart';
import '../repositories/application_repository.dart';
import 'journey_snapshot.dart';
import 'section_rules.dart';

/// After any borrower write in a draft: marks filled sections `complete`,
/// unlocks the next one, and turns a section back to `in_progress` if a
/// required answer was cleared. Never re-locks later sections.
class SyncSectionProgress {
  SyncSectionProgress(this._config, this._journey, this._apps);

  final LoanConfig _config;
  final WatchJourney _journey;
  final ApplicationRepository _apps;

  Future<void> call(String appId) async {
    final j = await _journey.once(appId);
    if (j == null || j.app.status != AppStatus.draft) return;

    final changes = <SectionChange>[];
    final completed = <String>[];
    String? current;
    var previousDone = true;
    for (final s in _config.sections) {
      final now = j.statusOf(s.id);
      final SectionStatus target;
      if (s.kind == SectionKind.review) {
        target = now == SectionStatus.locked && previousDone
            ? SectionStatus.inProgress
            : now;
      } else if (now == SectionStatus.locked && !previousDone) {
        target = now;
      } else {
        target = isSectionFilled(s, j)
            ? SectionStatus.complete
            : SectionStatus.inProgress;
      }
      if (target != now) {
        changes.add(SectionChange(s.id, target));
        if (target == SectionStatus.complete) completed.add(s.id);
      }
      if (target != SectionStatus.complete) current ??= s.id;
      previousDone = target == SectionStatus.complete;
    }
    if (changes.isEmpty && current == j.app.currentSectionId) return;
    await _apps.updateSections(
      appId,
      changes,
      actor: Actor.borrower,
      event: completed.isEmpty ? null : ActivityType.sectionCompleted,
      payload: completed.isEmpty ? null : {'sections': completed},
      currentSectionId: current,
    );
  }
}
