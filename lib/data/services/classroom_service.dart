import 'dart:async';

import '../models/models.dart';
import 'classroom_repository.dart';
import 'firestore_classroom_repository.dart';

/// Resilient facade over [ClassroomRepository].
///
/// Every operation uses Firestore first and transparently falls back to an
/// in-memory repository when Firebase is unavailable (offline launch, widget
/// tests, or denied rules). Writes are mirrored into the fallback so the
/// current session keeps working even if connectivity drops mid-flow.
class ClassroomService {
  ClassroomService({
    ClassroomRepository? repository,
    InMemoryClassroomRepository? fallbackRepository,
  }) : _primary = repository ?? FirestoreClassroomRepository(),
       fallback = fallbackRepository ?? InMemoryClassroomRepository();

  final ClassroomRepository _primary;
  final InMemoryClassroomRepository fallback;

  Future<StudentModel?> findStudentByLinkCode(String linkCode) async {
    try {
      final StudentModel? student = await _primary.findStudentByLinkCode(
        linkCode,
      );
      if (student != null) return student;
    } catch (_) {
      // Offline: look in the in-memory fallback below.
    }
    return fallback.findStudentByLinkCode(linkCode);
  }

  Future<void> saveStudent(StudentModel student) async {
    try {
      await _primary.saveStudent(student);
    } catch (_) {
      // Fallback below keeps the student available offline.
    }
    await fallback.saveStudent(student);
  }

  Future<void> addParentToStudent({
    required String studentId,
    required String parentId,
    String? parentName,
  }) async {
    try {
      await _primary.addParentToStudent(
        studentId: studentId,
        parentId: parentId,
        parentName: parentName,
      );
    } catch (_) {
      // Fallback below keeps the link available offline.
    }
    try {
      await fallback.addParentToStudent(
        studentId: studentId,
        parentId: parentId,
        parentName: parentName,
      );
    } catch (_) {
      // Nothing else to do.
    }
  }

  /// Removes [parentId] from the student and cleans related notifications.
  ///
  /// Returns `true` when the student record itself was deleted (no parents
  /// remained), `false` when only one parent link was detached.
  Future<bool> removeParentFromStudent({
    required String studentId,
    required String parentId,
  }) async {
    bool deletedStudent = false;
    try {
      deletedStudent = await _primary.removeParentFromStudent(
        studentId: studentId,
        parentId: parentId,
      );
    } catch (_) {
      // Fallback below keeps the local state consistent offline.
    }
    try {
      final bool fallbackDeleted = await fallback.removeParentFromStudent(
        studentId: studentId,
        parentId: parentId,
      );
      if (!deletedStudent) deletedStudent = fallbackDeleted;
    } catch (_) {
      // Nothing else to do.
    }
    return deletedStudent;
  }

  Stream<List<StudentModel>> watchStudentsForParent(String parentId) {
    return _withFallback(
      () => _primary.watchStudentsForParent(parentId),
      () => fallback.watchStudentsForParent(parentId),
    );
  }

  Stream<List<StudentModel>> watchAllStudents() {
    return _withFallback(
      () => _primary.watchAllStudents(),
      () => fallback.watchAllStudents(),
    );
  }

  Stream<List<AppNotificationModel>> watchNotificationsForParent(
    String parentId,
  ) {
    return _withFallback(
      () => _primary.watchNotificationsForParent(parentId),
      () => fallback.watchNotificationsForParent(parentId),
    );
  }

  Future<void> saveNotification(AppNotificationModel notification) async {
    try {
      await _primary.saveNotification(notification);
    } catch (_) {
      // Fallback below keeps the note visible offline.
    }
    await fallback.saveNotification(notification);
  }

  Future<void> saveNotifications(
    List<AppNotificationModel> notifications,
  ) async {
    if (notifications.isEmpty) return;
    try {
      await _primary.saveNotifications(notifications);
    } catch (_) {
      // Fallback below keeps the notes visible offline.
    }
    await fallback.saveNotifications(notifications);
  }

  Future<void> markNotificationRead(
    String notificationId,
    String parentId,
  ) async {
    try {
      await _primary.markNotificationRead(notificationId, parentId);
    } catch (_) {
      // Fallback below keeps the local read state.
    }
    try {
      await fallback.markNotificationRead(notificationId, parentId);
    } catch (_) {
      // Nothing else to do.
    }
  }

