import 'dart:async';

import '../models/models.dart';

/// Data contract for the shared student/parent/teacher ecosystem.
///
/// [FirestoreClassroomRepository] is the production implementation while
/// [InMemoryClassroomRepository] keeps the same flows working offline and in
/// widget/unit tests.
abstract class ClassroomRepository {
  Future<StudentModel?> findStudentByLinkCode(String linkCode);

  Future<void> saveStudent(StudentModel student);

  Future<void> addParentToStudent({
    required String studentId,
    required String parentId,
    String? parentName,
  });

  /// Removes [parentId] from the student's `parentIds`.
  ///
  /// When this was the **last** linked parent the whole student record is
  /// deleted together with its notifications. Returns `true` when the student
  /// document was deleted, `false` when only the parent link was removed.
  Future<bool> removeParentFromStudent({
    required String studentId,
    required String parentId,
  });

  Stream<List<StudentModel>> watchStudentsForParent(String parentId);

  Stream<List<StudentModel>> watchAllStudents();

  Stream<List<AppNotificationModel>> watchNotificationsForParent(
    String parentId,
  );

  Future<void> saveNotification(AppNotificationModel notification);

  Future<void> saveNotifications(List<AppNotificationModel> notifications);

  Future<void> markNotificationRead(String notificationId, String parentId);

  Future<void> markNotificationsRead(
    Iterable<String> notificationIds,
    String parentId,
  );

  Future<List<TeacherModel>> getTeachers();

  /// Creates/updates one teacher profile (used by startup auto-seeding).
  Future<void> saveTeacher(TeacherModel teacher);

  /// Loads one teacher profile by document/teacher id (authenticated uid).
  Future<TeacherModel?> getTeacherById(String teacherId);

  /// Finds a teacher by username (login-code flow).
  Future<TeacherModel?> findTeacherByUsername(String username);

  /// Finds a teacher by stored email (email/password flow).
  Future<TeacherModel?> findTeacherByEmail(String email);

  /// Finds a teacher by login code, optionally requiring the username too.
  Future<TeacherModel?> findTeacherByLoginCode(
    String loginCode, {
    String? username,
  });

  /// Finds a teacher by restricted-access teacher code + secret code.
  /// Role/active eligibility is enforced by the caller ([TeacherModel.canAccessPortal]).
  Future<TeacherModel?> findTeacherByTeacherCode(
    String teacherCode, {
    required String passcode,
  });
}

/// Offline-first repository used as a fallback when Firestore is unavailable
/// and as the deterministic backing store for tests.
class InMemoryClassroomRepository implements ClassroomRepository {
  final Map<String, StudentModel> _students = <String, StudentModel>{};
  final Map<String, TeacherModel> _teachers = <String, TeacherModel>{};
  final Map<String, AppNotificationModel> _notifications =
      <String, AppNotificationModel>{};

  final StreamController<int> _studentsChanged =
      StreamController<int>.broadcast();
  final StreamController<int> _notificationsChanged =
      StreamController<int>.broadcast();

  void seedStudents(Iterable<StudentModel> students) {
    for (final StudentModel student in students) {
      _students[student.studentId] = student;
    }
    _studentsChanged.add(0);
  }

  void seedTeachers(Iterable<TeacherModel> teachers) {
    for (final TeacherModel teacher in teachers) {
      _teachers[teacher.teacherId] = teacher;
    }
  }

  /// Idempotently adds any missing default school teachers; returns how
  /// many were added. Mirrors the Firestore startup seeding offline.
  int seedDefaultTeachersIfNeeded() {
    final List<TeacherModel> missing = TeacherModel.missingDefaultTeachers(
      _teachers.values,
    );
    for (final TeacherModel teacher in missing) {
      _teachers[teacher.teacherId] = teacher;
    }
    return missing.length;
  }

  void seedNotifications(Iterable<AppNotificationModel> notifications) {
    for (final AppNotificationModel notification in notifications) {
      _notifications[notification.id] = notification;
    }
    _notificationsChanged.add(0);
  }

  List<StudentModel> get students => _students.values.toList(growable: false);

