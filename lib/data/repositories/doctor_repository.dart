import '../local/json_store.dart';
import '../models/doctor.dart';
import '../models/tombstone.dart';
import '../remote/firestore_user_collection.dart';
import 'synced_repository.dart';

/// Doctors of the user: local file `doctorJsonFile.json`
/// + Firestore `doctors/<email>/userDoctors`.
class DoctorRepository extends SyncedRepository<Doctor> {
  DoctorRepository({super.online})
      : super(
          local: JsonStore<Doctor>(
            fileName: 'doctorJsonFile.json',
            fromJson: Doctor.fromJson,
            toJson: (d) => d.toJson(),
            ownerOf: (d) => d.owner,
            keyOf: (d) => d.id,
          ),
          tombstones: JsonStore<Tombstone>(
            fileName: 'doctorsDeleted.json',
            fromJson: Tombstone.fromJson,
            toJson: (t) => t.toJson(),
            ownerOf: (t) => t.owner,
            keyOf: (t) => t.id,
          ),
          remote: () => FirestoreUserCollection<Doctor>(
            root: 'doctors',
            sub: 'userDoctors',
            toMap: (d) => d.toFirestore(),
            fromMap: Doctor.fromFirestore,
            docIdOf: (d) => '${d.id}',
          ),
        );
}
