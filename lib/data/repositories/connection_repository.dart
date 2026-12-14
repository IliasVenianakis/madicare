import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/connectivity.dart';
import '../models/doctor.dart';

/// Keeps the Firestore `UserDoctorConnection` document in step with the
/// user's doctors. The clinician website uses it to find its patients.
///
/// The list of doctor e-mails is derived from the saved doctors, so it can
/// never disagree with them.
class ConnectionRepository {
  ConnectionRepository({FirebaseFirestore? firestore, Future<bool> Function()? online})
      : _firestore = firestore,
        _online = online ?? isOnline;

  final FirebaseFirestore? _firestore;
  final Future<bool> Function() _online;
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  /// Writes the e-mails of [doctors] to the user's connection document,
  /// creating it if needed. Safe to call any number of times.
  Future<void> publish(String userEmail, List<Doctor> doctors) async {
    if (!await _online()) return;
    final mails = doctors
        .map((d) => d.mail.trim())
        .where((m) => m.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    try {
      final collection = _db.collection('UserDoctorConnection');
      final existing =
          await collection.where('userMail', isEqualTo: userEmail).get();
      if (existing.docs.isEmpty) {
        await collection.add({'userMail': userEmail, 'doctorMail': mails});
        return;
      }
      await existing.docs.first.reference.update({'doctorMail': mails});
      // Keep a single document per user.
      for (final extra in existing.docs.skip(1)) {
        await extra.reference.delete();
      }
    } catch (e) {
      log('Could not update UserDoctorConnection: $e');
    }
  }

  Future<void> deleteFor(String userEmail) async {
    final snapshot = await _db
        .collection('UserDoctorConnection')
        .where('userMail', isEqualTo: userEmail)
        .get();
    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }
}
