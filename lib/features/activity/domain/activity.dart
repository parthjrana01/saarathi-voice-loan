import 'package:equatable/equatable.dart';

import '../../../core/utils/wire_enum.dart';

enum Actor implements WireEnum {
  borrower('borrower'),
  verifier('verifier'),
  approver('approver');

  const Actor(this.wire);
  @override
  final String wire;
}

enum ActivityType implements WireEnum {
  appCreated('app_created'),
  answerSaved('answer_saved'),
  sectionCompleted('section_completed'),
  submitted('submitted'),
  sectionSentBack('section_sent_back'),
  resubmitted('resubmitted'),
  verified('verified'),
  sanctioned('sanctioned'),
  rejected('rejected'),
  documentUploaded('document_uploaded'),
  sectionReviewed('section_reviewed'),
  answerVerified('answer_verified');

  const ActivityType(this.wire);
  @override
  final String wire;
}

class ActivityEvent extends Equatable {
  const ActivityEvent({
    required this.id,
    required this.applicationId,
    required this.actor,
    required this.type,
    required this.payload,
    required this.createdAt,
  });

  final String id;
  final String applicationId;
  final Actor actor;
  final ActivityType type;
  final Map<String, dynamic> payload;
  final int createdAt;

  @override
  List<Object?> get props => [id, type, createdAt];
}

abstract class ActivityRepository {
  Future<void> log(
    String appId,
    Actor actor,
    ActivityType type, {
    Map<String, dynamic>? payload,
  });

  /// Newest first.
  Stream<List<ActivityEvent>> watch(String appId);
}
