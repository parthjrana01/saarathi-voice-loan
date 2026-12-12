import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../domain/entities/answer.dart';
import '../../domain/entities/loan_config.dart';
import '../journey_text.dart';

String voiceErrorText(String? code, AppLocalizations l) => switch (code) {
  'no_speech' => l.failedNoSpeech,
  'invalid_key' || 'missing_key' => l.failedKey,
  'bad_audio' => l.failedBadAudio,
  'rate_limited' => l.failedRateLimited,
  _ => l.failedNetwork,
};

/// Listening card: animated bars, hint and Done.
class ListeningCard extends StatelessWidget {
  const ListeningCard({super.key, required this.onDone, required this.hint});

  final VoidCallback onDone;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: Column(
        children: [
          const SizedBox(height: 40, child: _Wave()),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(l.listening, textAlign: TextAlign.center, style: AppText.body(15, weight: FontWeight.w600)),
          ),
          const SizedBox(height: 4),
          Text(hint, style: AppText.body(12, color: AppColors.muted)),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: FilledButton(
              onPressed: onDone,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 28),
                textStyle: AppText.body(15, weight: FontWeight.w600),
              ),
              child: Text(l.done),
            ),
          ),
        ],
      ),
    );
  }
}

class _Wave extends StatefulWidget {
  const _Wave();

  @override
  State<_Wave> createState() => _WaveState();
}

class _WaveState extends State<_Wave> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 7; i++)
              Container(
                width: 5,
                height: 36 * (0.35 + 0.65 * (0.5 + 0.5 * math.sin(2 * math.pi * (_c.value - i * 0.167)))),
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(3)),
              ),
          ],
        ),
      ),
    );
  }
}

class ProcessingCard extends StatelessWidget {
  const ProcessingCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.primary, backgroundColor: AppColors.border),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.processing, style: AppText.body(15, weight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(l.processingSub, style: AppText.body(12, color: AppColors.muted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Transcript + translation with Say again / Edit text.
class SpokenAnswerCard extends StatelessWidget {
  const SpokenAnswerCard({
    super.key,
    required this.answer,
    required this.question,
    required this.enabled,
    required this.onSayAgain,
    this.onEditText,
    this.note,
  });

  final Answer answer;
  final QuestionConfig question;
  final bool enabled;
  final VoidCallback onSayAgain;

  /// Null for chip / picker / keypad questions: the borrower picks below.
  final VoidCallback? onEditText;

  /// Shown under the translation (e.g. "Our team will confirm this…").
  final String? note;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final translit = question.voiceMode == VoiceMode.translit;
    final isHindi = (answer.answerLanguage ?? '').startsWith('hi');
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.youSaid(languageName(answer.answerLanguage, l)).toUpperCase(), style: AppText.caps()),
                const SizedBox(height: 4),
                Text(answer.transcript ?? '', style: isHindi ? AppText.devanagari(17) : AppText.body(17)),
              ],
            ),
          ),
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text((translit ? l.inEnglishLetters : l.inEnglish).toUpperCase(), style: AppText.caps()),
                const SizedBox(height: 4),
                Text(answer.translation ?? '', style: AppText.body(16, weight: FontWeight.w500)),
                if (note != null) ...[
                  const SizedBox(height: 8),
                  Text(note!, style: AppText.body(12, color: AppColors.muted)),
                ],
              ],
            ),
          ),
          if (enabled)
            _ActionRow(
              actions: [(l.sayAgain, onSayAgain), if (onEditText case final edit?) (l.editText, edit)],
            ),
        ],
      ),
    );
  }
}

class FailedAnswerCard extends StatelessWidget {
  const FailedAnswerCard({
    super.key,
    required this.answer,
    required this.onRetry,
    required this.onSayAgain,
    this.onType,
  });

  final Answer answer;
  final VoidCallback onRetry;
  final VoidCallback onSayAgain;

  /// Null when the manual input is already on screen (chips, picker, keypad).
  final VoidCallback? onType;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final noSpeech = answer.errorMessage == 'no_speech';
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.error, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.failedTitle, style: AppText.body(15, weight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(voiceErrorText(answer.errorMessage, l), style: AppText.body(13, color: AppColors.muted)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          _ActionRow(
            actions: [
              if (!noSpeech) (l.retry, onRetry),
              (l.sayAgain, onSayAgain),
              if (onType case final type?) (l.typeInstead, type),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Tap the mic and speak" with a large mic button (answer mode: Speak).
class SpeakPromptCard extends StatelessWidget {
  const SpeakPromptCard({super.key, required this.onMic});
  final VoidCallback onMic;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Semantics(
            button: true,
            label: l.tapToSpeak,
            child: Material(
              color: AppColors.primary,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onMic,
                child: const SizedBox(
                  width: 64,
                  height: 64,
                  child: Icon(Icons.mic_none, color: Colors.white, size: 30),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(l.tapToSpeak, style: AppText.body(15, weight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(l.tapToSpeakSub, style: AppText.body(12, color: AppColors.muted)),
        ],
      ),
    );
  }
}

/// Mic button inside the text field.
class MicButton extends StatelessWidget {
  const MicButton({super.key, required this.onTap, required this.active});

  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: active ? context.l10n.done : context.l10n.speak,
      child: Material(
        color: active ? AppColors.primary : AppColors.primaryTint,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              active ? Icons.stop_rounded : Icons.mic_none,
              size: 20,
              color: active ? Colors.white : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.actions});
  final List<(String, VoidCallback)> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const VerticalDivider(width: 1, thickness: 1, color: AppColors.border),
              Expanded(
                child: TextButton(
                  onPressed: actions[i].$2,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    shape: const RoundedRectangleBorder(),
                    foregroundColor: AppColors.primary,
                    textStyle: AppText.body(14, weight: FontWeight.w600),
                  ),
                  child: Text(actions[i].$1, textAlign: TextAlign.center),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
