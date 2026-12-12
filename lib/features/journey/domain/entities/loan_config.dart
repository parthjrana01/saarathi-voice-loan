import '../../../documents/domain/document.dart';

class LocalizedText {
  const LocalizedText({required this.en, required this.hi});
  final String en;
  final String hi;

  String of(String lang) => lang == 'hi' && hi.isNotEmpty ? hi : en;
}

enum SectionKind { questions, documents, review }

enum InputType { voice, chips, keypad, picker }

enum VoiceMode { translate, translit }

enum AnsweredBy { student, parent }

enum PickerType { date, month }

enum KeypadFormat { inr, mobile }

class ChoiceOption {
  const ChoiceOption({required this.value, required this.label});
  final String value;
  final LocalizedText label;
}

class Validation {
  const Validation({
    this.minLength,
    this.maxLength,
    this.min,
    this.max,
    this.format,
    this.yearsFrom,
    this.yearsTo,
  });

  final int? minLength;
  final int? maxLength;
  final int? min;
  final int? max;
  final KeypadFormat? format;

  /// Picker range as whole years relative to today (negative = past).
  final int? yearsFrom;
  final int? yearsTo;
}

class QuestionConfig {
  const QuestionConfig({
    required this.id,
    required this.sectionId,
    required this.order,
    required this.label,
    this.hint,
    required this.shortLabel,
    required this.answeredBy,
    required this.inputType,
    this.voiceMode,
    this.pickerType,
    this.options = const [],
    required this.required,
    this.validation = const Validation(),
  });

  final String id;
  final String sectionId;
  final int order;
  final LocalizedText label;
  final LocalizedText shortLabel;

  /// Example answer under the question, e.g. "B.Tech, MBA" (optional).
  final LocalizedText? hint;
  final AnsweredBy answeredBy;
  final InputType inputType;
  final VoiceMode? voiceMode;
  final PickerType? pickerType;
  final List<ChoiceOption> options;
  final bool required;
  final Validation validation;

  bool get isVoice => inputType == InputType.voice;

  /// Derived, never stored: `assets/audio/<lang>/<questionId>.mp3`.
  String audioAsset(String lang) => 'assets/audio/$lang/$id.mp3';

  ChoiceOption? option(String? value) {
    for (final o in options) {
      if (o.value == value) return o;
    }
    return null;
  }
}

class DocumentConfig {
  const DocumentConfig({
    required this.type,
    required this.required,
    required this.reusable,
    required this.title,
    required this.hint,
    required this.why,
  });

  final DocType type;
  final bool required;
  final bool reusable;
  final LocalizedText title;
  final LocalizedText hint;
  final LocalizedText why;
}

class SectionConfig {
  const SectionConfig({
    required this.id,
    required this.order,
    required this.kind,
    required this.title,
    required this.whyWeAsk,
    required this.estimatedMinutes,
    this.questions = const [],
    this.documents = const [],
  });

  final String id;
  final int order;
  final SectionKind kind;
  final LocalizedText title;
  final LocalizedText whyWeAsk;
  final int estimatedMinutes;
  final List<QuestionConfig> questions;
  final List<DocumentConfig> documents;

  List<QuestionConfig> get requiredQuestions =>
      questions.where((q) => q.required).toList();
}

class LoanConfig {
  const LoanConfig({
    required this.loanType,
    required this.version,
    required this.destination,
    required this.sections,
  });

  final String loanType;
  final int version;
  final LocalizedText destination;

  /// Sorted by order: the journey order and the progress checkpoints.
  final List<SectionConfig> sections;

  SectionConfig section(String id) => sections.firstWhere((s) => s.id == id);

  int indexOf(String sectionId) =>
      sections.indexWhere((s) => s.id == sectionId);

  SectionConfig? after(String sectionId) {
    final i = indexOf(sectionId);
    return i >= 0 && i + 1 < sections.length ? sections[i + 1] : null;
  }

  List<SectionConfig> get questionSections =>
      sections.where((s) => s.kind == SectionKind.questions).toList();

  /// Sections an evaluator reviews: questions and documents.
  List<SectionConfig> get reviewableSections =>
      sections.where((s) => s.kind != SectionKind.review).toList();

  SectionConfig get documentsSection =>
      sections.firstWhere((s) => s.kind == SectionKind.documents);

  SectionConfig get reviewSection =>
      sections.firstWhere((s) => s.kind == SectionKind.review);

  Iterable<QuestionConfig> get allQuestions =>
      sections.expand((s) => s.questions);

  QuestionConfig? question(String id) {
    for (final q in allQuestions) {
      if (q.id == id) return q;
    }
    return null;
  }
}
