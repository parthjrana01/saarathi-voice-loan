import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../features/session/domain/entities/user.dart';
import 'select_tile.dart';

/// English / हिन्दी tiles, plus a disabled "More · Coming soon" tile.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.showComingSoon = false,
  });

  final String selected;
  final ValueChanged<String> onSelected;
  final bool showComingSoon;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget tile(String code, String name, TextStyle style) {
      final on = selected == code;
      return Expanded(
        child: SelectTile(
          height: 64,
          selected: on,
          onTap: () => onSelected(code),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(name, style: style),
              Text(
                on ? l.selected : (code == 'en' ? 'English' : 'Hindi'),
                style: AppText.body(
                  12,
                  color: on ? AppColors.primary : AppColors.muted,
                  weight: on ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        tile('en', 'English', AppText.body(16, weight: FontWeight.w600)),
        const SizedBox(width: 8),
        tile('hi', 'हिन्दी', AppText.devanagari(17, weight: FontWeight.w600)),
        if (showComingSoon) ...[
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              enabled: false,
              child: DashedBox(
                height: 64,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.more, style: AppText.label(14)),
                    Text(l.comingSoon, style: AppText.body(12, color: AppColors.muted)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Speak / Type tiles.
class AnswerModePicker extends StatelessWidget {
  const AnswerModePicker({super.key, required this.selected, required this.onSelected});

  final AnswerMode selected;
  final ValueChanged<AnswerMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget tile(AnswerMode mode, IconData icon, String label) {
      final on = selected == mode;
      return Expanded(
        child: SelectTile(
          selected: on,
          onTap: () => onSelected(mode),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: on ? AppColors.primary : AppColors.ink),
              const SizedBox(width: 8),
              Text(label, style: AppText.body(15, weight: FontWeight.w600)),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        tile(AnswerMode.voice, Icons.mic_none, l.speak),
        const SizedBox(width: 8),
        tile(AnswerMode.typed, Icons.keyboard_outlined, l.type),
      ],
    );
  }
}
