import 'package:material_ui/material_ui.dart';

import '../../features/journey/domain/entities/application.dart';
import '../../features/journey/domain/entities/loan_config.dart';
import '../../features/journey/domain/repositories/application_repository.dart';
import '../../features/journey/domain/usecases/journey_snapshot.dart';
import '../../features/journey/domain/usecases/progress.dart';
import '../../features/session/domain/repositories/user_repository.dart';
import '../l10n/l10n.dart';
import 'notification_service.dart';

/// What the borrower is told, and when: status changes and the 10-minute
/// nudge on an unfinished draft. Texts use the borrower's UI language.
class ApplicationAlerts {
  ApplicationAlerts(this._service, this._config, this._journey, this._apps, this._users);

  static const nudgeAfter = Duration(minutes: 10);

  final NotificationService _service;
  final LoanConfig _config;
  final WatchJourney _journey;
  final ApplicationRepository _apps;
  final UserRepository _users;

  /// Hooked into TransitionApplication.
  Future<void> onTransition(Application app, AppStatus to) async {
    if (to == AppStatus.submitted) return _service.cancelNudge();
    final l = await _strings(app.userId);
    final (title, body) = switch (to) {
      AppStatus.needsCorrection => (l.notifSentBackTitle, l.notifSentBackBody),
      AppStatus.verified => (l.notifVerifiedTitle, l.notifVerifiedBody),
      AppStatus.sanctioned => (l.notifSanctionedTitle, l.notifSanctionedBody),
      AppStatus.rejected => (l.notifRejectedTitle, l.notifRejectedBody),
      AppStatus.draft || AppStatus.submitted => (null, null),
    };
    if (title == null || body == null) return;
    await _service.showStatus(
      appId: app.id,
      title: title,
      body: body,
      subText: l.loanCardTitle(app.displayNo),
      channelName: l.notifChannelUpdates,
    );
  }

  /// Schedules the nudge if [appId] is still a draft.
  Future<void> nudgeLater(String appId) async {
    final j = await _journey.once(appId);
    if (j == null || j.app.status != AppStatus.draft) return;
    final l = await _strings(j.app.userId);
    final section = _config.sections[computeProgress(_config, j).currentStep];
    final left = section.requiredQuestions.where((q) => !(j.answer(q.id)?.isDone ?? false)).length;
    final title = section.title.of(l.localeName);
    await _service.scheduleNudge(
      appId: appId,
      title: l.nudgeTitle,
      body: left > 0 ? l.nudgeBody(left, title) : l.nudgeBodySection(title),
      subText: l.loanCardTitle(j.app.displayNo),
      channelName: l.notifChannelReminders,
      after: nudgeAfter,
    );
  }

  /// App paused: nudge about the borrower's active draft, if any.
  Future<void> nudgeForUser(String userId) async {
    final app = await _apps.watchActive(userId).first;
    if (app != null) await nudgeLater(app.id);
  }

  Future<void> cancelNudge() => _service.cancelNudge();

  Future<AppLocalizations> _strings(String userId) async {
    final user = await _users.findById(userId);
    return lookupAppLocalizations(Locale(user?.uiLanguage ?? 'en'));
  }
}
