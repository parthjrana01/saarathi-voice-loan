import '../entities/application.dart';
import '../entities/loan_config.dart';
import 'journey_snapshot.dart';

/// Every required question answered (`done`) or every required document added.
bool isSectionFilled(SectionConfig s, JourneySnapshot j) => switch (s.kind) {
  SectionKind.questions => s.requiredQuestions.every(
    (q) => j.answer(q.id)?.isDone ?? false,
  ),
  SectionKind.documents => s.documents
      .where((d) => d.required)
      .every((d) => j.document(d.type) != null),
  SectionKind.review => j.app.status != AppStatus.draft,
};

/// Borrower may change answers in this section right now.
bool canEditSection(Application app, SectionStatus status) =>
    switch (app.status) {
      AppStatus.draft => status != SectionStatus.locked,
      AppStatus.needsCorrection => status == SectionStatus.sentBack,
      _ => false,
    };

bool isSectionDone(SectionStatus s) =>
    s == SectionStatus.complete || s == SectionStatus.approved;

int answeredCount(SectionConfig s, JourneySnapshot j) =>
    s.questions.where((q) => j.answer(q.id)?.isDone ?? false).length;

/// A sent-back section counts as fixed once it is filled and something in it
/// was saved after the evaluator sent it back.
bool isSectionFixed(SectionConfig s, JourneySnapshot j) {
  final st = j.section(s.id);
  if (st == null || !isSectionFilled(s, j)) return false;
  final since = st.updatedAt;
  return switch (s.kind) {
    SectionKind.questions => s.questions.any(
      (q) => (j.answer(q.id)?.updatedAt ?? 0) > since,
    ),
    SectionKind.documents => j.documents.any((d) => d.uploadedAt > since),
    SectionKind.review => false,
  };
}

/// Where the borrower lands in a section: the first question when the
/// section is finished (they're editing), else the first one not answered.
int sectionEntryIndex(SectionConfig s, JourneySnapshot j) {
  if (isSectionDone(j.statusOf(s.id))) return 0;
  final i = s.questions.indexWhere((q) => !(j.answer(q.id)?.isDone ?? false));
  return i < 0 ? 0 : i;
}