  List<AppNotificationModel> get notifications =>
      _notifications.values.toList(growable: false);

  @override
  Future<StudentModel?> findStudentByLinkCode(String linkCode) async {
    final String normalized = linkCode.trim().toUpperCase();
    if (normalized.isEmpty) return null;
    for (final StudentModel student in _students.values) {
      if (student.parentLinkCode.trim().toUpperCase() == normalized) {
        return student;
      }
    }
    return null;
  }

  @override
  Future<void> saveStudent(StudentModel student) async {
    _students[student.studentId] = student;
    _studentsChanged.add(0);
  }

  @override
  Future<void> addParentToStudent({
    required String studentId,
    required String parentId,
    String? parentName,
  }) async {
    final StudentModel? student = _students[studentId];
    if (student == null) return;

    final Set<String> parentIds = <String>{...student.parentIds, parentId};
    final Set<String> parentNames = <String>{
      ...student.parentNames,
      if (parentName != null && parentName.trim().isNotEmpty) parentName.trim(),
    };
    _students[studentId] = student.copyWith(
      parentIds: parentIds.toList(growable: false),
      parentNames: parentNames.toList(growable: false),
      updatedAt: DateTime.now(),
    );
    _studentsChanged.add(0);
  }

  @override
  Future<bool> removeParentFromStudent({
    required String studentId,
    required String parentId,
  }) async {
    final StudentModel? student = _students[studentId];
    if (student == null) return false;

    final List<String> remaining = student.parentIds
        .where((String id) => id != parentId)
        .toList(growable: false);

    if (remaining.isEmpty) {
      _students.remove(studentId);
      _notifications.removeWhere(
        (String _, AppNotificationModel notification) =>
            notification.studentId == studentId,
      );
      _studentsChanged.add(0);
      _notificationsChanged.add(0);
      return true;
    }

    _students[studentId] = student.copyWith(
      parentIds: remaining,
      updatedAt: DateTime.now(),
    );

    // Detach the removed parent from this student's notifications while
    // leaving them visible to every other linked parent.
    final List<String> emptyNotificationIds = <String>[];
    for (final MapEntry<String, AppNotificationModel> entry
        in _notifications.entries.toList()) {
      final AppNotificationModel notification = entry.value;
      if (notification.studentId != studentId) continue;
      final List<String> parents = notification.parentIds
          .where((String id) => id != parentId)
          .toList(growable: false);
      if (parents.isEmpty) {
        emptyNotificationIds.add(entry.key);
      } else {
        _notifications[entry.key] = notification.copyWith(
          parentIds: parents,
          readBy: notification.readBy
              .where((String id) => id != parentId)
              .toList(growable: false),
        );
      }
    }
    for (final String id in emptyNotificationIds) {
      _notifications.remove(id);
    }

    _studentsChanged.add(0);
    _notificationsChanged.add(0);
    return false;
  }

  @override
  Stream<List<StudentModel>> watchStudentsForParent(String parentId) async* {
    yield _studentsForParent(parentId);
    await for (final int _ in _studentsChanged.stream) {
      yield _studentsForParent(parentId);
    }
  }

  @override
  Stream<List<StudentModel>> watchAllStudents() async* {
    yield _sortedStudents();
    await for (final int _ in _studentsChanged.stream) {
      yield _sortedStudents();
    }
  }

  @override
  Stream<List<AppNotificationModel>> watchNotificationsForParent(
    String parentId,
  ) async* {
    yield _notificationsForParent(parentId);
    await for (final int _ in _notificationsChanged.stream) {
      yield _notificationsForParent(parentId);
    }
  }

  @override
  Future<void> saveNotification(AppNotificationModel notification) async {
    _notifications[notification.id] = notification;
    _notificationsChanged.add(0);
  }

  @override
  Future<void> saveNotifications(
    List<AppNotificationModel> notifications,
  ) async {
    for (final AppNotificationModel notification in notifications) {
      _notifications[notification.id] = notification;
    }
    _notificationsChanged.add(0);
  }

