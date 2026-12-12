import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/error/failure.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/wire_enum.dart';
import '../domain/entities/user.dart';
import '../domain/repositories/user_repository.dart';

User _toEntity(UserRow r) => User(
  id: r.id,
  mobile: r.mobile,
  firstName: r.firstName,
  middleName: r.middleName,
  lastName: r.lastName,
  email: r.email,
  uiLanguage: r.uiLanguage,
  answerMode: byWire(AnswerMode.values, r.answerMode),
  createdAt: r.createdAt,
);

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Result<User?>> findByMobile(String mobile) => guardStorage(() async {
    final row = await (_db.select(_db.users)
          ..where((u) => u.mobile.equals(mobile)))
        .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  });

  @override
  Future<User?> findById(String id) async {
    final row = await (_db.select(_db.users)..where((u) => u.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<Result<User>> create(NewUser u) => guardStorage(() async {
    final id = newId();
    await _db.into(_db.users).insert(
      UsersCompanion.insert(
        id: id,
        mobile: u.mobile,
        firstName: u.firstName.trim(),
        middleName: Value(_blankToNull(u.middleName)),
        lastName: u.lastName.trim(),
        email: Value(_blankToNull(u.email)),
        uiLanguage: Value(u.uiLanguage),
        answerMode: Value(u.answerMode.wire),
        createdAt: nowMs(),
      ),
    );
    return (await findById(id))!;
  });

  @override
  Future<Result<void>> updatePreferences(
    String userId, {
    String? uiLanguage,
    AnswerMode? answerMode,
  }) => guardStorage(
    () => (_db.update(_db.users)..where((u) => u.id.equals(userId))).write(
      UsersCompanion(
        uiLanguage: uiLanguage == null ? const Value.absent() : Value(uiLanguage),
        answerMode: answerMode == null
            ? const Value.absent()
            : Value(answerMode.wire),
      ),
    ),
  );

  String? _blankToNull(String? s) =>
      (s == null || s.trim().isEmpty) ? null : s.trim();
}

class SessionRepositoryImpl implements SessionRepository {
  SessionRepositoryImpl(this._db);

  final AppDatabase _db;

  static const _role = 'role';
  static const _user = 'current_user_id';

  @override
  Future<StoredSession> load() async {
    final rows = await _db.select(_db.appSession).get();
    final map = {for (final r in rows) r.key: r.value};
    return StoredSession(
      role: map[_role] == null ? null : byWire(Role.values, map[_role]!),
      userId: map[_user],
    );
  }

  @override
  Future<void> save({required Role role, String? userId}) =>
      _db.transaction(() async {
        await _db.into(_db.appSession).insertOnConflictUpdate(
          AppSessionCompanion.insert(key: _role, value: role.wire),
        );
        if (userId == null) {
          await (_db.delete(_db.appSession)..where((s) => s.key.equals(_user)))
              .go();
        } else {
          await _db.into(_db.appSession).insertOnConflictUpdate(
            AppSessionCompanion.insert(key: _user, value: userId),
          );
        }
      });

  @override
  Future<void> clear() => _db.delete(_db.appSession).go();
}
