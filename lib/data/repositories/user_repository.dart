import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/connectivity.dart';
import '../local/json_store.dart';
import '../models/user_profile.dart';

/// Profile of the user: local `userJsonFile.json` + Firestore `users`.
///
/// Documents in `users` have generated ids (created with `.add()` at
/// registration), so a profile is found by its stored id or by `email`.
class UserRepository {
  UserRepository({FirebaseFirestore? firestore, Future<bool> Function()? online})
      : _firestore = firestore,
        _online = online ?? isOnline;

  final FirebaseFirestore? _firestore;
  final Future<bool> Function() _online;
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');

  final JsonStore<UserProfile> local = JsonStore<UserProfile>(
    fileName: 'userJsonFile.json',
    fromJson: UserProfile.fromJson,
    toJson: (u) => u.toJson(),
    ownerOf: (u) => u.email,
    keyOf: (u) => u.email,
  );

  Future<UserProfile?> localProfile(String email) => local.find(email, email);

  /// Creates the Firestore document at registration.
  Future<UserProfile> createRemote({
    required String email,
    required String userName,
    required String passwordHash,
  }) async {
    final doc = await _users.add({
      'userName': userName,
      'email': email,
      'password': passwordHash,
      'name': null,
      'surname': null,
      'gender': null,
      'birthday': Timestamp.now(),
      'imagePath': null,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
    final profile = UserProfile(
      email: email,
      firebaseKey: doc.id,
      birthday: DateTime.now(),
      userName: userName,
      passwordHash: passwordHash,
    );
    await local.upsert(profile);
    return profile;
  }

  /// Downloads the profile of [email] (null when there is none).
  Future<UserProfile?> fetchRemote(String email) async {
    final snapshot = await _users.where('email', isEqualTo: email).get();
    if (snapshot.docs.isEmpty) return null;
    // If there is more than one, prefer the most recently updated.
    final docs = snapshot.docs.toList()
      ..sort((a, b) => ((b.data()['updatedAt'] as num?) ?? 0)
          .compareTo((a.data()['updatedAt'] as num?) ?? 0));
    final doc = docs.first;
    final d = doc.data();
    final birthday = d['birthday'];
    return UserProfile(
      email: email,
      firebaseKey: doc.id,
      birthday: birthday is Timestamp ? birthday.toDate() : DateTime(2000),
      userName: d['userName'] as String? ?? '',
      passwordHash: d['password'] as String? ?? '',
      name: d['name'] as String? ?? '',
      surname: d['surname'] as String? ?? '',
      gender: d['gender'] as String? ?? '',
      imagePath: (d['imagePath'] as String?)?.isNotEmpty == true
          ? d['imagePath'] as String
          : UserProfile.defaultImage,
      updatedAt: (d['updatedAt'] as num?)?.toInt() ?? 0,
    );
  }

  /// Saves a profile edit locally and uploads it when possible.
  Future<UserProfile> save(UserProfile profile) async {
    final changed = profile.copyWith(
        updatedAt: DateTime.now().millisecondsSinceEpoch, dirty: true);
    await local.upsert(changed);
    return await _tryPush(changed) ?? changed;
  }

  /// Merges local and remote profile; the newer dirty local edit wins.
  Future<UserProfile?> sync(String email) async {
    final mine = await localProfile(email);
    if (!await _online()) return mine;
    final remote = await fetchRemote(email);
    if (remote == null) return mine;
    if (mine != null && mine.dirty && mine.updatedAt >= remote.updatedAt) {
      return await _tryPush(mine) ?? mine;
    }
    // The local hash (set at the last online login) is authoritative: the
    // Firestore copy is not updated by "forgot password", so it can be old.
    final localHash = mine?.passwordHash ?? '';
    final merged = remote.copyWith(
      passwordHash: localHash.isNotEmpty ? localHash : remote.passwordHash,
      dirty: false,
    );
    await local.upsert(merged);
    return merged;
  }

  /// Stores the hash used by the offline login.
  Future<void> rememberPassword(String email, String passwordHash) async {
    final existing = await localProfile(email);
    if (existing == null) return;
    await local.upsert(existing.copyWith(passwordHash: passwordHash));
  }

  Future<void> deleteAllFor(String email, {bool remote = true}) async {
    if (remote) {
      final snapshot = await _users.where('email', isEqualTo: email).get();
      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
    }
    await local.remove(email, email);
  }

  Future<UserProfile?> _tryPush(UserProfile profile) async {
    if (!await _online()) return null;
    try {
      var key = profile.firebaseKey;
      if (key.isEmpty) {
        final existing = await fetchRemote(profile.email);
        key = existing?.firebaseKey ?? '';
      }
      final data = {
        'email': profile.email,
        'userName': profile.userName,
        'name': profile.name,
        'surname': profile.surname,
        'gender': profile.gender,
        'imagePath': profile.imagePath,
        'birthday': Timestamp.fromDate(profile.birthday),
        'updatedAt': profile.updatedAt,
      };
      if (key.isEmpty) {
        key = (await _users.add(data)).id;
      } else {
        await _users.doc(key).set(data, SetOptions(merge: true));
      }
      final clean = profile.copyWith(firebaseKey: key, dirty: false);
      await local.upsert(clean);
      return clean;
    } catch (e) {
      log('Profile upload failed, will retry: $e');
      return null;
    }
  }
}
