import '../../../../core/error/failure.dart';
import '../entities/answer.dart';

abstract class AnswerRepository {
  Stream<List<Answer>> watchForApplication(String appId);
  Future<List<Answer>> getForApplication(String appId);
  Future<Answer?> getById(String answerId);

  /// The existing answer's id for this question, or a fresh UUID.
  Future<String> answerIdFor(String appId, String questionId);

  /// Typed, chip, keypad or picker value. Clears any voice fields.
  /// Keeps any transcript / translation from an earlier spoken answer.
  Future<Result<void>> saveTyped(
    String appId,
    String questionId,
    String value, {
    required String language,
  });

  /// Removes the answer (the borrower cleared a field).
  Future<Result<void>> delete(String appId, String questionId);

  /// Upserts a voice answer in `uploading` with the saved clip.
  Future<Result<void>> startVoice(
    String answerId,
    String appId,
    String questionId,
    String audioPath,
  );

  Future<Result<void>> updateVoice(String answerId, VoicePatch patch);

  Future<Result<void>> setVerified(
    String answerId,
    String value,
    String verifier,
  );
}
