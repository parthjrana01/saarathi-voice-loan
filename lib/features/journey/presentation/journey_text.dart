import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../domain/entities/answer.dart';
import '../domain/entities/application.dart';
import '../domain/entities/loan_config.dart';

String statusLabel(AppStatus s, AppLocalizations l) => switch (s) {
  AppStatus.draft => l.statusDraft,
  AppStatus.submitted => l.statusSubmitted,
  AppStatus.needsCorrection => l.statusNeedsCorrection,
  AppStatus.verified => l.statusVerified,
  AppStatus.sanctioned => l.statusSanctioned,
  AppStatus.rejected => l.statusRejected,
};

/// (background, foreground) for the status pill.
(Color, Color) statusColors(AppStatus s) => switch (s) {
  AppStatus.draft => (AppColors.saffronTint, AppColors.saffronText),
  AppStatus.submitted => (AppColors.primaryTint, AppColors.primary),
  AppStatus.needsCorrection ||
  AppStatus.rejected => (AppColors.errorTint, AppColors.errorText),
  AppStatus.verified ||
  AppStatus.sanctioned => (AppColors.successTint, AppColors.successText),
};

/// Human-readable answer: option label, ₹ amount, formatted date, or text.
/// Spoken answers show the translation; for chip, picker and keypad questions
/// the verified value once the verifier has set it. Null if not answered yet.
String? answerDisplay(QuestionConfig q, Answer? a, String lang) {
  if (a == null || !a.isDone) return null;
  if (a.isVoice) {
    final verified = a.verifiedValue ?? '';
    if (q.inputType != InputType.voice && verified.isNotEmpty) return formatAnswerValue(q, verified, lang);
    final said = a.translation ?? '';
    return said.isEmpty ? null : said;
  }
  final v = a.value ?? '';
  return v.isEmpty ? null : formatAnswerValue(q, v, lang);
}

String formatAnswerValue(QuestionConfig q, String v, String lang) =>
    switch (q.inputType) {
      InputType.chips => q.option(v)?.label.of(lang) ?? v,
      InputType.keypad =>
        q.validation.format == KeypadFormat.inr ? '₹ ${formatInr(v)}' : v,
      InputType.picker =>
        q.pickerType == PickerType.month ? formatMonth(v, lang) : formatDate(v, lang),
      InputType.voice => v,
    };

/// 'hi-IN' -> Hindi, in the UI language.
String languageName(String? code, AppLocalizations l) {
  final base = (code ?? '').split('-').first;
  return switch (base) {
    'hi' => l.langHindi,
    'en' => l.langEnglish,
    'gu' => l.langGujarati,
    'mr' => l.langMarathi,
    'bn' => l.langBengali,
    'ta' => l.langTamil,
    'te' => l.langTelugu,
    'kn' => l.langKannada,
    'ml' => l.langMalayalam,
    'pa' => l.langPunjabi,
    'od' || 'or' => l.langOdia,
    _ => code ?? '',
  };
}
