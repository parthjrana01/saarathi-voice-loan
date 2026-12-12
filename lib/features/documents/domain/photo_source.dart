/// Camera or gallery picker; returns a temporary file path or null if the
/// borrower cancelled. Throws on platform errors.
abstract class PhotoSource {
  Future<String?> pick({required bool camera});
}
