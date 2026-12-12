import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/basics.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../domain/entities/answer.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/loan_config.dart';
import '../../domain/usecases/journey_snapshot.dart';
import '../../domain/usecases/section_rules.dart';
import '../journey_cubit.dart';
import '../journey_routes.dart';
import '../journey_text.dart';
import 'review_cubit.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  Future<void> _submit(BuildContext context, {required bool resubmit}) async {
    final l = context.l10n;
    final cubit = context.read<ReviewCubit>();
    if (!resubmit) {
      final confirmed = await showModalBottomSheet<bool>(
        context: context,
        backgroundColor: AppColors.card,
        barrierColor: AppColors.overlay,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => const _ConfirmSheet(),
      );
      if (confirmed != true) return;
    }
    final result = await cubit.submit();
    if (!context.mounted) return;
    if (result.isOk) {
      showSnack(context, l.submitSuccess);
      context.go('/home');
    } else {
      showSnack(context, resubmit ? l.fixFirst : l.somethingWrong);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    return BlocBuilder<ReviewCubit, JourneyViewState>(
      builder: (context, state) {
        final j = state.journey;
        if (j == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final config = context.read<ReviewCubit>().config;
        final review = config.reviewSection;
        final number = config.indexOf(review.id) + 1;
        final status = j.app.status;
        final reviewable = config.reviewableSections;
        final canSubmit = status == AppStatus.draft &&
            reviewable.every((s) => j.statusOf(s.id) == SectionStatus.complete);
        final sentBack = reviewable.where((s) => j.statusOf(s.id) == SectionStatus.sentBack);
        final canResubmit = status == AppStatus.needsCorrection && sentBack.every((s) => isSectionFixed(s, j));
        return Scaffold(
          backgroundColor: AppColors.surface,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Container(
                  color: AppColors.card,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: ScreenHeader(
                    title: '$number · ${review.title.of(lang)}',
                    subtitle: status == AppStatus.draft
                        ? l.reviewSub
                        : '${statusLabel(status, l)} · ${l.submittedReadOnly}',
                    onBack: () => context.pop(),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    children: [
                      for (final s in reviewable) ...[
                        _SectionSummary(section: s, number: config.indexOf(s.id) + 1, journey: j),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
                if (status == AppStatus.draft || status == AppStatus.needsCorrection)
                  BottomBar(
                    child: PrimaryButton(
                      label: status == AppStatus.draft ? l.submitApplication : l.resubmit,
                      loading: state.busy,
                      onPressed: (canSubmit || canResubmit)
                          ? () => _submit(context, resubmit: status == AppStatus.needsCorrection)
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionSummary extends StatelessWidget {
  const _SectionSummary({required this.section, required this.number, required this.journey});

  final SectionConfig section;
  final int number;
  final JourneySnapshot journey;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final st = journey.section(section.id);
    final editable = canEditSection(journey.app, journey.statusOf(section.id));
    final isSentBack = st?.status == SectionStatus.sentBack;
    return AppCard(
      border: isSentBack ? Border.all(color: AppColors.error, width: 1.5) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(section.title.of(lang), style: AppText.body(15, weight: FontWeight.w600))),
              if (isSentBack) Pill(l.sentBack, background: AppColors.errorTint, foreground: AppColors.errorText),
              if (editable)
                LinkButton(label: l.edit, onPressed: () => context.push(sectionRoute(journey.app.id, section))),
            ],
          ),
          if (isSentBack && st?.evaluatorMessage != null) ...[
            const SizedBox(height: 4),
            Text('“${st!.evaluatorMessage}”', style: AppText.body(13, color: AppColors.errorText)),
          ],
          if (section.kind == SectionKind.documents)
            _row(
              l.docsAdded(
                section.documents.where((d) => journey.document(d.type) != null).length,
                section.documents.length,
              ),
              null,
            )
          else
            for (final q in section.questions) _answerRow(context, q, journey.answer(q.id)),
        ],
      ),
    );
  }

  Widget _row(String label, String? value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: AppText.body(13, color: AppColors.muted))),
        if (value != null)
          Flexible(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppText.body(13, weight: bold ? FontWeight.w600 : FontWeight.w400),
            ),
          ),
      ],
    ),
  );

  /// Every answer in the same box: label and how it was given, then the
  /// answer (spoken: original words + English; typed / selected: the value).
  Widget _answerRow(BuildContext context, QuestionConfig q, Answer? a) {
    final l = context.l10n;
    final lang = context.lang;
    final done = a != null && a.isDone;
    final spoken = done && a.isVoice;
    final manual = q.inputType == InputType.chips || q.inputType == InputType.picker;
    final shown = answerDisplay(q, a, lang);
    final Pill? tag = !done
        ? null
        : spoken
        ? Pill(
            l.spokenIn(languageName(a.answerLanguage, l)),
            background: AppColors.primaryTint,
            foreground: AppColors.primary,
            fontSize: 11,
            radius: 8,
          )
        : Pill(manual ? l.selectedLabel : l.typedLabel, fontSize: 11, radius: 8);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(q.shortLabel.of(lang), style: AppText.body(12, color: AppColors.muted))),
                ?tag,
              ],
            ),
            const SizedBox(height: 4),
            if (spoken) ...[
              Text(a.transcript ?? '', style: AppText.devanagari(14)),
              Text(a.translation ?? '', style: AppText.body(13, weight: FontWeight.w500)),
            ] else ...[
              if (done && (a.transcript ?? '').isNotEmpty)
                Text(l.editedFromSpoken(a.transcript!), style: AppText.body(12, color: AppColors.muted)),
              Text(
                shown ?? l.notAnswered,
                style: shown == null
                    ? AppText.body(13, color: AppColors.muted)
                    : AppText.body(14, weight: q.id == 'loan_amount' ? FontWeight.w700 : FontWeight.w500),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 12),
            Text(l.readyToSubmit, style: AppText.heading(22)),
            const SizedBox(height: 12),
            Text(l.submitBody, style: AppText.body(15, color: AppColors.muted, height: 1.5)),
            const SizedBox(height: 16),
            PrimaryButton(label: l.yesSubmit, onPressed: () => Navigator.pop(context, true)),
            const SizedBox(height: 4),
            SizedBox(
              height: 48,
              child: LinkButton(label: l.goBackCheck, fontSize: 15, onPressed: () => Navigator.pop(context, false)),
            ),
          ],
        ),
      ),
    );
  }
}
