import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/basics.dart';
import '../../activity/presentation/activity_text.dart';
import '../../journey/presentation/journey_text.dart';
import '../../session/domain/entities/user.dart';
import '../../session/presentation/session_cubit.dart';
import '../domain/watch_queue.dart';
import 'queue_cubit.dart';

class EvaluatorQueueScreen extends StatelessWidget {
  const EvaluatorQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final session = context.read<SessionCubit>();
    final role = context.select<SessionCubit, Role?>((c) => c.state.role);
    final approver = role == Role.approver;
    return BlocBuilder<EvaluatorQueueCubit, QueueState>(
      builder: (context, state) {
        final items = approver ? state.toApprove : state.toVerify;
        return Scaffold(
          backgroundColor: AppColors.surface,
          body: Column(
            children: [
              Container(
                color: AppColors.ink,
                padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 20, 20, 18),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.evaluator, style: AppText.body(12, color: AppColors.navyText)),
                              Text(l.yourQueue, style: AppText.heading(22, color: Colors.white)),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: session.logout,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(44, 36),
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: AppColors.navyLine),
                            shape: const StadiumBorder(),
                            textStyle: AppText.body(13, weight: FontWeight.w600),
                          ),
                          child: Text(l.logout),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.navyMid,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _Tab(
                            label: l.tabVerifier(state.toVerify.length),
                            selected: !approver,
                            onTap: () => session.selectRole(Role.verifier),
                          ),
                          const SizedBox(width: 4),
                          _Tab(
                            label: l.tabApprover(state.toApprove.length),
                            selected: approver,
                            onTap: () => session.selectRole(Role.approver),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      approver ? l.waitingApproval : l.waitingVerification,
                      style: AppText.label(13),
                    ),
                    const SizedBox(height: 10),
                    if (state.loading)
                      const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                    else if (items.isEmpty)
                      AppCard(
                        padding: const EdgeInsets.all(20),
                        child: Text(l.queueEmpty, style: AppText.body(14, color: AppColors.muted)),
                      )
                    else
                      for (final item in items) ...[
                        _QueueCard(item: item, approver: approver),
                        const SizedBox(height: 10),
                      ],
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(l.queueFooter, style: AppText.body(12, color: AppColors.muted, height: 1.5)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          child: InkWell(
            borderRadius: BorderRadius.circular(9),
            onTap: onTap,
            child: SizedBox(
              height: 44,
              child: Center(
                child: Text(
                  label,
                  style: AppText.body(14, weight: FontWeight.w600, color: selected ? AppColors.ink : AppColors.navyTab),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QueueCard extends StatelessWidget {
  const _QueueCard({required this.item, required this.approver});

  final QueueItem item;
  final bool approver;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final app = item.app;
    final ago = timeAgo(item.sinceMs, l);
    final (pillText, pillBg, pillFg) = approver
        ? (statusLabel(app.status, l), AppColors.successTint, AppColors.successText)
        : item.resubmitted
        ? (l.statusResubmitted, AppColors.primaryTint, AppColors.primary)
        : (l.statusSubmitted, AppColors.primaryTint, AppColors.primary);
    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: () => context.push(approver ? '/evaluator/approve/${app.id}' : '/evaluator/verify/${app.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.borrowerName, style: AppText.body(16, weight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      ['#${app.displayNo}', l.overviewTitle, ?item.course].join(' · '),
                      style: AppText.body(12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              Pill(pillText, background: pillBg, foreground: pillFg),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (item.changedSections.isNotEmpty)
                Pill(
                  l.sectionsChanged(item.changedSections.length),
                  background: AppColors.errorTint,
                  foreground: AppColors.errorText,
                ),
              if (item.voiceCount > 0)
                Pill(
                  l.spokenAnswers(item.voiceCount),
                  background: AppColors.saffronTint,
                  foreground: AppColors.saffronText,
                ),
              if (item.languages.isNotEmpty) Pill(item.languages.map((c) => languageName(c, l)).join(', ')),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            approver ? l.verifiedAgo(ago) : (item.resubmitted ? l.resubmittedAgo(ago) : l.submittedAgo(ago)),
            style: AppText.body(12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
