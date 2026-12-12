import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../session/domain/entities/user.dart';
import '../../session/domain/repositories/user_repository.dart';

enum LoginStatus { idle, verifying, failed, success }

class LoginState extends Equatable {
  const LoginState({
    this.mobile = '',
    this.otpSent = false,
    this.otp = '',
    this.status = LoginStatus.idle,
    this.resendSeconds = 0,
    this.user,
    this.attempt = 0,
  });

  final String mobile;
  final bool otpSent;
  final String otp;
  final LoginStatus status;
  final int resendSeconds;

  /// Set on success for a returning borrower; null means a new user.
  final User? user;

  /// Bumped on each failed verify so the OTP field can clear itself.
  final int attempt;

  bool get mobileValid => RegExp(r'^[6-9]\d{9}$').hasMatch(mobile);

  LoginState copyWith({
    String? mobile,
    bool? otpSent,
    String? otp,
    LoginStatus? status,
    int? resendSeconds,
    User? user,
    int? attempt,
  }) => LoginState(
    mobile: mobile ?? this.mobile,
    otpSent: otpSent ?? this.otpSent,
    otp: otp ?? this.otp,
    status: status ?? this.status,
    resendSeconds: resendSeconds ?? this.resendSeconds,
    user: user ?? this.user,
    attempt: attempt ?? this.attempt,
  );

  @override
  List<Object?> get props => [mobile, otpSent, otp, status, resendSeconds, user, attempt];
}

/// Mock OTP: 123456 succeeds, anything else (000000 on screen) fails.
class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._users) : super(const LoginState());

  static const successOtp = '123456';
  static const failureOtp = '000000';

  final UserRepository _users;
  Timer? _timer;

  void mobileChanged(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    emit(LoginState(mobile: digits));
    _timer?.cancel();
  }

  void sendOtp() {
    if (!state.mobileValid) return;
    emit(state.copyWith(otpSent: true, otp: '', status: LoginStatus.idle, resendSeconds: 30));
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      final left = state.resendSeconds - 1;
      emit(state.copyWith(resendSeconds: left < 0 ? 0 : left));
      if (left <= 0) t.cancel();
    });
  }

  void otpChanged(String value) {
    emit(state.copyWith(otp: value, status: LoginStatus.idle));
    if (value.length == 6) verify();
  }

  Future<void> verify() async {
    if (state.otp.length != 6 || state.status == LoginStatus.verifying) return;
    emit(state.copyWith(status: LoginStatus.verifying));
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (state.otp != successOtp) {
      emit(state.copyWith(status: LoginStatus.failed, otp: '', attempt: state.attempt + 1));
      return;
    }
    final found = await _users.findByMobile(state.mobile);
    found.fold(
      (_) => emit(state.copyWith(status: LoginStatus.failed, otp: '', attempt: state.attempt + 1)),
      (user) => emit(state.copyWith(status: LoginStatus.success, user: user)),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
