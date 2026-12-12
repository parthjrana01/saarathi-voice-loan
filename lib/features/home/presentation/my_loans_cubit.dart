import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/combine_latest.dart';
import '../../../core/utils/switch_map.dart';
import '../../activity/domain/activity.dart';
import '../../journey/domain/repositories/application_repository.dart';
import '../../journey/domain/usecases/journey_snapshot.dart';

typedef LoanEntry = ({JourneySnapshot journey, ActivityEvent? lastEvent});

class MyLoansState extends Equatable {
  const MyLoansState({this.loading = true, this.loans = const []});

  final bool loading;

  /// Newest first.
  final List<LoanEntry> loans;

  @override
  List<Object?> get props => [
    loading,
    for (final l in loans) (l.journey.app, l.journey.sections, l.journey.answers, l.journey.documents, l.lastEvent),
  ];
}

/// Every application of the borrower, live, for Account → My loans.
class MyLoansCubit extends Cubit<MyLoansState> {
  MyLoansCubit(this._apps, this._journey, this._activity) : super(const MyLoansState());

  final ApplicationRepository _apps;
  final WatchJourney _journey;
  final ActivityRepository _activity;
  StreamSubscription<List<LoanEntry>>? _sub;

  void started(String userId) {
    _sub?.cancel();
    final ids = _apps.watchAllForUser(userId).map((apps) => [for (final a in apps) a.id]).distinct(_sameIds);
    _sub = switchMap<List<String>, List<LoanEntry>>(ids, _entries).listen(
      (loans) => emit(MyLoansState(loading: false, loans: loans)),
    );
  }

  Stream<List<LoanEntry>> _entries(List<String> ids) {
    if (ids.isEmpty) return Stream.value(const []);
    return combineLatest([
      for (final id in ids) combineLatest([_journey(id), _activity.watch(id)]),
    ]).map(
      (all) => [
        for (final v in all.cast<List<Object?>>())
          if (v[0] case final JourneySnapshot j)
            (journey: j, lastEvent: (v[1] as List<ActivityEvent>).firstOrNull),
      ],
    );
  }

  static bool _sameIds(List<String> a, List<String> b) =>
      a.length == b.length && [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
