import '../local/json_store.dart';
import '../models/medicine.dart';
import '../models/tombstone.dart';
import '../remote/firestore_user_collection.dart';
import 'synced_repository.dart';

/// Medicines of the user: local file `medicineCardFile.json`
/// + Firestore `medicine/<email>/userMedicines`.
class MedicineRepository extends SyncedRepository<Medicine> {
  MedicineRepository({super.online})
      : super(
          local: JsonStore<Medicine>(
            fileName: 'medicineCardFile.json',
            fromJson: Medicine.fromJson,
            toJson: (m) => m.toJson(),
            ownerOf: (m) => m.owner,
            keyOf: (m) => m.id,
          ),
          tombstones: JsonStore<Tombstone>(
            fileName: 'medicineDeleted.json',
            fromJson: Tombstone.fromJson,
            toJson: (t) => t.toJson(),
            ownerOf: (t) => t.owner,
            keyOf: (t) => t.id,
          ),
          remote: () => FirestoreUserCollection<Medicine>(
            root: 'medicine',
            sub: 'userMedicines',
            toMap: (m) => m.toFirestore(),
            fromMap: Medicine.fromFirestore,
            docIdOf: (m) => '${m.id}',
          ),
        );

  /// Records that dose [doseIndex] of medicine [id] was taken and returns
  /// the updated medicine (null if it no longer exists).
  ///
  /// Called from the UI and from the notification "take" button, which can
  /// run in a background isolate without Firebase: pass `push: false` there.
  Future<Medicine?> takeDose(String owner, int id, int doseIndex,
      {bool push = true}) {
    return modify(owner, id, (m) {
      if (!m.tracksQuantity || doseIndex < 0 || doseIndex >= m.pillList.length) {
        return m;
      }
      final left = m.sumOfMedicine - m.pillList[doseIndex];
      return m.copyWith(sumOfMedicine: left < 0 ? 0 : left);
    }, push: push);
  }
}
