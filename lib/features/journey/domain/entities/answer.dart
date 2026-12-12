import 'package:equatable/equatable.dart';

import '../../../../core/utils/wire_enum.dart';

enum InputMode implements WireEnum {
  typed('typed'),
  voice('voice');

  const InputMode(this.wire);
  @override
  final String wire;
}

enum ProcessingStatus implements WireEnum {
  recording('recording'),
  uploading('uploading'),
  processing('processing'),
  done('done'),
  failed('failed');

  const ProcessingStatus(this.wire);
  @override
  final String wire;

  bool get isPending => this == uploading || this == processing;
}

class Answer extends Equatable {
  const Answer({
    required this.id,
    required this.applicationId,
    required this.questionId,
    required this.inputMode,
    this.value,
    this.transcript,
    this.translation,
    this.answerLanguage,
    this.audioPath,
    required this.status,
    this.errorMessage,
    this.verifiedValue,
    this.verifiedBy,
    this.verifiedAt,
    required this.updatedAt,
  });

  final String id;
  final String applicationId;
  final String questionId;
  final InputMode inputMode;
  final String? value;
  final String? transcript;
  final String? translation;
  final String? answerLanguage;
  final String? audioPath;
  final ProcessingStatus status;
  final String? errorMessage;
  final String? verifiedValue;
  final String? verifiedBy;
  final int? verifiedAt;
  final int updatedAt;

  bool get isDone => status == ProcessingStatus.done;
  bool get isVoice => inputMode == InputMode.voice;

  /// The English-facing value: the typed value, or the translation of speech.
  String? get primaryValue => isVoice ? translation : value;

  @override
  List<Object?> get props => [
    id, inputMode, value, transcript, translation, answerLanguage, audioPath,
    status, errorMessage, verifiedValue, verifiedAt, updatedAt,
  ];
}

class VoicePatch {
  const VoicePatch({
    required this.status,
    this.transcript,
    this.translation,
    this.answerLanguage,
    this.errorMessage,
  });

  final ProcessingStatus status;
  final String? transcript;
  final String? translation;
  final String? answerLanguage;
  final String? errorMessage;
}
