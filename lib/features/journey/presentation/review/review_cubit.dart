import '../../../../core/error/failure.dart';
import '../../../activity/domain/activity.dart';
import '../../domain/entities/application.dart';
import '../../domain/usecases/transition_application.dart';
import '../journey_cubit.dart';

class ReviewCubit extends JourneyCubit {
  ReviewCubit(super.config, super.watchJourney, super.appId, this._transition);

  final TransitionApplication _transition;

  /// draft -> submitted, or needs_correction -> submitted (resubmit).
  Future<Result<void>> submit() =>
      runBusy(() => _transition(appId, AppStatus.submitted, Actor.borrower));
}
