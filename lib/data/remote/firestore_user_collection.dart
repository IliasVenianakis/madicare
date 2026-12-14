import 'package:cloud_firestore/cloud_firestore.dart';

/// Generic access to a per-user sub-collection in Firestore:
/// `<root>/<user e-mail>/<sub>/<record id>`.
///
/// Used for `medicine/<email>/userMedicines` and `doctors/<email>/userDoctors`,
/// the layout the clinician website reads.
class FirestoreUserCollection<T> {
  FirestoreUserCollection({
    required this.root,
    required this.sub,
    required this.toMap,
    required this.fromMap,
    required this.docIdOf,
    FirebaseFirestore? firestore,
  }) : _firestore = firestore;

  final String root;
  final String sub;
  final Map<String, dynamic> Function(T item) toMap;
  final T Function(Map<String, dynamic> data, String owner) fromMap;
  final String Function(T item) docIdOf;

  // Resolved lazily: a background isolate may not have Firebase initialised.
  final FirebaseFirestore? _firestore;
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _collection(String owner) =>
      _db.collection(root).doc(owner).collection(sub);

  Future<List<T>> fetchAll(String owner) async {
    final snapshot = await _collection(owner).get();
    return snapshot.docs.map((doc) => fromMap(doc.data(), owner)).toList();
  }

  Future<void> put(String owner, T item) =>
      _collection(owner).doc(docIdOf(item)).set(toMap(item));

  Future<void> delete(String owner, String docId) =>
      _collection(owner).doc(docId).delete();

  /// Deletes every document of [owner] and then the parent document
  /// (Firestore does not delete sub-collections automatically).
  Future<void> deleteAll(String owner) async {
    final snapshot = await _collection(owner).get();
    final batch = _db.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_db.collection(root).doc(owner));
    await batch.commit();
  }
}