  Future<void> markNotificationsRead(
    Iterable<String> notificationIds,
    String parentId,
  ) async {
    final List<String> ids = notificationIds.toList(growable: false);
    if (ids.isEmpty) return;
    try {
      await _primary.markNotificationsRead(ids, parentId);
    } catch (_) {
      // Fallback below keeps the local read state.
    }
    try {
      await fallback.markNotificationsRead(ids, parentId);
    } catch (_) {
      // Nothing else to do.
    }
  }

  Future<void> saveTeacher(TeacherModel teacher) async {
    try {
      await _primary.saveTeacher(teacher);
    } catch (_) {
      // Fallback below keeps the profile available offline.
    }
    await fallback.saveTeacher(teacher);
  }

  /// Idempotently creates any missing default school teachers (math,
  /// arabic, science, english) in Firestore/the offline fallback, so the
  /// `teachers` collection never has to be hand-created. Returns how many
  /// defaults were missing.
  Future<int> ensureDefaultTeachersSeeded() async {
    final List<TeacherModel> missing = TeacherModel.missingDefaultTeachers(
      await getTeachers(),
    );
    for (final TeacherModel teacher in missing) {
      await saveTeacher(teacher);
    }
    return missing.length;
  }

  Future<List<TeacherModel>> getTeachers() async {
    try {
      final List<TeacherModel> teachers = await _primary.getTeachers();
      if (teachers.isNotEmpty) return teachers;
    } catch (_) {
      // Offline: use the fallback list.
    }
    return fallback.getTeachers();
  }

  Future<TeacherModel?> getTeacherById(String teacherId) async {
    try {
      final TeacherModel? teacher = await _primary.getTeacherById(teacherId);
      if (teacher != null) return teacher;
    } catch (_) {
      // Offline: look in the in-memory fallback below.
    }
    return fallback.getTeacherById(teacherId);
  }

  Future<TeacherModel?> findTeacherByUsername(String username) async {
    try {
      final TeacherModel? teacher = await _primary.findTeacherByUsername(
        username,
      );
      if (teacher != null) return teacher;
    } catch (_) {
      // Offline: look in the in-memory fallback below.
    }
    return fallback.findTeacherByUsername(username);
  }

  Future<TeacherModel?> findTeacherByEmail(String email) async {
    try {
      final TeacherModel? teacher = await _primary.findTeacherByEmail(email);
      if (teacher != null) return teacher;
    } catch (_) {
      // Offline: look in the in-memory fallback below.
    }
    return fallback.findTeacherByEmail(email);
  }

  Future<TeacherModel?> findTeacherByLoginCode(
    String loginCode, {
    String? username,
  }) async {
    try {
      final TeacherModel? teacher = await _primary.findTeacherByLoginCode(
        loginCode,
        username: username,
      );
      if (teacher != null) return teacher;
    } catch (_) {
      // Offline: look in the in-memory fallback below.
    }
    return fallback.findTeacherByLoginCode(loginCode, username: username);
  }

  Future<TeacherModel?> findTeacherByTeacherCode(
    String teacherCode, {
    required String passcode,
  }) async {
    try {
      final TeacherModel? teacher = await _primary.findTeacherByTeacherCode(
        teacherCode,
        passcode: passcode,
      );
      if (teacher != null) return teacher;
    } catch (_) {
      // Offline: look in the in-memory fallback below.
    }
    return fallback.findTeacherByTeacherCode(teacherCode, passcode: passcode);
  }

  /// Subscribes to [primary] and switches to [fallbackStream] if it errors
  /// before/while streaming.
  Stream<T> _withFallback<T>(
    Stream<T> Function() primaryStream,
    Stream<T> Function() fallbackStream,
  ) {
    late final StreamController<T> controller;
    StreamSubscription<T>? subscription;
    bool usingFallback = false;

    void listenFallback() {
      if (usingFallback || controller.isClosed) return;
      usingFallback = true;
      subscription?.cancel();
      try {
        subscription = fallbackStream().listen(
          controller.add,
          onError: (Object error, StackTrace stackTrace) {
            if (!controller.isClosed) {
              controller.addError(error, stackTrace);
            }
          },
        );
      } catch (error, stackTrace) {
        if (!controller.isClosed) {
          controller.addError(error, stackTrace);
        }
      }
    }

    void listenPrimary() {
      try {
        subscription = primaryStream().listen(
          controller.add,
          onError: (Object error, StackTrace stackTrace) => listenFallback(),
        );
      } catch (_) {
        listenFallback();
      }
    }

    controller = StreamController<T>(
      onListen: listenPrimary,
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }
}
