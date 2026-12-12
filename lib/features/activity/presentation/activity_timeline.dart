import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/basics.dart';
import '../../journey/domain/entities/loan_config.dart';
import '../domain/activity.dart';
import 'activity_text.dart';

/// Milestones only: per-answer saves would drown the story.
const _milestones = {
  ActivityType.submitted: AppColors.primary,
  ActivityType.sectionSentBack: AppColors.saffron,
  ActivityType.resubmitted: AppColors.primary,
  ActivityType.verified: AppColors.success,
  ActivityType.sanctioned: AppColors.success,
  ActivityType.rejected: AppColors.error,
};

class ActivityTimeline extends StatelessWidget {
  const ActivityTimeline({super.key, required this.events, required this.config});

  /// Newest first.
  final List<ActivityEvent> events;
  final LoanConfig config;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final shown = events.where((e) => _milestones.containsKey(e.type));
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.activityTitle, style: AppText.body(14, weight: FontWeight.w600)),
          for (final e in shown)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: _milestones[e.type], shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(describeActivity(e, config, l, lang), style: AppText.body(13))),
                  const SizedBox(width: 8),
                  Text(
                    formatTime(fromMs(e.createdAt), lang),
                    style: AppText.body(12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
