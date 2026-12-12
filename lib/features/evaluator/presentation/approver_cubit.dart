import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/combine_latest.dart';
import '../../activity/domain/activity.dart';
import '../../journey/domain/entities/application.dart';
import '../../journey/domain/entities/loan_config.dart';
import '../../journey/domain/usecases/journey_snapshot.dart';
import '../../journey/domain/usecases/transition_application.dart';
import '../../session/domain/repositories/user_repository.dart';

enum ApproverNotice { done, failed }

class ApproverState extends Equatable {
  const ApproverState({
    this.journey,
    this.events = const [],
    this.borrowerName = '',
    this.busy = false,
    this.notice,
    this.noticeSeq = 0,
  });

  final JourneySnapshot? journey;
  final List<ActivityEvent> events;
  final String borrowerName;
  final bool busy;
  final ApproverNotice? notice;
  final int noticeSeq;

  ApproverState copyWith({
    JourneySnapshot? journey,
    List<ActivityEvent>? events,
    String? borrowerName,
    bool? busy,
    ApproverNotice? notice,
  }) => ApproverState(
    journey: journey ?? this.journey,
    events: events ?? this.events,
    borrowerName: borrowerName ?? this.borrowerName,
    busy: busy ?? this.busy,
    notice: notice ?? this.notice,
    noticeSeq: notice == null ? noticeSeq : noticeSeq + 1,
  );

  @override
  List<Object?> get props => [
    journey?.app, journey?.answers, journey?.documents, events, borrowerName, busy, noticeSeq,
  ];
}

/// Approver: read-only view of a verified application, then sanction or reject.
class ApproverCubit extends Cubit<ApproverState> {
  ApproverCubit({
    required this.appId,
    required this.config,
    required WatchJourney watchJourney,
    required ActivityRepository activity,
    required UserRepository users,
    required this.transition,
  }) : super(const ApproverState()) {
    _sub = combineLatest([watchJourney(appId), activity.watch(appId)]).listen((v) {
      final j = v[0] as JourneySnapshot?;
      if (j == null) return;
      final first = state.journey == null;
      emit(state.copyWith(journey: j, events: v[1] as List<ActivityEvent>));
      if (first) _loadName(users, j.app.userId);
    });
  }

  final String appId;
  final LoanConfig config;
  final TransitionApplication transition;
  late final StreamSubscription<List<Object?>> _sub;

  Future<void> _loadName(UserRepository users, String userId) async {
    final user = await users.findById(userId);
    if (!isClosed) emit(state.copyWith(borrowerName: user?.fullName ?? ''));
  }

  Future<void> approve() => _decide(AppStatus.sanctioned);

  Future<void> reject(String reason) => _decide(AppStatus.rejected, reason: reason.trim());

  Future<void> _decide(AppStatus to, {String? reason}) async {
    emit(state.copyWith(busy: true));
    final result = await transition(appId, to, Actor.approver, reason: reason);
    emit(state.copyWith(busy: false, notice: result.isOk ? ApproverNotice.done : ApproverNotice.failed));
  }

  @override
  Future<void> close() async {
    await _sub.cancel();
    return super.close();
  }
}
