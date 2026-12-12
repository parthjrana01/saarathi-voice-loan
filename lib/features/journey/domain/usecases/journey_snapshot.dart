import '../../../../core/utils/combine_latest.dart';
import '../../../documents/domain/document.dart';
import '../entities/answer.dart';
import '../entities/application.dart';
import '../repositories/answer_repository.dart';
import '../repositories/application_repository.dart';

/// Everything the borrower journey needs about one application.
class JourneySnapshot {
  JourneySnapshot({
    required this.app,
    required this.sections,
    required this.answers,
    required this.documents,
  });

  final Application app;
  final List<SectionState> sections;
  final List<Answer> answers;
  final List<Document> documents;

  late final Map<String, Answer> _answers = {
    for (final a in answers) a.questionId: a,
  };
  late final Map<String, SectionState> _sections = {
    for (final s in sections) s.sectionId: s,
  };

  Answer? answer(String questionId) => _answers[questionId];
  SectionState? section(String sectionId) => _sections[sectionId];
  SectionStatus statusOf(String sectionId) =>
      _sections[sectionId]?.status ?? SectionStatus.locked;

  Document? document(DocType type) {
    for (final d in documents) {
      if (d.type == type) return d;
    }
    return null;
  }
}

class WatchJourney {
  WatchJourney(this._apps, this._answers, this._documents);

  final ApplicationRepository _apps;
  final AnswerRepository _answers;
  final DocumentRepository _documents;

  Stream<JourneySnapshot?> call(String appId) => combineLatest([
    _apps.watch(appId),
    _apps.watchSections(appId),
    _answers.watchForApplication(appId),
    _documents.watchForApplication(appId),
  ]).map((v) {
    final app = v[0] as Application?;
    if (app == null) return null;
    return JourneySnapshot(
      app: app,
      sections: v[1] as List<SectionState>,
      answers: v[2] as List<Answer>,
      documents: v[3] as List<Document>,
    );
  });

  Future<JourneySnapshot?> once(String appId) async {
    final app = await _apps.get(appId);
    if (app == null) return null;
    return JourneySnapshot(
      app: app,
      sections: await _apps.getSections(appId),
      answers: await _answers.getForApplication(appId),
      documents: await _documents.getForApplication(appId),
    );
  }
}