  @override
  Future<void> markNotificationRead(
    String notificationId,
    String parentId,
  ) async {
    final AppNotificationModel? notification = _notifications[notificationId];
    if (notification == null) return;
    _notifications[notificationId] = notification.copyWith(
      isRead: true,
      readBy: <String>{...notification.readBy, parentId}.toList(),
    );
    _notificationsChanged.add(0);
  }

  @override
  Future<void> markNotificationsRead(
    Iterable<String> notificationIds,
    String parentId,
  ) async {
    for (final String id in notificationIds) {
      final AppNotificationModel? notification = _notifications[id];
      if (notification == null) continue;
      _notifications[id] = notification.copyWith(
        isRead: true,
        readBy: <String>{...notification.readBy, parentId}.toList(),
      );
    }
    _notificationsChanged.add(0);
  }

  @override
  Future<List<TeacherModel>> getTeachers() async {
    return _teachers.values.toList(growable: false);
  }

  @override
  Future<void> saveTeacher(TeacherModel teacher) async {
    _teachers[teacher.teacherId] = teacher;
  }

  @override
  Future<TeacherModel?> getTeacherById(String teacherId) async {
    final String id = teacherId.trim();
    if (id.isEmpty) return null;
    final TeacherModel? direct = _teachers[id];
    if (direct != null) return direct;
    for (final TeacherModel teacher in _teachers.values) {
      if (teacher.teacherId == id ||
          teacher.username == id ||
          teacher.email == id) {
        return teacher;
      }
    }
    return null;
  }

  @override
  Future<TeacherModel?> findTeacherByUsername(String username) async {
    final String name = username.trim();
    if (name.isEmpty) return null;
    for (final TeacherModel teacher in _teachers.values) {
      if (teacher.username.trim().toLowerCase() == name.toLowerCase()) {
        return teacher;
      }
    }
    return null;
  }

  @override
  Future<TeacherModel?> findTeacherByEmail(String email) async {
    final String value = email.trim();
    if (value.isEmpty) return null;
    for (final TeacherModel teacher in _teachers.values) {
      if (teacher.email.trim().toLowerCase() == value.toLowerCase()) {
        return teacher;
      }
    }
    return null;
  }

  @override
  Future<TeacherModel?> findTeacherByLoginCode(
    String loginCode, {
    String? username,
  }) async {
    final String code = loginCode.trim();
    if (code.isEmpty) return null;
    final String? name = username?.trim();
    for (final TeacherModel teacher in _teachers.values) {
      if (teacher.loginCode.trim() != code) continue;
      if (name != null &&
          name.isNotEmpty &&
          teacher.username.trim().toLowerCase() != name.toLowerCase()) {
        continue;
      }
      return teacher;
    }
    return null;
  }

  @override
  Future<TeacherModel?> findTeacherByTeacherCode(
    String teacherCode, {
    required String passcode,
  }) async {
    final String code = teacherCode.trim().toUpperCase();
    final String secret = passcode.trim();
    if (code.isEmpty || secret.isEmpty) return null;
    for (final TeacherModel teacher in _teachers.values) {
      if (teacher.teacherCode.trim().toUpperCase() != code) continue;
      if (teacher.secretCode != secret) continue;
      return teacher;
    }
    return null;
  }

  List<StudentModel> _studentsForParent(String parentId) {
    final List<StudentModel> result = _students.values
        .where((StudentModel student) => student.isLinkedTo(parentId))
        .toList();
    result.sort(
      (StudentModel a, StudentModel b) =>
          a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
    );
    return result;
  }

  List<StudentModel> _sortedStudents() {
    final List<StudentModel> result = _students.values.toList();
    result.sort(
      (StudentModel a, StudentModel b) =>
          a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
    );
    return result;
  }

  List<AppNotificationModel> _notificationsForParent(String parentId) {
    final List<AppNotificationModel> result = _notifications.values
        .where(
          (AppNotificationModel notification) =>
              notification.parentIds.contains(parentId),
        )
        .toList();
    result.sort(
      (AppNotificationModel a, AppNotificationModel b) =>
          b.createdAt.compareTo(a.createdAt),
    );
    return result;
  }

  Future<void> dispose() async {
    await _studentsChanged.close();
    await _notificationsChanged.close();
  }
}
