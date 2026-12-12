import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/basics.dart';
import '../../../shared/widgets/buttons.dart';
import '../../session/presentation/session_cubit.dart';
import 'login_cubit.dart';
import 'otp_field.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocConsumer<LoginCubit, LoginState>(
      listenWhen: (a, b) => a.status != b.status && b.status == LoginStatus.success,
      listener: (context, state) {
        final session = context.read<SessionCubit>();
        if (state.user != null) {
          session.loggedIn(state.user!);
        } else {
          session.pendingLogin(state.mobile);
          context.go('/setup');
        }
      },
      builder: (context, state) {
        final cubit = context.read<LoginCubit>();
        final failed = state.status == LoginStatus.failed;
        return Scaffold(
          body: SafeArea(
            child: FillScroll(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Transform.translate(
                    offset: const Offset(-10, 0),
                    child: BackChevronSlot(onBack: () => context.go('/')),
                  ),
                  const SizedBox(height: 20),
                  Text(l.loginTitle, style: AppText.heading(28)),
                  const SizedBox(height: 10),
                  Text(l.loginSub, style: AppText.body(15, color: AppColors.muted, height: 1.5)),
                  const SizedBox(height: 32),
                  FieldLabel(l.mobileLabel),
                  const SizedBox(height: 8),
                  _MobileField(
                    valid: state.mobileValid,
                    onChanged: cubit.mobileChanged,
                    onSubmitted: cubit.sendOtp,
                  ),
                  if (state.mobile.length == 10 && !state.mobileValid) ...[
                    const SizedBox(height: 6),
                    Text(l.mobileInvalid, style: AppText.body(13, color: AppColors.error)),
                  ],
                  if (state.otpSent) ...[
                    const SizedBox(height: 24),
                    FieldLabel(l.enterOtp),
                    const SizedBox(height: 8),
                    OtpField(
                      key: ValueKey(state.attempt),
                      onChanged: cubit.otpChanged,
                      error: failed,
                      semanticLabel: l.enterOtp,
                    ),
                    const SizedBox(height: 10),
                    if (failed)
                      Text(l.otpWrong, style: AppText.body(13, color: AppColors.error))
                    else if (state.resendSeconds > 0)
                      Text(
                        l.resendIn('0:${state.resendSeconds.toString().padLeft(2, '0')}'),
                        style: AppText.body(13, color: AppColors.muted),
                      )
                    else
                      Transform.translate(
                        offset: const Offset(-8, 0),
                        child: LinkButton(label: l.resendOtp, onPressed: cubit.sendOtp),
                      ),
                  ],
                  const SizedBox(height: 24),
                  const _DemoOtps(),
                  const Spacer(),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    height: 56,
                    label: state.otpSent ? l.verifyContinue : l.sendOtp,
                    loading: state.status == LoginStatus.verifying,
                    onPressed: state.otpSent
                        ? (state.otp.length == 6 ? cubit.verify : null)
                        : (state.mobileValid ? cubit.sendOtp : null),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MobileField extends StatelessWidget {
  const _MobileField({required this.valid, required this.onChanged, required this.onSubmitted});

  final bool valid;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border, width: 1.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Text('+91', style: AppText.body(16, weight: FontWeight.w600)),
          const SizedBox(width: 10),
          Container(width: 1, height: 24, color: AppColors.border),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              autofocus: true,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              style: AppText.body(16),
              decoration: InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: '98765 43210',
              ),
              onChanged: onChanged,
              onSubmitted: (_) => onSubmitted(),
            ),
          ),
          if (valid) const Icon(Icons.check, color: AppColors.success, size: 20),
        ],
      ),
    );
  }
}

class _DemoOtps extends StatelessWidget {
  const _DemoOtps();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget row(String label, String code, Color color) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppText.body(14)),
        Text(
          code,
          style: AppText.heading(16, color: color).copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
          ),
        ),
      ],
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.demoOtps.toUpperCase(), style: AppText.caps().copyWith(fontSize: 12)),
          const SizedBox(height: 10),
          row(l.demoOtpSuccess, LoginCubit.successOtp, AppColors.success),
          const SizedBox(height: 10),
          row(l.demoOtpFailure, LoginCubit.failureOtp, AppColors.error),
        ],
      ),
    );
  }
}
