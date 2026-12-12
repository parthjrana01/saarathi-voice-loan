import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/loan_config.dart';
import '../domain/usecases/journey_snapshot.dart';
import '../domain/usecases/progress.dart';

class JourneyViewState extends Equatable {
  const JourneyViewState({this.journey, this.progress, this.busy = false});

  final JourneySnapshot? journey;
  final JourneyProgress? progress;

  /// A capture, submit or transition is in flight.
  final bool busy;

  JourneyViewState copyWith({bool? busy}) =>
      JourneyViewState(journey: journey, progress: progress, busy: busy ?? this.busy);

  @override
  List<Object?> get props => [
    journey?.app, journey?.sections, journey?.answers, journey?.documents, busy,
  ];
}

/// Watches one application; base for Overview, Documents and Review.
class JourneyCubit extends Cubit<JourneyViewState> {
  JourneyCubit(this.config, this.watchJourney, this.appId)
    : super(const JourneyViewState()) {
    _sub = watchJourney(appId).listen(
      (j) => emit(
        JourneyViewState(
          journey: j,
          progress: j == null ? null : computeProgress(config, j),
          busy: state.busy,
        ),
      ),
    );
  }

  final LoanConfig config;
  final WatchJourney watchJourney;
  final String appId;
  late final StreamSubscription<JourneySnapshot?> _sub;

  Future<T> runBusy<T>(Future<T> Function() body) async {
    emit(state.copyWith(busy: true));
    try {
      return await body();
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  @override
  Future<void> close() async {
    await _sub.cancel();
    return super.close();
  }
}

class OverviewCubit extends JourneyCubit {
  OverviewCubit(super.config, super.watchJourney, super.appId);
}
