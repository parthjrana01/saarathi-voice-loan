import '../../../../core/error/failure.dart';
import '../entities/user.dart';

abstract class UserRepository {
  Future<Result<User?>> findByMobile(String mobile);
  Future<User?> findById(String id);
  Future<Result<User>> create(NewUser user);
  Future<Result<void>> updatePreferences(
    String userId, {
    String? uiLanguage,
    AnswerMode? answerMode,
  });
}

class StoredSession {
  const StoredSession({this.role, this.userId});
  final Role? role;
  final String? userId;
}

/// The `app_session` key/value table: who is using the app right now.
abstract class SessionRepository {
  Future<StoredSession> load();
  Future<void> save({required Role role, String? userId});
  Future<void> clear();
}
