/// Contract for records that live both in the local JSON files and in
/// Firestore, and are kept in step by [SyncedRepository].
///
/// * [owner] – e-mail of the user the record belongs to.
/// * [updatedAt] – milliseconds since epoch of the last local change.
///   Used to decide which side wins when both changed.
/// * [dirty] – true while a local change has not reached Firestore yet.
///   Stored only in the local file, never uploaded.
abstract class Syncable<T> {
  int get id;
  String get owner;
  int get updatedAt;
  bool get dirty;

  /// Copy marked as changed locally at [timestampMs].
  T touched(int timestampMs);

  /// Copy marked as in step with Firestore.
  T synced();
}
