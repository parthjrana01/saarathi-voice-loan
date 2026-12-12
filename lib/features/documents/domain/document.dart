import 'package:equatable/equatable.dart';

import '../../../core/error/failure.dart';
import '../../../core/utils/wire_enum.dart';

enum DocType implements WireEnum {
  pan('pan'),
  admissionLetter('admission_letter');

  const DocType(this.wire);
  @override
  final String wire;
}

enum DocStatus implements WireEnum {
  uploaded('uploaded'),
  sentBack('sent_back');

  const DocStatus(this.wire);
  @override
  final String wire;
}

class Document extends Equatable {
  const Document({
    required this.id,
    required this.userId,
    required this.applicationId,
    required this.type,
    required this.filePath,
    required this.status,
    required this.uploadedAt,
  });

  final String id;
  final String userId;
  final String applicationId;
  final DocType type;
  final String filePath;
  final DocStatus status;
  final int uploadedAt;

  @override
  List<Object?> get props => [id, type, filePath, status, uploadedAt];
}

abstract class DocumentRepository {
  Stream<List<Document>> watchForApplication(String appId);
  Future<List<Document>> getForApplication(String appId);

  /// The newest PAN this user uploaded on any application whose photo is
  /// still on the device (PAN reuse).
  Future<Document?> latestPanForUser(String userId);

  /// Copies [sourcePath] into app storage and replaces this type's document.
  Future<Result<Document>> save(
    String userId,
    String appId,
    DocType type,
    String sourcePath,
  );
}
