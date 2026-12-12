import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/basics.dart';
import '../../../../shared/widgets/brand.dart';
import '../../domain/entities/loan_config.dart';

/// Guide avatar and the question bubble (UI language first, the other below).
class QuestionPrompt extends StatelessWidget {
  const QuestionPrompt({super.key, required this.question, this.guide, this.actions = const []});

  final QuestionConfig question;

  /// Replaces the static avatar (the talking guide on the question screen).
  final Widget? guide;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final other = lang == 'hi' ? 'en' : 'hi';
    final primary = question.label.of(lang);
    final secondary = question.label.of(other);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        guide ?? const GuideAvatar(),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (question.answeredBy == AnsweredBy.parent) ...[
                  Pill(
                    context.l10n.askParent,
                    background: AppColors.saffronTint,
                    foreground: AppColors.saffronText,
                  ),
                  const SizedBox(height: 8),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    primary,
                    style: lang == 'hi'
                        ? AppText.devanagari(18, weight: FontWeight.w600)
                        : AppText.body(18, weight: FontWeight.w600),
                  ),
                ),
                if (secondary != primary) ...[
                  const SizedBox(height: 6),
                  Text(secondary, style: AppText.body(13, color: AppColors.muted)),
                ],
                if (question.hint case final hint?) ...[
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lightbulb_outline, size: 16, color: AppColors.saffronText),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          hint.of(lang),
                          style: AppText.body(13, weight: FontWeight.w500, color: AppColors.saffronText),
                        ),
                      ),
                    ],
                  ),
                ],
                ...actions,
              ],
            ),
          ),
        ),
      ],
    );
  }
}
