import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/combine_latest.dart';
import '../../journey/domain/entities/application.dart';
import '../domain/watch_queue.dart';

class QueueState extends Equatable {
  const QueueState({this.loading = true, this.toVerify = const [], this.toApprove = const []});

  final bool loading;
  final List<QueueItem> toVerify;
  final List<QueueItem> toApprove;

  @override
  List<Object?> get props => [
    loading,
    toVerify.map((i) => (i.app, i.voiceCount)).toList(),
    toApprove.map((i) => (i.app, i.voiceCount)).toList(),
  ];
}

class EvaluatorQueueCubit extends Cubit<QueueState> {
  EvaluatorQueueCubit(WatchQueue watch) : super(const QueueState()) {
    _sub = combineLatest([watch(AppStatus.submitted), watch(AppStatus.verified)]).listen(
      (v) => emit(
        QueueState(
          loading: false,
          toVerify: v[0] as List<QueueItem>,
          toApprove: v[1] as List<QueueItem>,
        ),
      ),
    );
  }

  late final StreamSubscription<List<Object?>> _sub;

  @override
  Future<void> close() async {
    await _sub.cancel();
    return super.close();
  }
}
