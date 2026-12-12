import 'package:equatable/equatable.dart';

import '../../../../core/utils/wire_enum.dart';

enum AppStatus implements WireEnum {
  draft('draft'),
  submitted('submitted'),
  needsCorrection('needs_correction'),
  verified('verified'),
  sanctioned('sanctioned'),
  rejected('rejected');

  const AppStatus(this.wire);
  @override
  final String wire;

  static const active = [draft, submitted, needsCorrection, verified];

  bool get isActive => active.contains(this);
  bool get isFinal => this == sanctioned || this == rejected;
}

enum SectionStatus implements WireEnum {
  locked('locked'),
  inProgress('in_progress'),
  complete('complete'),
  sentBack('sent_back'),
  approved('approved');

  const SectionStatus(this.wire);
  @override
  final String wire;
}

class Application extends Equatable {
  const Application({
    required this.id,
    required this.userId,
    required this.loanType,
    required this.displayNo,
    required this.status,
    this.currentSectionId,
    required this.createdAt,
    this.submittedAt,
    required this.lastActivityAt,
    this.decisionReason,
  });

  final String id;
  final String userId;
  final String loanType;
  final String displayNo;
  final AppStatus status;
  final String? currentSectionId;
  final int createdAt;
  final int? submittedAt;
  final int lastActivityAt;
  final String? decisionReason;

  @override
  List<Object?> get props => [id, status, currentSectionId, submittedAt, lastActivityAt, decisionReason];
}

class SectionState extends Equatable {
  const SectionState({
    required this.applicationId,
    required this.sectionId,
    required this.status,
    this.evaluatorMessage,
    required this.updatedAt,
  });

  final String applicationId;
  final String sectionId;
  final SectionStatus status;
  final String? evaluatorMessage;
  final int updatedAt;

  @override
  List<Object?> get props => [applicationId, sectionId, status, evaluatorMessage, updatedAt];
}
