import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/utils/wire_enum.dart';
import '../../documents/domain/document.dart';
import '../domain/entities/loan_config.dart';

/// Parses `assets/config/<loanType>.json` once and caches the result.
class QuestionConfigLoader {
  final Map<String, LoanConfig> _cache = {};

  Future<LoanConfig> load(String loanType) async {
    final cached = _cache[loanType];
    if (cached != null) return cached;
    final raw = await rootBundle.loadString('assets/config/${loanType}_loan.json');
    return _cache[loanType] = parse(jsonDecode(raw) as Map<String, dynamic>);
  }

  LoanConfig parse(Map<String, dynamic> json) {
    final sections = (json['sections'] as List)
        .cast<Map<String, dynamic>>()
        .map(_section)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    return LoanConfig(
      loanType: json['loanType'] as String,
      version: json['version'] as int,
      destination: _text((json['destination'] as Map)['label']),
      sections: sections,
    );
  }

  SectionConfig _section(Map<String, dynamic> s) {
    final id = s['id'] as String;
    final questions = ((s['questions'] as List?) ?? const [])
        .cast<Map<String, dynamic>>()
        // `"enabled": false` switches a question off without deleting it.
        .where((q) => q['enabled'] != false)
        .map((q) => _question(q, id))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    return SectionConfig(
      id: id,
      order: s['order'] as int,
      kind: SectionKind.values.byName(s['kind'] as String),
      title: _text(s['title']),
      whyWeAsk: _text(s['whyWeAsk']),
      estimatedMinutes: (s['estimatedMinutes'] as int?) ?? 1,
      questions: questions,
      documents: ((s['documents'] as List?) ?? const [])
          .cast<Map<String, dynamic>>()
          .map(_document)
          .toList(),
    );
  }

  QuestionConfig _question(Map<String, dynamic> q, String sectionId) {
    final v = (q['validation'] as Map<String, dynamic>?) ?? const {};
    return QuestionConfig(
      id: q['id'] as String,
      sectionId: sectionId,
      order: q['order'] as int,
      label: _text(q['label']),
      shortLabel: _text(q['shortLabel'] ?? q['label']),
      hint: q['hint'] == null ? null : _text(q['hint']),
      answeredBy: AnsweredBy.values.byName(q['answeredBy'] as String),
      inputType: InputType.values.byName(q['inputType'] as String),
      voiceMode: _maybe(VoiceMode.values, q['voiceMode']),
      pickerType: _maybe(PickerType.values, q['pickerType']),
      options: ((q['options'] as List?) ?? const [])
          .cast<Map<String, dynamic>>()
          .map((o) => ChoiceOption(value: o['value'] as String, label: _text(o['label'])))
          .toList(),
      required: (q['required'] as bool?) ?? false,
      validation: Validation(
        minLength: v['minLength'] as int?,
        maxLength: v['maxLength'] as int?,
        min: v['min'] as int?,
        max: v['max'] as int?,
        format: _maybe(KeypadFormat.values, v['format']),
        yearsFrom: v['yearsFrom'] as int?,
        yearsTo: v['yearsTo'] as int?,
      ),
    );
  }

  DocumentConfig _document(Map<String, dynamic> d) => DocumentConfig(
    type: byWire(DocType.values, d['type'] as String),
    required: (d['required'] as bool?) ?? false,
    reusable: (d['reusable'] as bool?) ?? false,
    title: _text(d['title']),
    hint: _text(d['hint']),
    why: _text(d['why']),
  );

  LocalizedText _text(Object? m) {
    final map = (m as Map?) ?? const {};
    return LocalizedText(
      en: (map['en'] as String?) ?? '',
      hi: (map['hi'] as String?) ?? '',
    );
  }

  T? _maybe<T extends Enum>(List<T> values, Object? name) =>
      name == null ? null : values.byName(name as String);
}
