import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../session/domain/entities/user.dart';
import '../../session/domain/repositories/user_repository.dart';
import '../../session/presentation/session_cubit.dart';

class ProfileSetupState extends Equatable {
  const ProfileSetupState({
    this.firstName = '',
    this.middleName = '',
    this.lastName = '',
    this.email = '',
    required this.language,
    required this.answerMode,
    this.saving = false,
    this.showErrors = false,
    this.failed = false,
  });

  final String firstName;
  final String middleName;
  final String lastName;
  final String email;
  final String language;
  final AnswerMode answerMode;
  final bool saving;
  final bool showErrors;
  final bool failed;

  bool get emailValid =>
      email.trim().isEmpty ||
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());

  bool get isValid =>
      firstName.trim().isNotEmpty && lastName.trim().isNotEmpty && emailValid;

  ProfileSetupState copyWith({
    String? firstName,
    String? middleName,
    String? lastName,
    String? email,
    String? language,
    AnswerMode? answerMode,
    bool? saving,
    bool? showErrors,
    bool? failed,
  }) => ProfileSetupState(
    firstName: firstName ?? this.firstName,
    middleName: middleName ?? this.middleName,
    lastName: lastName ?? this.lastName,
    email: email ?? this.email,
    language: language ?? this.language,
    answerMode: answerMode ?? this.answerMode,
    saving: saving ?? this.saving,
    showErrors: showErrors ?? this.showErrors,
    failed: failed ?? false,
  );

  @override
  List<Object?> get props => [
    firstName, middleName, lastName, email, language, answerMode, saving, showErrors, failed,
  ];
}

class ProfileSetupCubit extends Cubit<ProfileSetupState> {
  ProfileSetupCubit(this._users, this._session)
    : super(
        ProfileSetupState(
          language: _session.state.language,
          answerMode: _session.state.answerMode,
        ),
      );

  final UserRepository _users;
  final SessionCubit _session;

  void firstNameChanged(String v) => emit(state.copyWith(firstName: v));
  void middleNameChanged(String v) => emit(state.copyWith(middleName: v));
  void lastNameChanged(String v) => emit(state.copyWith(lastName: v));
  void emailChanged(String v) => emit(state.copyWith(email: v));

  /// Applies immediately so the rest of the form switches language.
  void languageSelected(String code) {
    emit(state.copyWith(language: code));
    _session.setLanguage(code);
  }

  void answerModeSelected(AnswerMode mode) => emit(state.copyWith(answerMode: mode));

  Future<void> submit() async {
    final mobile = _session.state.pendingMobile;
    if (!state.isValid || mobile == null) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(saving: true));
    final result = await _users.create(
      NewUser(
        mobile: mobile,
        firstName: state.firstName,
        middleName: state.middleName,
        lastName: state.lastName,
        email: state.email,
        uiLanguage: state.language,
        answerMode: state.answerMode,
      ),
    );
    await result.fold(
      (_) async => emit(state.copyWith(saving: false, failed: true)),
      (user) => _session.loggedIn(user),
    );
  }
}
