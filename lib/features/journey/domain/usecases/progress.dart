import '../entities/application.dart';
import '../entities/loan_config.dart';
import 'journey_snapshot.dart';
import 'section_rules.dart';

class JourneyProgress {
  const JourneyProgress({
    required this.fraction,
    required this.minutesLeft,
    required this.currentStep,
    required this.completedSteps,
  });

  final double fraction;
  final int minutesLeft;

  /// Index into the config's sections: where the borrower is now.
  final int currentStep;
  final Set<int> completedSteps;

  int get percent => (fraction * 100).round();
}

/// Answered required questions + added required documents, over their total;
/// review counts once submitted. Minutes = sections not yet complete.
JourneyProgress computeProgress(LoanConfig config, JourneySnapshot j) {
  var done = 0;
  var total = 0;
  var minutes = 0;
  final completed = <int>{};
  for (var i = 0; i < config.sections.length; i++) {
    final s = config.sections[i];
    for (final q in s.requiredQuestions) {
      total++;
      if (j.answer(q.id)?.isDone ?? false) done++;
    }
    for (final d in s.documents.where((d) => d.required)) {
      total++;
      if (j.document(d.type) != null) done++;
    }
    final sectionDone = s.kind == SectionKind.review
        ? j.app.status != AppStatus.draft
        : isSectionDone(j.statusOf(s.id));
    if (s.kind == SectionKind.review) {
      total++;
      if (sectionDone) done++;
    }
    if (sectionDone) {
      completed.add(i);
    } else {
      minutes += s.estimatedMinutes;
    }
  }
  var current = 0;
  while (completed.contains(current) && current < config.sections.length - 1) {
    current++;
  }
  return JourneyProgress(
    fraction: total == 0 ? 0 : done / total,
    minutesLeft: minutes,
    currentStep: current,
    completedSteps: completed,
  );
}
