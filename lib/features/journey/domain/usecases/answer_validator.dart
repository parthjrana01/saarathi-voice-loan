import '../entities/loan_config.dart';

enum AnswerError { tooShort, tooLong, belowMin, aboveMax, invalidMobile }

/// Checks a non-empty raw value against the question's `validation` block.
AnswerError? validateAnswer(QuestionConfig q, String raw) {
  final v = q.validation;
  final text = raw.trim();
  switch (q.inputType) {
    case InputType.voice:
      if (v.minLength != null && text.length < v.minLength!) {
        return AnswerError.tooShort;
      }
      if (v.maxLength != null && text.length > v.maxLength!) {
        return AnswerError.tooLong;
      }
    case InputType.keypad:
      if (v.format == KeypadFormat.mobile) {
        return RegExp(r'^[6-9]\d{9}$').hasMatch(text)
            ? null
            : AnswerError.invalidMobile;
      }
      final n = int.tryParse(text);
      if (n == null) return AnswerError.belowMin;
      if (v.min != null && n < v.min!) return AnswerError.belowMin;
      if (v.max != null && n > v.max!) return AnswerError.aboveMax;
    case InputType.chips:
    case InputType.picker:
      break;
  }
  return null;
}
