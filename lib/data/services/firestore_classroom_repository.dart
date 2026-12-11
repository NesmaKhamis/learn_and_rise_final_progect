import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/models.dart';
import 'classroom_repository.dart';
import 'firebase_paths.dart';

/// Firestore-backed implementation of [ClassroomRepository].
///
/// The Firestore instance is resolved lazily so constructing the repository
/// never touches Firebase before `Firebase.initializeApp` has run.
class FirestoreClassroomRepository implements ClassroomRepository {
  FirestoreClassroomRepository({FirebaseFirestore? firestore})
    : _injectedFirestore = firestore;

  final FirebaseFirestore? _injectedFirestore;

  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _students =>
      _firestore.collection(FirebasePaths.students);

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection(FirebasePaths.notifications);

  CollectionReference<Map<String, dynamic>> get _teachers =>
      _firestore.collection(FirebasePaths.teachers);

  @override
  Future<StudentModel?> findStudentByLinkCode(String linkCode) async {
    final String normalized = linkCode.trim().toUpperCase();
    if (normalized.isEmpty) return null;

    for (final String candidate in <String>{normalized, linkCode.trim()}) {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _students
          .where('parentLinkCode', isEqualTo: candidate)
          .limit(1)
          .get();
      if (snapshot.docs.isNotEmpty) {
        final QueryDocumentSnapshot<Map<String, dynamic>> doc =
            snapshot.docs.first;
        return StudentModel.fromMap(doc.id, doc.data());
      }
    }
    return null;
  }

  @override
  Future<void> saveStudent(StudentModel student) {
    return _students
        .doc(student.studentId)
        .set(student.toMap(), SetOptions(merge: true));
  }

  @override
  Future<void> addParentToStudent({
    required String studentId,
    required String parentId,
    String? parentName,
  }) async {
    final DocumentReference<Map<String, dynamic>> ref = _students.doc(
      studentId,
    );
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await ref.get();
    if (!snapshot.exists) return;

    final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
    final List<String> parentIds = <String>{
      ..._stringList(data['parentIds'] ?? data['parentId']),
      parentId,
    }.toList(growable: false);
    final List<String> parentNames = <String>{
      ..._stringList(data['parentNames'] ?? data['parentName']),
      if (parentName != null && parentName.trim().isNotEmpty) parentName.trim(),
    }.toList(growable: false);

    await ref.set(<String, dynamic>{
      'parentIds': parentIds,
      'parentNames': parentNames,
      if (parentNames.isNotEmpty) 'parentName': parentNames.first,
      'updatedAt': DateTime.now(),
    }, SetOptions(merge: true));
  }

