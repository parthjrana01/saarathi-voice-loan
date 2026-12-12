import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/basics.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/chariot_progress.dart';
import '../../../session/domain/entities/user.dart';
import '../../../session/presentation/session_cubit.dart';
import '../../../voice/presentation/key_sheet.dart';
import '../../domain/entities/answer.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/loan_config.dart';
import '../../domain/usecases/progress.dart';
import 'question_cubit.dart';
import 'question_prompt.dart';
import 'talking_guide.dart';
import 'typed_inputs.dart';
import 'voice_answer.dart';

class QuestionScreen extends StatelessWidget {
  const QuestionScreen({super.key});

  Future<void> _leave(BuildContext context) async {
    await context.read<QuestionCubit>().flush();
    if (context.mounted) context.pop();
  }

  Future<void> _next(BuildContext context) async {
    final cubit = context.read<QuestionCubit>();
    if (!cubit.state.isLast) return cubit.goTo(cubit.state.index + 1);
    await cubit.leaveSection();
    // The overview celebrates a finished section and opens the next one.
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    return BlocConsumer<QuestionCubit, QuestionState>(
      listenWhen: (a, b) => a.effectSeq != b.effectSeq,
      listener: (context, s) async {
        final cubit = context.read<QuestionCubit>();
        switch (s.effect) {
          case QuestionEffect.needKey:
            if (await showKeySheet(context)) await cubit.micTapped();
          case QuestionEffect.micDenied:
            showSnack(context, l.micPermission);
          case QuestionEffect.noSpeech:
            showSnack(context, l.failedNoSpeech);
          case null:
            break;
        }
      },
      builder: (context, s) {
        final j = s.journey;
        if (j == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final cubit = context.read<QuestionCubit>();
        final config = cubit.config;
        final number = config.indexOf(s.section.id) + 1;
        final progress = computeProgress(config, j);
        final sentBack = j.section(s.section.id);
        return PopScope(
          onPopInvokedWithResult: (_, _) => cubit.flush(),
          child: Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: ScreenHeader(
                      title: '$number · ${s.section.title.of(lang)}',
                      subtitle: l.questionOf(s.index + 1, s.section.questions.length),
                      onBack: () => _leave(context),
                      trailing: [const _LanguageToggle(), _MuteButton(muted: s.guideMuted)],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
                    child: ChariotProgress(
                      compact: true,
                      steps: config.sections.length,
                      completed: progress.completedSteps,
                      // Where the borrower is; the chariot moves on the overview.
                      current: number - 1,
                      semanticLabel: l.percentComplete(progress.percent),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (s.editable && progress.percent >= 50 && progress.percent < 60) ...[
                            Text(
                              l.guideHalfway,
                              style: AppText.body(13, weight: FontWeight.w600, color: AppColors.saffronText),
                            ),
                            const SizedBox(height: 4),
                          ],
                          Text(
                            l.whyWeAsk(s.section.whyWeAsk.of(lang)),
                            style: AppText.body(12, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                      children: [
                        if (sentBack?.status == SectionStatus.sentBack &&
                            sentBack?.evaluatorMessage != null) ...[
                          InfoStrip(
                            icon: Icons.feedback_outlined,
                            background: AppColors.errorTint,
                            foreground: AppColors.errorText,
                            iconColor: AppColors.error,
                            text: '${l.messageFromTeam}: ${sentBack!.evaluatorMessage}',
                          ),
                          const SizedBox(height: 16),
                        ],
                        QuestionPrompt(
                          question: s.question,
                          guide: TalkingGuide(speaking: s.guideSpeaking),
                          actions: [
                            if (s.editable && cubit.guide.has(s.question.audioAsset(lang)))
                              _AskAgain(onTap: cubit.askAgain),
                          ],
                        ),
                        const SizedBox(height: 20),
                        if (!s.editable) ...[
                          InfoStrip(
                            icon: Icons.lock_outline,
                            background: AppColors.surface,
                            foreground: AppColors.muted,
                            iconColor: AppColors.muted,
                            text: l.readOnlySection,
                          ),
                          const SizedBox(height: 12),
                        ],
                        _AnswerInput(state: s),
                        for (final (i, q, a) in s.otherPending) ...[
                          const SizedBox(height: 12),
                          _PendingStrip(number: i + 1, question: q, answer: a),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    child: Row(
                      children: [
                        OutlineButtonX(
                          label: l.back,
                          expand: false,
                          onPressed: s.isFirst ? () => _leave(context) : () => cubit.goTo(s.index - 1),
                        ),
                        Expanded(
                          child: Text(
                            l.answeredOf(s.answered, s.section.questions.length),
                            textAlign: TextAlign.center,
                            style: AppText.body(12, color: AppColors.muted),
                          ),
                        ),
                        SizedBox(
                          width: 112,
                          child: PrimaryButton(label: l.next, fontSize: 15, onPressed: () => _next(context)),
                        ),
                      ],
                    ),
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

class _AnswerInput extends StatelessWidget {
  const _AnswerInput({required this.state});
  final QuestionState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<QuestionCubit>();
    final q = state.question;
    final a = state.answer;
    final typedValue = a?.inputMode == InputMode.typed ? a?.value : null;
    final error = answerErrorText(state.error, q, l);
    final Widget? manual = switch (q.inputType) {
      InputType.voice => null,
      InputType.chips => ChipsInput(
        question: q,
        value: typedValue,
        enabled: state.editable,
        onSelected: cubit.choose,
      ),
      InputType.keypad => KeypadInput(
        question: q,
        initial: typedValue ?? '',
        enabled: state.editable,
        error: error,
        onChanged: cubit.textChanged,
      ),
      InputType.picker => PickerInput(
        question: q,
        value: typedValue,
        enabled: state.editable,
        onPicked: cubit.choose,
      ),
    };
    return _VoiceInput(key: ValueKey('voice-${q.id}'), state: state, error: error, manual: manual);
  }
}

/// Spoken answer states above the manual input: a text field with a mic for
/// free text, or the chips / keypad / picker with "Or say it instead".
class _VoiceInput extends StatefulWidget {
  const _VoiceInput({super.key, required this.state, this.error, this.manual});

  final QuestionState state;
  final String? error;

  /// Chips, keypad or picker; null for free-text questions.
  final Widget? manual;

  @override
  State<_VoiceInput> createState() => _VoiceInputState();
}

class _VoiceInputState extends State<_VoiceInput> {
  final _field = GlobalKey<TextAnswerFieldState>();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = widget.state;
    final cubit = context.read<QuestionCubit>();
    final answerMode = context.select<SessionCubit, AnswerMode>((c) => c.state.answerMode);
    final a = s.answer;
    final spoken = a != null && a.isVoice ? a : null;
    final typed = a?.inputMode == InputMode.typed ? a?.value : null;

    /// A finished spoken answer, or a typed edit of one: the transcript and
    /// translation stay on screen above the field.
    final heard = a != null && a.isDone && (a.transcript ?? '').isNotEmpty ? a : null;
    void mic() {
      FocusScope.of(context).unfocus();
      cubit.micTapped();
    }

    final Widget? card;
    if (s.listening) {
      card = ListeningCard(onDone: cubit.done, hint: l.listeningAuto);
    } else if (spoken != null && spoken.status.isPending) {
      card = const ProcessingCard();
    } else if (heard != null) {
      card = SpokenAnswerCard(
        answer: heard,
        question: s.question,
        enabled: s.editable,
        onSayAgain: mic,
        onEditText: widget.manual == null ? () => _field.currentState?.edit(heard.translation ?? '') : null,
        note: widget.manual == null || !heard.isVoice ? null : l.spokenVerifyNote,
      );
    } else if (spoken != null && spoken.status == ProcessingStatus.failed) {
      card = FailedAnswerCard(
        answer: spoken,
        onRetry: cubit.retry,
        onSayAgain: mic,
        onType: widget.manual == null ? () => _field.currentState?.edit('') : null,
      );
    } else if (a == null && s.editable && answerMode == AnswerMode.voice) {
      card = SpeakPromptCard(onMic: mic);
    } else {
      card = null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (card != null) ...[card, const SizedBox(height: 12)],
        if (widget.manual case final manual?) ...[
          manual,
          if (card == null && s.editable) ...[
            const SizedBox(height: 8),
            Center(
              child: LinkButton(label: l.orSayIt, icon: Icons.mic_none, onPressed: mic),
            ),
          ],
        ] else ...[
          TextAnswerField(
            key: _field,
            initial: typed ?? '',
            enabled: s.editable,
            hint: l.typeHint,
            error: widget.error,
            onChanged: cubit.textChanged,
            onFocus: cubit.cancelListening,
            trailing: MicButton(active: s.listening, onTap: s.editable ? mic : null),
          ),
        ],
      ],
    );
  }
}

class _PendingStrip extends StatelessWidget {
  const _PendingStrip({required this.number, required this.question, required this.answer});

  final int number;
  final QuestionConfig question;
  final Answer answer;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final label = question.shortLabel.of(context.lang);
    final failed = answer.status == ProcessingStatus.failed;
    return InfoStrip(
      leading: failed
          ? const Icon(Icons.error_outline, size: 16, color: AppColors.error)
          : const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.saffron, backgroundColor: AppColors.saffronBorder),
            ),
      background: failed ? AppColors.errorTint : AppColors.saffronTint,
      foreground: failed ? AppColors.errorText : AppColors.saffronDeep,
      text: failed ? l.failedPending(number, label) : l.stillProcessing(number, label),
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle();

  @override
  Widget build(BuildContext context) {
    final hi = context.lang == 'hi';
    return Semantics(
      button: true,
      label: context.l10n.switchLanguage,
      child: SizedBox(
        height: 44,
        child: Center(
          child: OutlinedButton(
            onPressed: () => context.read<SessionCubit>().setLanguage(hi ? 'en' : 'hi'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(44, 32),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              side: const BorderSide(color: AppColors.border),
              shape: const StadiumBorder(),
              foregroundColor: AppColors.ink,
            ),
            child: Text(hi ? 'EN' : 'हि', style: AppText.devanagari(13, weight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }
}

class _MuteButton extends StatelessWidget {
  const _MuteButton({required this.muted});
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return IconButton(
      tooltip: muted ? l.unmuteGuide : l.muteGuide,
      onPressed: context.read<QuestionCubit>().toggleMute,
      icon: Icon(muted ? Icons.volume_off_outlined : Icons.volume_up_outlined, size: 20, color: AppColors.ink),
    );
  }
}

class _AskAgain extends StatelessWidget {
  const _AskAgain({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: SizedBox(
      height: 32,
      child: TextButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.replay, size: 16),
        label: Text(context.l10n.askAgain),
        style: TextButton.styleFrom(
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.primary,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.fromLTRB(6, 0, 10, 0),
          textStyle: AppText.body(13, weight: FontWeight.w600),
        ),
      ),
    ),
  );
}
