import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/combine_latest.dart';
import '../../../core/utils/switch_map.dart';
import '../../activity/domain/activity.dart';
import '../../journey/domain/entities/loan_config.dart';
import '../../journey/domain/repositories/application_repository.dart';
import '../../journey/domain/usecases/journey_snapshot.dart';
import '../../journey/domain/usecases/progress.dart';
import '../../journey/domain/usecases/start_application.dart';

class HomeState extends Equatable {
  const HomeState({this.loading = true, this.journey, this.lastEvent, this.progress, this.starting = false});

  final bool loading;

  /// The borrower's newest application, in any status.
  final JourneySnapshot? journey;
  final ActivityEvent? lastEvent;
  final JourneyProgress? progress;
  final bool starting;

  bool get hasActive => journey?.app.status.isActive ?? false;

  HomeState copyWith({bool? starting}) => HomeState(
    loading: loading,
    journey: journey,
    lastEvent: lastEvent,
    progress: progress,
    starting: starting ?? this.starting,
  );

  @override
  List<Object?> get props => [loading, journey?.app, journey?.answers, journey?.sections, journey?.documents, lastEvent, starting];
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._config, this._apps, this._journey, this._activity, this._start)
    : super(const HomeState());

  final LoanConfig _config;
  final ApplicationRepository _apps;
  final WatchJourney _journey;
  final ActivityRepository _activity;
  final StartApplication _start;
  StreamSubscription<List<Object?>?>? _sub;

  void started(String userId) {
    _sub?.cancel();
    final latestId = _apps.watchLatest(userId).map((a) => a?.id).distinct();
    _sub = switchMap<String?, List<Object?>?>(
      latestId,
      (id) => id == null
          ? Stream.value(null)
          : combineLatest([_journey(id), _activity.watch(id)]),
    ).listen((v) {
      final journey = v?[0] as JourneySnapshot?;
      final events = (v?[1] as List<ActivityEvent>?) ?? const [];
      emit(
        HomeState(
          loading: false,
          journey: journey,
          lastEvent: events.isEmpty ? null : events.first,
          progress: journey == null ? null : computeProgress(_config, journey),
        ),
      );
    });
  }

  /// Starts (or returns) the active application; null on failure.
  Future<String?> apply(String userId) async {
    emit(state.copyWith(starting: true));
    final result = await _start(userId);
    emit(state.copyWith(starting: false));
    return result.valueOrNull?.id;
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
