import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/models.dart';
import 'firebase_paths.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<void> saveUser(AppUser user) {
    return _firestore
        .collection(FirebasePaths.users)
        .doc(user.id)
        .set(user.toMap(), SetOptions(merge: true));
  }

  Future<AppUser?> getUser(String userId) async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot =
        await _firestore.collection(FirebasePaths.users).doc(userId).get();

    final Map<String, dynamic>? data = snapshot.data();
    if (!snapshot.exists || data == null) {
      return null;
    }

    return AppUser.fromMap(snapshot.id, data);
  }

  Stream<AppUser?> watchUser(String userId) {
    return _firestore
        .collection(FirebasePaths.users)
        .doc(userId)
        .snapshots()
        .map((snapshot) {
      final Map<String, dynamic>? data = snapshot.data();
      if (!snapshot.exists || data == null) {
        return null;
      }
      return AppUser.fromMap(snapshot.id, data);
    });
  }

  Future<void> saveProgress(ProgressSnapshot progress) {
    return _firestore
        .collection(FirebasePaths.userProgressCollection(progress.userId))
        .doc(progress.subjectId)
        .set(progress.toMap(), SetOptions(merge: true));
  }

  Future<ProgressSnapshot?> getProgress({
    required String userId,
    required String subjectId,
  }) async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(FirebasePaths.userProgressCollection(userId))
        .doc(subjectId)
        .get();

    final Map<String, dynamic>? data = snapshot.data();
    if (!snapshot.exists || data == null) {
      return null;
    }

    return ProgressSnapshot.fromMap(snapshot.id, data);
  }

  Stream<List<ProgressSnapshot>> watchProgress(String userId) {
    return _firestore
        .collection(FirebasePaths.userProgressCollection(userId))
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ProgressSnapshot.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  Future<List<ProgressSnapshot>> getAllProgress(String userId) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(FirebasePaths.userProgressCollection(userId))
        .get();

    return snapshot.docs
        .map((doc) => ProgressSnapshot.fromMap(doc.id, doc.data()))
        .toList();
  }
}
