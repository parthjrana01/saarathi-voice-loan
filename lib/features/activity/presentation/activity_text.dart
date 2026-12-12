import '../../../core/l10n/l10n.dart';
import '../../../core/utils/clock.dart';
import '../../journey/domain/entities/loan_config.dart';
import '../domain/activity.dart';

String timeAgo(int ms, AppLocalizations l) {
  final minutes = (nowMs() - ms) ~/ 60000;
  if (minutes < 1) return l.justNow;
  if (minutes < 60) return l.minutesAgo(minutes);
  if (minutes < 60 * 24) return l.hoursAgo(minutes ~/ 60);
  return l.daysAgo(minutes ~/ (60 * 24));
}

String describeActivity(
  ActivityEvent e,
  LoanConfig config,
  AppLocalizations l,
  String lang,
) {
  String section(Object? id) {
    for (final s in config.sections) {
      if (s.id == id) return s.title.of(lang);
    }
    return '';
  }

  String sectionOfQuestion() =>
      section(config.question('${e.payload['questionId']}')?.sectionId);
  String sections() =>
      ((e.payload['sections'] as List?) ?? const []).map(section).join(', ');

  return switch (e.type) {
    ActivityType.appCreated => l.evAppCreated,
    ActivityType.answerSaved => l.evAnswerSaved(sectionOfQuestion()),
    ActivityType.sectionCompleted => l.evSectionCompleted(sections()),
    ActivityType.submitted => l.evSubmitted,
    ActivityType.sectionSentBack => l.evSentBack(sections()),
    ActivityType.resubmitted => l.evResubmitted(sections()),
    ActivityType.verified => l.evVerified,
    ActivityType.sanctioned => l.evSanctioned,
    ActivityType.rejected => l.evRejected,
    ActivityType.documentUploaded => l.evDocUploaded,
    ActivityType.sectionReviewed => l.evSectionReviewed(section(e.payload['sectionId'])),
    ActivityType.answerVerified => l.evAnswerVerified(sectionOfQuestion()),
  };
}
