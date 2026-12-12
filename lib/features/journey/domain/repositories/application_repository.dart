import '../../../../core/error/failure.dart';
import '../../../activity/domain/activity.dart';
import '../entities/application.dart';

class SectionChange {
  const SectionChange(this.sectionId, this.status, {this.message});
  final String sectionId;
  final SectionStatus status;

  /// Kept only for `sent_back`; cleared for every other status.
  final String? message;
}

abstract class ApplicationRepository {
  /// Newest application in draft..verified.
  Stream<Application?> watchActive(String userId);

  /// Newest application in any status (Home shows sanctioned / rejected too).
  Stream<Application?> watchLatest(String userId);

  /// Every application of this borrower, newest first (My loans).
  Stream<List<Application>> watchAllForUser(String userId);
  Stream<Application?> watch(String appId);
  Stream<List<Application>> watchByStatus(AppStatus status);
  Future<Application?> get(String appId);

  /// Creates the application plus one section row per id: first
  /// `in_progress`, the rest `locked`.
  Future<Result<Application>> create(
    String userId,
    String loanType,
    List<String> sectionIds,
  );

  /// Only [TransitionApplication] calls this.
  Future<Result<void>> setStatus(
    String appId,
    AppStatus to, {
    required Actor actor,
    required ActivityType event,
    String? reason,
    Map<String, dynamic>? payload,
    List<SectionChange> sectionChanges,
  });

  Stream<List<SectionState>> watchSections(String appId);
  Future<List<SectionState>> getSections(String appId);

  /// Changes section rows in one transaction; logs [event] when given,
  /// otherwise only bumps `last_activity_at`.
  Future<Result<void>> updateSections(
    String appId,
    List<SectionChange> changes, {
    required Actor actor,
    ActivityType? event,
    Map<String, dynamic>? payload,
    String? currentSectionId,
  });
}
