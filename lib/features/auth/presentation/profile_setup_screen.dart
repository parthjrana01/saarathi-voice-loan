import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/basics.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/preference_pickers.dart';
import 'profile_setup_cubit.dart';

class ProfileSetupScreen extends StatelessWidget {
  const ProfileSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocConsumer<ProfileSetupCubit, ProfileSetupState>(
      listenWhen: (a, b) => b.failed && !a.failed,
      listener: (context, _) => showSnack(context, l.somethingWrong),
      builder: (context, s) {
        final cubit = context.read<ProfileSetupCubit>();
        String? req(String v) => s.showErrors && v.trim().isEmpty ? l.required : null;
        return Scaffold(
          body: SafeArea(
            child: FillScroll(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.setupStep, style: AppText.label(13)),
                  const SizedBox(height: 8),
                  Text(l.setupTitle, style: AppText.heading(26)),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _Field(
                          label: l.firstName,
                          onChanged: cubit.firstNameChanged,
                          error: req(s.firstName),
                          autofill: AutofillHints.givenName,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Field(
                          label: l.lastName,
                          onChanged: cubit.lastNameChanged,
                          error: req(s.lastName),
                          autofill: AutofillHints.familyName,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: l.middleNameOptional,
                    hint: l.middleNameHint,
                    onChanged: cubit.middleNameChanged,
                    autofill: AutofillHints.middleName,
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: l.emailOptional,
                    hint: l.emailHint,
                    onChanged: cubit.emailChanged,
                    keyboard: TextInputType.emailAddress,
                    error: s.emailValid ? null : l.emailInvalid,
                    autofill: AutofillHints.email,
                  ),
                  const SizedBox(height: 24),
                  FieldLabel(l.appLanguage),
                  const SizedBox(height: 8),
                  LanguagePicker(
                    selected: s.language,
                    onSelected: cubit.languageSelected,
                    showComingSoon: true,
                  ),
                  const SizedBox(height: 20),
                  FieldLabel(l.howAnswer),
                  const SizedBox(height: 8),
                  AnswerModePicker(selected: s.answerMode, onSelected: cubit.answerModeSelected),
                  const SizedBox(height: 8),
                  Text(l.switchAnyTime, style: AppText.body(12, color: AppColors.muted)),
                  const Spacer(),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    height: 56,
                    label: l.saveContinue,
                    loading: s.saving,
                    onPressed: cubit.submit,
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

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.onChanged,
    this.hint,
    this.error,
    this.keyboard,
    this.autofill,
  });

  final String label;
  final String? hint;
  final String? error;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboard;
  final String? autofill;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        const SizedBox(height: 6),
        TextField(
          onChanged: onChanged,
          keyboardType: keyboard,
          textCapitalization: keyboard == null
              ? TextCapitalization.words
              : TextCapitalization.none,
          autofillHints: autofill == null ? null : [autofill!],
          style: AppText.body(15),
          decoration: InputDecoration(
            hintText: hint,
            errorText: error,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
