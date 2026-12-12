import '../../../../core/error/failure.dart';
import '../../../activity/domain/activity.dart';
import '../entities/application.dart';
import '../entities/loan_config.dart';
import '../repositories/application_repository.dart';
import 'journey_snapshot.dart';
import 'section_rules.dart';

/// Called after a successful transition (status notifications hook in here).
typedef TransitionListener = Future<void> Function(Application app, AppStatus to);

/// The only way an application changes status. Rejects any move that is not
/// in the transition table below.
class TransitionApplication {
  TransitionApplication(this._config, this._journey, this._apps);

  final LoanConfig _config;
  final WatchJourney _journey;
  final ApplicationRepository _apps;
  final List<TransitionListener> _listeners = [];

  void addListener(TransitionListener l) => _listeners.add(l);

  Future<Result<void>> call(
    String appId,
    AppStatus to,
    Actor actor, {
    String? reason,
  }) async {
    final j = await _journey.once(appId);
    if (j == null) return const Err(NotAllowedFailure('Application not found'));
    final plan = _plan(j, to, actor, reason);
    if (plan is Err<_Plan>) return Err(plan.failure);
    final p = (plan as Ok<_Plan>).value;
    final result = await _apps.setStatus(
      appId,
      to,
      actor: actor,
      event: p.event,
      reason: reason,
      payload: p.payload,
      sectionChanges: p.changes,
    );
    if (result.isOk) {
      for (final l in _listeners) {
        await l(j.app, to);
      }
    }
    return result;
  }

  Result<_Plan> _plan(
    JourneySnapshot j,
    AppStatus to,
    Actor actor,
    String? reason,
  ) {
    final from = j.app.status;
    final reviewable = _config.reviewableSections;
    Err<_Plan> no(String why) => Err(NotAllowedFailure(why));

    switch ((from, to, actor)) {
      case (AppStatus.draft, AppStatus.submitted, Actor.borrower):
        final ready = reviewable.every(
          (s) => j.statusOf(s.id) == SectionStatus.complete,
        );
        if (!ready) return no('Some sections are not complete');
        return Ok(
          _Plan(ActivityType.submitted, changes: [
            SectionChange(_config.reviewSection.id, SectionStatus.complete),
          ]),
        );

      case (AppStatus.submitted, AppStatus.needsCorrection, Actor.verifier):
        final sent = reviewable
            .where((s) => j.statusOf(s.id) == SectionStatus.sentBack)
            .toList();
        if (sent.isEmpty ||
            sent.any((s) => (j.section(s.id)?.evaluatorMessage ?? '').isEmpty)) {
          return no('Send back at least one section with a message');
        }
        return Ok(
          _Plan(
            ActivityType.sectionSentBack,
            payload: {'sections': sent.map((s) => s.id).toList()},
          ),
        );

      case (AppStatus.needsCorrection, AppStatus.submitted, Actor.borrower):
        final sent = reviewable
            .where((s) => j.statusOf(s.id) == SectionStatus.sentBack)
            .toList();
        if (!sent.every((s) => isSectionFixed(s, j))) {
          return no('Fix every section that was sent back');
        }
        return Ok(
          _Plan(
            ActivityType.resubmitted,
            payload: {'sections': sent.map((s) => s.id).toList()},
            changes: [
              for (final s in sent) SectionChange(s.id, SectionStatus.complete),
            ],
          ),
        );

      case (AppStatus.submitted, AppStatus.verified, Actor.verifier):
        final allApproved = reviewable.every(
          (s) => j.statusOf(s.id) == SectionStatus.approved,
        );
        final allVoiceVerified = j.answers
            .where((a) => a.isVoice)
            .every((a) => (a.verifiedValue ?? '').isNotEmpty);
        if (!allApproved || !allVoiceVerified) {
          return no('Approve every section and verify every spoken answer');
        }
        return Ok(_Plan(ActivityType.verified));

      case (AppStatus.verified, AppStatus.sanctioned, Actor.approver):
        return Ok(_Plan(ActivityType.sanctioned));

      case (AppStatus.verified, AppStatus.rejected, Actor.approver):
        if ((reason ?? '').trim().isEmpty) return no('Enter a reason');
        return Ok(_Plan(ActivityType.rejected, payload: {'reason': reason}));

      default:
        return no('Cannot move from ${from.wire} to ${to.wire} as ${actor.wire}');
    }
  }
}

class _Plan {
  _Plan(this.event, {this.payload, this.changes = const []});
  final ActivityType event;
  final Map<String, dynamic>? payload;
  final List<SectionChange> changes;
}
