
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/injection.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/basics.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/preference_pickers.dart';
import '../../session/presentation/session_cubit.dart';
import '../../voice/domain/voice.dart';
import '../../voice/presentation/key_sheet.dart';

/// Sarvam key status; tap to enter or change it.
class _VoiceKeyTile extends StatefulWidget {
  const _VoiceKeyTile();

  @override
  State<_VoiceKeyTile> createState() => _VoiceKeyTileState();
}

class _VoiceKeyTileState extends State<_VoiceKeyTile> {
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final has = sl<SpeechKeyStore>().hasKey;
    return AppCard(
      radius: AppRadius.cardLg,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      onTap: () async {
        await showKeySheet(context);
        if (mounted) setState(() {});
      },
      child: Row(
        children: [
          const Icon(Icons.key_outlined, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l.voiceKey,
              style: AppText.body(15, weight: FontWeight.w600),
            ),
          ),
          Pill(
            has ? l.keySet : l.keyNotSet,
            background: has ? AppColors.successTint : AppColors.surface,
            foreground: has ? AppColors.successText : AppColors.muted,
          ),
          const Icon(Icons.chevron_right, color: AppColors.muted),
        ],
      ),
    );
  }
}

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<SessionCubit>();
    final state = context.watch<SessionCubit>().state;
    final user = state.user;
    if (user == null) return const SizedBox.shrink();
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: AppText.body(14, color: AppColors.muted)),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppText.body(14, weight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      children: [
        Text(l.accountTitle, style: AppText.heading(24)),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
          radius: AppRadius.cardLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.profile, style: AppText.body(15, weight: FontWeight.w600)),
              row(l.nameLabel, user.fullName),
              row(l.mobile, '+91 ${user.mobile}'),
              if (user.email != null) row(l.email, user.email!),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _MyLoansTile(),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
          radius: AppRadius.cardLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FieldLabel(l.appLanguage),
              const SizedBox(height: 8),
              LanguagePicker(
                selected: state.language,
                onSelected: cubit.setLanguage,
              ),
              const SizedBox(height: 18),
              FieldLabel(l.answerMode),
              const SizedBox(height: 8),
              AnswerModePicker(
                selected: state.answerMode,
                onSelected: cubit.setAnswerMode,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _VoiceKeyTile(),
        const SizedBox(height: 24),
        OutlineButtonX(
          label: l.logout,
          color: AppColors.error,
          borderColor: AppColors.error,
          onPressed: cubit.logout,
        ),
      ],
    );
  }
}

/// Opens the My loans page.
class _MyLoansTile extends StatelessWidget {
  const _MyLoansTile();

  @override
  Widget build(BuildContext context) => AppCard(
    radius: AppRadius.cardLg,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    onTap: () => context.push('/loans'),
    child: Row(
      children: [
        const Icon(Icons.receipt_long_outlined, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(context.l10n.myLoans, style: AppText.body(15, weight: FontWeight.w600))),
        const Icon(Icons.chevron_right, color: AppColors.muted),
      ],
    ),
  );
}
