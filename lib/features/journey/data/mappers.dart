import '../../../core/db/app_database.dart';
import '../../../core/utils/wire_enum.dart';
import '../domain/entities/answer.dart';
import '../domain/entities/application.dart';

extension ApplicationRowX on ApplicationRow {
  Application toEntity() => Application(
    id: id,
    userId: userId,
    loanType: loanType,
    displayNo: displayNo,
    status: byWire(AppStatus.values, status),
    currentSectionId: currentSectionId,
    createdAt: createdAt,
    submittedAt: submittedAt,
    lastActivityAt: lastActivityAt,
    decisionReason: decisionReason,
  );
}

extension SectionStateRowX on SectionStateRow {
  SectionState toEntity() => SectionState(
    applicationId: applicationId,
    sectionId: sectionId,
    status: byWire(SectionStatus.values, status),
    evaluatorMessage: evaluatorMessage,
    updatedAt: updatedAt,
  );
}

extension AnswerRowX on AnswerRow {
  Answer toEntity() => Answer(
    id: id,
    applicationId: applicationId,
    questionId: questionId,
    inputMode: byWire(InputMode.values, inputMode),
    value: value,
    transcript: transcript,
    translation: translation,
    answerLanguage: answerLanguage,
    audioPath: audioPath,
    status: byWire(ProcessingStatus.values, processingStatus),
    errorMessage: errorMessage,
    verifiedValue: verifiedValue,
    verifiedBy: verifiedBy,
    verifiedAt: verifiedAt,
    updatedAt: updatedAt,
  );
}
