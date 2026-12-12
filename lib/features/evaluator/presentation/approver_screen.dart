import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/basics.dart';
import '../../../shared/widgets/buttons.dart';
import '../../activity/presentation/activity_timeline.dart';
import '../../journey/domain/entities/application.dart';
import '../../journey/domain/usecases/journey_snapshot.dart';
import '../../journey/presentation/journey_text.dart';
import 'approver_cubit.dart';

class ApproverScreen extends StatelessWidget {
  const ApproverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocConsumer<ApproverCubit, ApproverState>(
      listenWhen: (a, b) => a.noticeSeq != b.noticeSeq,
      listener: (context, s) => switch (s.notice) {
        ApproverNotice.done => context.pop(),
        ApproverNotice.failed => showSnack(context, l.somethingWrong),
        null => null,
      },
      builder: (context, s) {
        final j = s.journey;
        if (j == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final cubit = context.read<ApproverCubit>();
        final (bg, fg) = statusColors(j.app.status);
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
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: ScreenHeader(
                    title: '${s.borrowerName} · #${j.app.displayNo}',
                    subtitle: l.approverReadOnly,
                    onBack: () => context.pop(),
                    trailing: [Pill(statusLabel(j.app.status, l), background: bg, foreground: fg)],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    children: [
                      _Summary(journey: j),
                      const SizedBox(height: 10),
                      _SaidVsVerified(journey: j),
                      const SizedBox(height: 10),
                      ActivityTimeline(events: s.events, config: cubit.config),
                    ],
                  ),
                ),
                if (j.app.status == AppStatus.verified)
                  BottomBar(
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlineButtonX(
                            label: l.reject,
                            color: AppColors.error,
                            borderColor: AppColors.error,
                            onPressed: s.busy ? null : () => _reject(context),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PrimaryButton(
                            label: l.approveSanction,
                            fontSize: 15,
                            color: AppColors.success,
                            loading: s.busy,
                            onPressed: cubit.approve,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _reject(BuildContext context) async {
    final cubit = context.read<ApproverCubit>();
    final reason = await showDialog<String>(context: context, builder: (_) => const _RejectDialog());
    if (reason != null && reason.trim().isNotEmpty) await cubit.reject(reason);
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.journey});
  final JourneySnapshot journey;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final config = context.read<ApproverCubit>().config;
    String value(String questionId) {
      final q = config.question(questionId);
      final a = journey.answer(questionId);
      if (q == null || a == null) return '—';
      final verified = a.verifiedValue;
      if (verified != null && verified.isNotEmpty) return formatAnswerValue(q, verified, lang);
      return answerDisplay(q, a, lang) ?? '—';
    }

    final docs = [
      for (final d in config.documentsSection.documents)
        if (journey.document(d.type) != null) d.title.of(lang),
    ];
    Widget cell(String label, String text, {bool big = false}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.body(12, color: AppColors.muted)),
        const SizedBox(height: 2),
        Text(text, style: big ? AppText.heading(18) : AppText.body(14, weight: FontWeight.w600)),
      ],
    );
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: cell(l.loanAsked, value('loan_amount'), big: true)),
              const SizedBox(width: 12),
              Expanded(child: cell(l.coIncome, l.perMonth(value('monthly_income')), big: true)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: cell(l.courseLabel, '${value('course_name')}, ${value('college_name')}')),
              const SizedBox(width: 12),
              Expanded(child: cell(l.documentsLabel, docs.isEmpty ? '—' : docs.join(', '))),
            ],
          ),
        ],
      ),
    );
  }
}

class _SaidVsVerified extends StatelessWidget {
  const _SaidVsVerified({required this.journey});
  final JourneySnapshot journey;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final config = context.read<ApproverCubit>().config;
    final spoken = journey.answers.where((a) => a.isVoice && (a.verifiedValue ?? '').isNotEmpty).toList();
    if (spoken.isEmpty) return const SizedBox.shrink();
    final lastVerified = spoken.map((a) => a.verifiedAt ?? 0).reduce((a, b) => a > b ? a : b);
    Widget row(String left, String right, {TextStyle? leftStyle, TextStyle? rightStyle}) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(left, style: leftStyle)),
        const SizedBox(width: 8),
        Expanded(child: Text(right, style: rightStyle)),
      ],
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.saidVsVerified, style: AppText.body(14, weight: FontWeight.w600)),
          const SizedBox(height: 10),
          row(l.originalCol, l.verifiedCol, leftStyle: AppText.caps(), rightStyle: AppText.caps()),
          for (var i = 0; i < spoken.length; i++) ...[
            if (i > 0) const Divider(height: 20, color: AppColors.border),
            if (i == 0) const SizedBox(height: 8),
            row(
              spoken[i].translation ?? spoken[i].transcript ?? '',
              switch (config.question(spoken[i].questionId)) {
                final q? => formatAnswerValue(q, spoken[i].verifiedValue!, context.lang),
                null => spoken[i].verifiedValue!,
              },
              leftStyle: AppText.body(13),
              rightStyle: AppText.body(13, weight: FontWeight.w500),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            l.verifiedBy(formatTime(fromMs(lastVerified), context.lang)),
            style: AppText.body(12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _RejectDialog extends StatefulWidget {
  const _RejectDialog();

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.rejectReasonTitle, style: AppText.heading(18)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 2,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: l.rejectReasonHint),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        TextButton(
          onPressed: _controller.text.trim().isEmpty ? null : () => Navigator.pop(context, _controller.text),
          child: Text(l.confirmReject, style: const TextStyle(color: AppColors.error)),
        ),
      ],
    );
  }
}
