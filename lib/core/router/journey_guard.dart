import 'package:go_router/go_router.dart';

import '../../features/journey/domain/entities/application.dart';
import '../../features/journey/domain/entities/loan_config.dart';
import '../../features/journey/domain/usecases/journey_snapshot.dart';
import '../../features/journey/domain/usecases/section_rules.dart';
import '../../features/session/presentation/session_cubit.dart';

/// Route-level guards for `/application/:appId/...`.
class JourneyGuard {
  JourneyGuard(this._session, this._journey, this._config);

  final SessionCubit _session;
  final WatchJourney _journey;
  final LoanConfig _config;

  Future<String?> check(GoRouterState state) async {
    final appId = state.pathParameters['appId']!;
    final j = await _journey.once(appId);
    if (j == null || j.app.userId != _session.state.user?.id) return '/home';
    final overview = '/application/$appId';
    final sectionId = state.pathParameters['sectionId'];
    final path = state.uri.path;
    if (sectionId != null) {
      final ok = _config.sections.any(
        (s) =>
            s.id == sectionId &&
            s.kind == SectionKind.questions &&
            canEditSection(j.app, j.statusOf(s.id)),
      );
      return ok ? null : overview;
    }
    if (path.endsWith('/documents')) {
      final docs = _config.documentsSection.id;
      return canEditSection(j.app, j.statusOf(docs)) ? null : overview;
    }
    if (path.endsWith('/review')) {
      final open =
          j.app.status != AppStatus.draft ||
          j.statusOf(_config.reviewSection.id) != SectionStatus.locked;
      return open ? null : overview;
    }
    return null;
  }
}
