import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/user.dart';
import '../domain/repositories/user_repository.dart';

class SessionState extends Equatable {
  const SessionState({
    this.role,
    this.user,
    this.pendingMobile,
    this.language = 'en',
    this.answerMode = AnswerMode.voice,
  });

  final Role? role;
  final User? user;

  /// Mobile verified by OTP that has no profile yet.
  final String? pendingMobile;
  final String language;
  final AnswerMode answerMode;

  bool get isBorrower => role == Role.borrower;
  bool get isEvaluator => role?.isEvaluator ?? false;
  bool get borrowerReady => isBorrower && user != null;

  SessionState copyWith({
    String? pendingMobile,
    String? language,
    AnswerMode? answerMode,
    User? user,
  }) => SessionState(
    role: role,
    user: user ?? this.user,
    pendingMobile: pendingMobile ?? this.pendingMobile,
    language: language ?? this.language,
    answerMode: answerMode ?? this.answerMode,
  );

  @override
  List<Object?> get props => [role, user, pendingMobile, language, answerMode];
}

/// Global: current role, borrower, UI language and answer mode.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._users, this._session) : super(const SessionState());

  final UserRepository _users;
  final SessionRepository _session;

  Future<void> restore() async {
    final stored = await _session.load();
    if (stored.role == null) return;
    final user = stored.userId == null ? null : await _users.findById(stored.userId!);
    emit(
      SessionState(
        role: stored.role,
        user: user,
        language: user?.uiLanguage ?? state.language,
        answerMode: user?.answerMode ?? state.answerMode,
      ),
    );
  }

  Future<void> selectRole(Role role) async {
    await _session.save(role: role);
    emit(SessionState(role: role, language: state.language, answerMode: state.answerMode));
  }

  void pendingLogin(String mobile) => emit(state.copyWith(pendingMobile: mobile));

  Future<void> loggedIn(User user) async {
    await _session.save(role: Role.borrower, userId: user.id);
    emit(
      SessionState(
        role: Role.borrower,
        user: user,
        language: user.uiLanguage,
        answerMode: user.answerMode,
      ),
    );
  }

  Future<void> setLanguage(String code) async {
    final user = state.user;
    if (user != null) await _users.updatePreferences(user.id, uiLanguage: code);
    emit(state.copyWith(language: code, user: user?.copyWith(uiLanguage: code)));
  }

  Future<void> setAnswerMode(AnswerMode mode) async {
    final user = state.user;
    if (user != null) await _users.updatePreferences(user.id, answerMode: mode);
    emit(state.copyWith(answerMode: mode, user: user?.copyWith(answerMode: mode)));
  }

  Future<void> logout() async {
    await _session.clear();
    emit(SessionState(language: state.language));
  }
}