  @override
  Future<bool> removeParentFromStudent({
    required String studentId,
    required String parentId,
  }) async {
    final DocumentReference<Map<String, dynamic>> ref = _students.doc(
      studentId,
    );
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await ref.get();
    if (!snapshot.exists) return false;

    final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
    final List<String> remaining = _stringList(
      data['parentIds'] ?? data['parentId'],
    ).where((String id) => id != parentId).toList(growable: false);

    final QuerySnapshot<Map<String, dynamic>> notes = await _notifications
        .where('studentId', isEqualTo: studentId)
        .get();

    final bool deletingStudent = remaining.isEmpty;

    // Firestore batches are capped at 500 writes; commit in chunks so a
    // student with many notifications is still cleaned up completely.
    final List<void Function(WriteBatch)> operations =
        <void Function(WriteBatch)>[];
    if (deletingStudent) {
      operations.add((WriteBatch batch) => batch.delete(ref));
      for (final QueryDocumentSnapshot<Map<String, dynamic>> note
          in notes.docs) {
        operations.add((WriteBatch batch) => batch.delete(note.reference));
      }
    } else {
      // Detach only this parent; other linked parents keep full access.
      // Legacy documents linked via the singular `parentId` field have no
      // `parentIds` array to arrayRemove from, so rewrite that field set.
      if (data['parentIds'] == null) {
        operations.add(
          (WriteBatch batch) => batch.set(ref, <String, Object?>{
            'parentIds': remaining,
            'parentId': FieldValue.delete(),
            'updatedAt': DateTime.now(),
          }, SetOptions(merge: true)),
        );
      } else {
        operations.add(
          (WriteBatch batch) => batch.update(ref, <String, Object?>{
            'parentIds': FieldValue.arrayRemove(<String>[parentId]),
            'updatedAt': DateTime.now(),
          }),
        );
      }
      for (final QueryDocumentSnapshot<Map<String, dynamic>> note
          in notes.docs) {
        final List<String> parents = _stringList(
          note.data()['parentIds'],
        ).where((String id) => id != parentId).toList(growable: false);
        if (parents.isEmpty) {
          operations.add((WriteBatch batch) => batch.delete(note.reference));
        } else {
          operations.add(
            (WriteBatch batch) => batch.set(note.reference, <String, dynamic>{
              'parentIds': parents,
              'readBy': FieldValue.arrayRemove(<String>[parentId]),
            }, SetOptions(merge: true)),
          );
        }
      }
    }

    const int chunkSize = 400;
    for (int start = 0; start < operations.length; start += chunkSize) {
      final WriteBatch batch = _firestore.batch();
      final int end = (start + chunkSize).clamp(0, operations.length);
      for (int i = start; i < end; i++) {
        operations[i](batch);
      }
      await batch.commit();
    }
    return deletingStudent;
  }

