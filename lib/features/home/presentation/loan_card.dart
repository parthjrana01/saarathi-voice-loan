import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/injection.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/basics.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/chariot_progress.dart';
import '../../activity/domain/activity.dart';
import '../../activity/presentation/activity_text.dart';
import '../../journey/domain/entities/application.dart';
import '../../journey/domain/entities/loan_config.dart';
import '../../journey/domain/usecases/journey_snapshot.dart';
import '../../journey/domain/usecases/progress.dart';
import '../../journey/presentation/journey_text.dart';

/// One loan application: status, headline, chariot, last activity and the
/// next action. Used on Home (latest) and in Account → My loans (all).
class LoanCard extends StatelessWidget {
  const LoanCard({super.key, required this.journey, this.lastEvent});

  final JourneySnapshot journey;
  final ActivityEvent? lastEvent;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final config = sl<LoanConfig>();
    final j = journey;
    final app = j.app;
    final progress = computeProgress(config, j);
    final (bg, fg) = statusColors(app.status);
    // Static ("your college"): a spoken college name can be long or messy.
    final dest = config.destination.of(lang);
    final headline = switch (app.status) {
      AppStatus.draft when progress.percent < 5 => l.headlineStart(dest),
      AppStatus.draft when progress.percent < 50 => l.headlineOnWay(dest),
      AppStatus.draft when progress.percent < 85 => l.headlineHalfway(dest),
      AppStatus.draft => l.headlineAlmost(dest),
      AppStatus.submitted => l.headlineSubmitted,
      AppStatus.needsCorrection => l.headlineNeedsCorrection,
      AppStatus.verified => l.headlineVerified,
      AppStatus.sanctioned => l.headlineSanctioned,
      AppStatus.rejected => l.headlineRejected,
    };
    final action = switch (app.status) {
      AppStatus.draft => l.actContinue,
      AppStatus.needsCorrection => l.actFixNow,
      _ => l.actView,
    };
    final event = lastEvent;
    return AppCard(
      padding: const EdgeInsets.all(20),
      radius: AppRadius.cardLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.loanCardTitle(app.displayNo), style: AppText.label(13))),
              Pill(statusLabel(app.status, l), background: bg, foreground: fg),
            ],
          ),
          const SizedBox(height: 14),
          Text(headline, style: AppText.heading(20).copyWith(height: 1.2)),
          if (app.status == AppStatus.rejected && app.decisionReason != null) ...[
            const SizedBox(height: 6),
            Text(l.rejectedReason(app.decisionReason!), style: AppText.body(14, color: AppColors.muted)),
          ],
          const SizedBox(height: 14),
          ChariotProgress(
            steps: config.sections.length,
            completed: progress.completedSteps,
            current: progress.currentStep,
            semanticLabel: l.percentComplete(progress.percent),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l.percentComplete(progress.percent), style: AppText.body(13, weight: FontWeight.w600)),
              if (app.status == AppStatus.draft)
                Text(l.minutesLeft(progress.minutesLeft), style: AppText.body(13, color: AppColors.muted)),
            ],
          ),
          if (event != null) ...[
            const SizedBox(height: 14),
            InfoStrip(
              icon: Icons.schedule,
              background: AppColors.surface,
              foreground: AppColors.muted,
              iconColor: AppColors.muted,
              text: l.lastActivity(
                describeActivity(event, config, l, lang),
                timeAgo(event.createdAt, l),
              ),
            ),
          ],
          const SizedBox(height: 14),
          PrimaryButton(
            label: action,
            onPressed: () => context.push('/application/${app.id}'),
          ),
        ],
      ),
    );
  }
}
