import '../../activity/domain/activity.dart';
import '../../journey/domain/entities/application.dart';
import '../../journey/domain/repositories/answer_repository.dart';
import '../../journey/domain/repositories/application_repository.dart';
import '../../session/domain/repositories/user_repository.dart';

class QueueItem {
  const QueueItem({
    required this.app,
    required this.borrowerName,
    required this.course,
    required this.voiceCount,
    required this.languages,
    required this.changedSections,
    required this.resubmitted,
    required this.sinceMs,
  });

  final Application app;
  final String borrowerName;
  final String? course;
  final int voiceCount;

  /// Detected answer languages, e.g. `hi-IN`.
  final List<String> languages;

  /// Section ids the borrower changed in the latest resubmission.
  final List<String> changedSections;
  final bool resubmitted;

  /// When it entered this queue (submitted / resubmitted / verified).
  final int sinceMs;
}

/// Applications waiting at one stage, with what the evaluator needs at a glance.
class WatchQueue {
  WatchQueue(this._apps, this._answers, this._users, this._activity);

  final ApplicationRepository _apps;
  final AnswerRepository _answers;
  final UserRepository _users;
  final ActivityRepository _activity;

  static const _entryEvents = {
    ActivityType.submitted,
    ActivityType.resubmitted,
    ActivityType.verified,
  };

  Stream<List<QueueItem>> call(AppStatus status) =>
      _apps.watchByStatus(status).asyncMap((apps) => Future.wait(apps.map(_item)));

  Future<QueueItem> _item(Application app) async {
    final user = await _users.findById(app.userId);
    final answers = await _answers.getForApplication(app.id);
    final events = await _activity.watch(app.id).first;
    final voice = answers.where((a) => a.isVoice && a.isDone).toList();
    final entry = events.where((e) => _entryEvents.contains(e.type)).firstOrNull;
    final resubmitted = entry?.type == ActivityType.resubmitted;
    final course = answers.where((a) => a.questionId == 'course_name').firstOrNull;
    return QueueItem(
      app: app,
      borrowerName: user?.fullName ?? '',
      course: course?.verifiedValue ?? course?.primaryValue,
      voiceCount: voice.length,
      languages: voice.map((a) => a.answerLanguage).whereType<String>().toSet().toList(),
      changedSections: resubmitted
          ? ((entry!.payload['sections'] as List?) ?? const []).cast<String>()
          : const [],
      resubmitted: resubmitted,
      sinceMs: entry?.createdAt ?? app.lastActivityAt,
    );
  }
}
