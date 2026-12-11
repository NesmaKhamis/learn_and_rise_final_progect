import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/models.dart';
import 'firebase_paths.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _injectedFirestore = firestore;

  final FirebaseFirestore? _injectedFirestore;

  /// Resolved lazily so constructing the service never touches Firebase
  /// before [Firebase.initializeApp] has run (e.g. in widget tests).
  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  Future<void> saveUser(AppUser user) {
    return _firestore
        .collection(FirebasePaths.users)
        .doc(user.id)
        .set(user.toMap(), SetOptions(merge: true));
  }

  /// Merge-updates the chosen grade on the user document under both
  /// `selectedLevel` and `grade`.
  Future<void> updateUserGrade(String userId, String gradeId) {
    return _firestore.collection(FirebasePaths.users).doc(userId).set(
      <String, dynamic>{
        'selectedLevel': gradeId,
        'grade': gradeId,
        'updatedAt': DateTime.now(),
      },
      SetOptions(merge: true),
    );
  }

  /// Merge-updates the chosen grade on the Firestore `students` profile
  /// document scanned at login (best-effort; rules may deny student writes).
  Future<void> updateStudentGrade(String studentId, String gradeId) {
    return _firestore.collection('students').doc(studentId).set(
      <String, dynamic>{
        'selectedLevel': gradeId,
        'grade': gradeId,
        'updatedAt': DateTime.now(),
      },
      SetOptions(merge: true),
    );
  }

  /// Merge-updates only the avatar field on the user document.
  Future<void> updateUserAvatar(String userId, String avatarPath) {
    return _firestore.collection(FirebasePaths.users).doc(userId).set(
      <String, dynamic>{'avatarUrl': avatarPath, 'updatedAt': DateTime.now()},
      SetOptions(merge: true),
    );
  }

  Future<AppUser?> getUser(String userId) async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(FirebasePaths.users)
        .doc(userId)
        .get();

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
