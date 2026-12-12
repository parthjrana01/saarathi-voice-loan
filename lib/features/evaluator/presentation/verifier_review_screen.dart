import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/basics.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/photo_viewer.dart';
import '../../journey/domain/entities/answer.dart';
import '../../journey/domain/entities/application.dart';
import '../../journey/domain/entities/loan_config.dart';
import '../../journey/presentation/journey_text.dart';
import '../../journey/presentation/question/typed_inputs.dart';
import 'verifier_review_cubit.dart';

class VerifierReviewScreen extends StatelessWidget {
  const VerifierReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocConsumer<VerifierReviewCubit, VerifierState>(
      listenWhen: (a, b) => a.noticeSeq != b.noticeSeq,
      listener: (context, s) {
        switch (s.notice) {
          case VerifierNotice.finished:
            context.pop();
          case VerifierNotice.verifyAllFirst:
            showSnack(context, l.verifyAllFirst);
          case VerifierNotice.invalidValue:
            showSnack(context, l.verifyInvalid);
          case VerifierNotice.messageRequired:
            showSnack(context, l.messageRequired);
          case VerifierNotice.failed:
            showSnack(context, l.somethingWrong);
          case null:
            break;
        }
      },
      builder: (context, s) {
        final j = s.journey;
        if (j == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final cubit = context.read<VerifierReviewCubit>();
        final section = s.section;
        final status = s.statusOf(section.id);
        return Scaffold(
          backgroundColor: AppColors.surface,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.card,
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Column(
                    children: [
                      ScreenHeader(
                        title: '${s.borrowerName} · #${j.app.displayNo}',
                        subtitle: l.verifierSectionOf(s.current + 1, s.sections.length),
                        onBack: () => context.pop(),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 44,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
                          children: [
                            for (var i = 0; i < s.sections.length; i++) ...[
                              _SectionChip(index: i, state: s, onTap: () => cubit.select(i)),
                              const SizedBox(width: 6),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    children: [
                      if (s.changedSections.contains(section.id) && status == SectionStatus.complete) ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Pill(l.changed, background: AppColors.errorTint, foreground: AppColors.errorText),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (status == SectionStatus.sentBack && j.section(section.id)?.evaluatorMessage != null) ...[
                        InfoStrip(
                          icon: Icons.reply_outlined,
                          background: AppColors.errorTint,
                          foreground: AppColors.errorText,
                          iconColor: AppColors.error,
                          text: '${l.sentBack}: ${j.section(section.id)!.evaluatorMessage}',
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (section.kind == SectionKind.documents)
                        for (final d in section.documents) ...[
                          _DocumentCard(doc: d, path: j.document(d.type)?.filePath),
                          const SizedBox(height: 10),
                        ]
                      else
                        ..._answers(context, s, section),
                      if (s.sendingBack) ...[
                        AppCard(
                          border: Border.all(color: AppColors.error, width: 1.5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(l.messageToBorrower, style: AppText.body(13, weight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              TextField(
                                autofocus: true,
                                minLines: 2,
                                maxLines: 4,
                                style: AppText.body(14),
                                textCapitalization: TextCapitalization.sentences,
                                decoration: InputDecoration(hintText: l.messageHint),
                                onChanged: cubit.messageChanged,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (j.app.status == AppStatus.submitted) _Actions(state: s),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _answers(BuildContext context, VerifierState s, SectionConfig section) {
    final l = context.l10n;
    final lang = context.lang;
    final j = s.journey!;
    final plain = <Widget>[];
    final spoken = <Widget>[];
    for (final q in section.questions) {
      final a = j.answer(q.id);
      if (a != null && a.isVoice && a.isDone) {
        spoken.add(_SpokenCard(question: q, answer: a, state: s));
        spoken.add(const SizedBox(height: 10));
      } else {
        plain.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(q.shortLabel.of(lang), style: AppText.body(13, color: AppColors.muted))),
                Flexible(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        answerDisplay(q, a, lang) ?? l.notAnswered,
                        textAlign: TextAlign.end,
                        style: AppText.body(13, weight: FontWeight.w500),
                      ),
                      if ((a?.transcript ?? '').isNotEmpty)
                        Text(
                          l.editedFromSpoken(a!.transcript!),
                          textAlign: TextAlign.end,
                          style: AppText.body(11, color: AppColors.muted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
    return [
      if (plain.isNotEmpty) ...[
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: plain)),
        const SizedBox(height: 10),
      ],
      ...spoken,
    ];
  }
}

class _SectionChip extends StatelessWidget {
  const _SectionChip({required this.index, required this.state, required this.onTap});

  final int index;
  final VerifierState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = state.sections[index];
    final status = state.statusOf(s.id);
    final current = index == state.current;
    final (bg, fg, suffix) = current
        ? (AppColors.ink, Colors.white, '')
        : switch (status) {
            SectionStatus.approved => (AppColors.successTint, AppColors.successText, ' ✓'),
            SectionStatus.sentBack => (AppColors.errorTint, AppColors.errorText, ' ↩'),
            _ => (AppColors.surface, AppColors.muted, ''),
          };
    return Semantics(
      selected: current,
      button: true,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(
              '${s.title.of(context.lang)}$suffix',
              style: AppText.body(12, weight: FontWeight.w600, color: fg),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpokenCard extends StatelessWidget {
  const _SpokenCard({required this.question, required this.answer, required this.state});

  final QuestionConfig question;
  final Answer answer;
  final VerifierState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final approved = state.statusOf(question.sectionId) == SectionStatus.approved;
    final flagged = state.flagged.contains(answer.id);
    // Changed after approval: back to pending until approved again.
    final edited = state.drafts.containsKey(answer.id) && state.drafts[answer.id] != answer.verifiedValue;
    // Pending review: blue · left empty / invalid on Approve: red · approved: green.
    final (borderColor, background) = approved && !edited && !flagged
        ? (AppColors.success, AppColors.successTint)
        : flagged
        ? (AppColors.error, AppColors.errorTint)
        : (AppColors.dashed, AppColors.card);
    final translit = question.voiceMode == VoiceMode.translit;
    Widget box(String label, String text, TextStyle style) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppText.caps()),
            const SizedBox(height: 4),
            Text(text, style: style),
          ],
        ),
      ),
    );
    return AppCard(
      border: Border.all(color: borderColor, width: 1.5),
      color: background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(question.shortLabel.of(context.lang), style: AppText.body(14, weight: FontWeight.w600))),
              Pill(
                l.spokenIn(languageName(answer.answerLanguage, l)),
                background: AppColors.saffronTint,
                foreground: AppColors.saffronText,
                fontSize: 11,
                radius: 8,
              ),
            ],
          ),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                box(l.transcriptLabel, answer.transcript ?? '', AppText.devanagari(14)),
                const SizedBox(width: 8),
                box(translit ? l.transliterationLabel : l.translationLabel, answer.translation ?? '', AppText.body(14)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          FieldLabel(question.inputType == InputType.voice ? l.verifiedValue : l.verifyPick),
          const SizedBox(height: 6),
          _VerifiedEditor(question: question, answer: answer, value: state.draftFor(question, answer)),
        ],
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({required this.doc, required this.path});

  final DocumentConfig doc;
  final String? path;

  @override
  Widget build(BuildContext context) {
    final title = doc.title.of(context.lang);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppText.body(14, weight: FontWeight.w600)),
          const SizedBox(height: 10),
          if (path == null)
            Text(context.l10n.noDocument, style: AppText.body(13, color: AppColors.muted))
          else
            PhotoThumb(path: path!, label: title),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.state});
  final VerifierState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<VerifierReviewCubit>();
    final s = state;
    return BottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (s.allReviewed && !s.sendingBack) ...[
            PrimaryButton(
              label: s.anySentBack ? l.finishSendBack : l.finishVerify,
              color: s.anySentBack ? AppColors.error : AppColors.success,
              loading: s.busy,
              onPressed: cubit.finish,
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: OutlineButtonX(
                  label: s.sendingBack ? l.cancel : l.sendBack,
                  color: AppColors.error,
                  borderColor: AppColors.error,
                  onPressed: s.busy ? null : cubit.toggleSendBack,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: s.sendingBack
                    ? PrimaryButton(
                        label: l.confirmSendBack,
                        fontSize: 15,
                        color: AppColors.error,
                        loading: s.busy,
                        onPressed: cubit.sendBack,
                      )
                    : PrimaryButton(
                        label: l.approveSection,
                        fontSize: 15,
                        color: AppColors.success,
                        loading: s.busy,
                        onPressed: cubit.approve,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The verified value, entered with the same control the borrower would
/// have used: free text, chips, amount / mobile field, or date picker.
class _VerifiedEditor extends StatelessWidget {
  const _VerifiedEditor({required this.question, required this.answer, required this.value});

  final QuestionConfig question;
  final Answer answer;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VerifierReviewCubit>();
    void set(String v) => cubit.draftChanged(answer.id, v);
    final picked = value.isEmpty ? null : value;
    return switch (question.inputType) {
      InputType.voice => TextFormField(
        key: ValueKey(answer.id),
        initialValue: value,
        style: AppText.body(14),
        onChanged: set,
      ),
      InputType.chips => ChipsInput(question: question, value: picked, enabled: true, onSelected: set),
      InputType.keypad => KeypadInput(
        key: ValueKey(answer.id),
        question: question,
        initial: value,
        enabled: true,
        onChanged: set,
      ),
      InputType.picker => PickerInput(question: question, value: picked, enabled: true, onPicked: set),
    };
  }
}
