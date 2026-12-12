import '../../features/journey/domain/repositories/application_repository.dart';
import '../../features/session/domain/repositories/user_repository.dart';
import '../../features/session/presentation/session_cubit.dart';
import 'app_router.dart';

/// A notification tap opens that application, switching the session to its
/// borrower first (on the demo phone the evaluator may be signed in).
class NotificationOpener {
  NotificationOpener(this._apps, this._users, this._session, this._router);

  final ApplicationRepository _apps;
  final UserRepository _users;
  final SessionCubit _session;
  final AppRouter _router;

  Future<void> open(String appId) async {
    final app = await _apps.get(appId);
    if (app == null) return;
    if (_session.state.user?.id != app.userId) {
      final user = await _users.findById(app.userId);
      if (user == null) return;
      await _session.loggedIn(user);
    }
    _router.router.go('/application/$appId');
  }
}