  @override
  Stream<List<StudentModel>> watchStudentsForParent(String parentId) {
    return _students
        .where('parentIds', arrayContains: parentId)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
          final List<StudentModel> students = snapshot.docs
              .map(
                (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                    StudentModel.fromMap(doc.id, doc.data()),
              )
              .toList();
          students.sort(
            (StudentModel a, StudentModel b) =>
                a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
          );
          return students;
        });
  }

  @override
  Stream<List<StudentModel>> watchAllStudents() {
    return _students.snapshots().map((
      QuerySnapshot<Map<String, dynamic>> snapshot,
    ) {
      final List<StudentModel> students = snapshot.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                StudentModel.fromMap(doc.id, doc.data()),
          )
          .toList();
      students.sort(
        (StudentModel a, StudentModel b) =>
            a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
      );
      return students;
    });
  }

  @override
  Stream<List<AppNotificationModel>> watchNotificationsForParent(
    String parentId,
  ) {
    return _notifications
        .where('parentIds', arrayContains: parentId)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
          final List<AppNotificationModel> notifications = snapshot.docs
              .map(
                (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                    AppNotificationModel.fromMap(doc.id, doc.data()),
              )
              .toList();
          notifications.sort(
            (AppNotificationModel a, AppNotificationModel b) =>
                b.createdAt.compareTo(a.createdAt),
          );
          return notifications;
        });
  }

  @override
  Future<void> saveNotification(AppNotificationModel notification) {
    return _notifications
        .doc(notification.id)
        .set(notification.toMap(), SetOptions(merge: true));
  }

  @override
  Future<void> saveNotifications(
    List<AppNotificationModel> notifications,
  ) async {
    if (notifications.isEmpty) return;
    final WriteBatch batch = _firestore.batch();
    for (final AppNotificationModel notification in notifications) {
      batch.set(
        _notifications.doc(notification.id),
        notification.toMap(),
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }

  @override
  Future<void> markNotificationRead(String notificationId, String parentId) {
    return _notifications.doc(notificationId).set(<String, dynamic>{
      'isRead': true,
      'readBy': FieldValue.arrayUnion(<String>[parentId]),
      'readAt': DateTime.now(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> markNotificationsRead(
    Iterable<String> notificationIds,
    String parentId,
  ) async {
    final List<String> ids = notificationIds.toList(growable: false);
    if (ids.isEmpty) return;

    final WriteBatch batch = _firestore.batch();
    for (final String id in ids) {
      batch.set(_notifications.doc(id), <String, dynamic>{
        'isRead': true,
        'readBy': FieldValue.arrayUnion(<String>[parentId]),
        'readAt': DateTime.now(),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }

  @override
  Future<TeacherModel?> getTeacherById(String teacherId) async {
    final String id = teacherId.trim();
    if (id.isEmpty) return null;
    final DocumentSnapshot<Map<String, dynamic>> doc = await _teachers
        .doc(id)
        .get();
    if (doc.exists) {
      return TeacherModel.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
    }
    // The profile document may be keyed differently than the Auth uid.
    return await findTeacherByUsername(id) ?? await findTeacherByEmail(id);
  }

  @override
  Future<TeacherModel?> findTeacherByUsername(String username) async {
    final String name = username.trim();
    if (name.isEmpty) return null;
    for (final String field in <String>['username', 'userName']) {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _teachers
          .where(field, isEqualTo: name)
          .limit(1)
          .get();
      if (snapshot.docs.isNotEmpty) {
        final QueryDocumentSnapshot<Map<String, dynamic>> doc =
            snapshot.docs.first;
        return TeacherModel.fromMap(doc.id, doc.data());
      }
    }
    return null;
  }

  @override
  Future<TeacherModel?> findTeacherByEmail(String email) async {
    final String value = email.trim();
    if (value.isEmpty) return null;
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _teachers
        .where('email', isEqualTo: value)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    final QueryDocumentSnapshot<Map<String, dynamic>> doc = snapshot.docs.first;
    return TeacherModel.fromMap(doc.id, doc.data());
  }

  @override
  Future<TeacherModel?> findTeacherByLoginCode(
    String loginCode, {
    String? username,
  }) async {
    final String code = loginCode.trim();
    if (code.isEmpty) return null;
    for (final String field in <String>['loginCode', 'code']) {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _teachers
          .where(field, isEqualTo: code)
          .limit(10)
          .get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in snapshot.docs) {
        final TeacherModel teacher = TeacherModel.fromMap(doc.id, doc.data());
        final String? name = username?.trim();
        if (name != null &&
            name.isNotEmpty &&
            teacher.username.trim().toLowerCase() != name.toLowerCase()) {
          continue;
        }
        return teacher;
      }
    }
    return null;
  }

  @override
  Future<TeacherModel?> findTeacherByTeacherCode(
    String teacherCode, {
    required String passcode,
  }) async {
    final String typed = teacherCode.trim();
    final String secret = passcode.trim();
    if (typed.isEmpty || secret.isEmpty) return null;
    for (final String candidate in <String>{typed, typed.toUpperCase()}) {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _teachers
          .where('teacherCode', isEqualTo: candidate)
          .limit(10)
          .get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in snapshot.docs) {
        final TeacherModel teacher = TeacherModel.fromMap(doc.id, doc.data());
        if (teacher.teacherCode.trim().toUpperCase() != typed.toUpperCase() ||
            teacher.secretCode != secret) {
          continue;
        }
        return teacher;
      }
    }
    return null;
  }

  @override
  Future<void> saveTeacher(TeacherModel teacher) {
    return _teachers
        .doc(teacher.teacherId)
        .set(teacher.toMap(), SetOptions(merge: true));
  }

  @override
  Future<List<TeacherModel>> getTeachers() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _teachers.get();
    return snapshot.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
              TeacherModel.fromMap(doc.id, doc.data()),
        )
        .toList(growable: false);
  }

  static List<String> _stringList(Object? value) {
    if (value == null) return const <String>[];
    if (value is Iterable) {
      return value
          .map((dynamic item) => item?.toString().trim() ?? '')
          .where((String item) => item.isNotEmpty)
          .toList(growable: false);
    }
    final String text = value.toString().trim();
    return text.isEmpty ? const <String>[] : <String>[text];
  }
}
