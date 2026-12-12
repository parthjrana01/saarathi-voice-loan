import '../../journey/domain/usecases/section_rules.dart';
import '../../journey/domain/usecases/sync_section_progress.dart';
import '../../journey/presentation/journey_cubit.dart';
import '../domain/document.dart';
import '../domain/photo_source.dart';

class DocumentsCubit extends JourneyCubit {
  DocumentsCubit(
    super.config,
    super.watchJourney,
    super.appId, {
    required this.userId,
    required this._photos,
    required this._documents,
    required this._sync,
  }) {
    _reuseEarlierPan();
  }

  final String userId;
  final PhotoSource _photos;
  final DocumentRepository _documents;
  final SyncSectionProgress _sync;

  /// The PAN slot was pre-filled from an earlier application in this visit.
  bool reusedPan = false;

  /// A reusable PAN from an earlier application pre-fills an empty slot.
  Future<void> _reuseEarlierPan() async {
    final section = config.documentsSection;
    if (!section.documents.any((d) => d.type == DocType.pan && d.reusable)) return;
    final j = await watchJourney.once(appId);
    if (j == null || j.document(DocType.pan) != null) return;
    if (!canEditSection(j.app, j.statusOf(section.id))) return;
    final earlier = await _documents.latestPanForUser(userId);
    if (earlier == null || earlier.applicationId == appId || isClosed) return;
    reusedPan = true;
    final saved = await _documents.save(userId, appId, DocType.pan, earlier.filePath);
    if (saved.isOk) {
      await _sync(appId);
    } else {
      reusedPan = false;
    }
  }

  /// False when the photo could not be taken or saved; true otherwise
  /// (including when the borrower cancelled).
  Future<bool> capture(DocType type, {required bool camera}) => runBusy(() async {
    try {
      final path = await _photos.pick(camera: camera);
      if (path == null) return true;
      if (type == DocType.pan) reusedPan = false;
      final saved = await _documents.save(userId, appId, type, path);
      if (!saved.isOk) return false;
      await _sync(appId);
      return true;
    } catch (_) {
      return false;
    }
  });
}
