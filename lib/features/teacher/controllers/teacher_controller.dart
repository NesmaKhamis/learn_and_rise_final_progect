import 'dart:async';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/utils/arabic_search.dart';
import '../../../data/models/models.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/classroom_service.dart';
import '../../../data/services/teacher_session.dart';
import '../../../routes/app_routes.dart';

/// Drives the teacher portal: a subject-aware roster with grade filters,
/// live search (student or linked parent name) and real note dispatch.
///
/// Notes are written to the shared `notifications` collection with every
/// linked parent id, so they appear instantly in the parent experience.
class TeacherController extends GetxController {
  TeacherController({
    ClassroomService? classroomService,
    TeacherModel? teacher,
    TeacherSession? session,
    AuthService? authService,
    bool requireAuth = false,
  }) : _classroom = classroomService ?? ClassroomService(),
       _session = session ?? TeacherSession.instance,
       _auth = authService ?? AuthService(),
       _hasExplicitTeacher = teacher != null,
       _requireAuth = requireAuth,
       _teacher = (teacher ?? TeacherModel.demo()).obs;

  static const String _kSelectedTeacherId = 'teacher_selected_id';

  final ClassroomService _classroom;
  final TeacherSession _session;
  final AuthService _auth;

  /// Route-created controllers must prove authentication (persisted
  /// teacher session or Firebase Auth teacher) or redirect to login.
  /// Direct/unit constructions default to `false` for testability.
  final bool _requireAuth;

  /// True only for an authenticated teacher session (never for the
  /// neutral placeholder profile).
  bool get isAuthenticated => _session.isAuthenticated || _hasExplicitTeacher;

  /// True when a real (non-placeholder) profile is held.
  bool get hasRealTeacher =>
      teacher.teacherId != TeacherModel.demo().teacherId &&
      teacher.teacherName.trim().isNotEmpty;

  /// True when a real profile was injected (route argument / tests), so
  /// [onInit] must not overwrite it with a repository lookup.
  final bool _hasExplicitTeacher;

  /// Every teacher profile the repository knows about (setup/selection UI).
  final RxList<TeacherModel> availableTeachers = <TeacherModel>[].obs;

  /// Selected demo/real teacher profile. Falls back to a demo profile so the
  /// portal never renders blank offline.
  final Rx<TeacherModel> _teacher;
  TeacherModel get teacher => _teacher.value;

  final RxList<StudentModel> students = <StudentModel>[].obs;
  final RxString searchQuery = ''.obs;
  final RxInt selectedGrade = 0.obs; // 0 == all grades
  final RxBool isSending = false.obs;

  /// Last successfully dispatched note, used to show a success banner.
  final RxString lastSuccessTitle = ''.obs;
  final RxString lastSuccessSubtitle = ''.obs;
  final RxBool showSuccess = false.obs;

  StreamSubscription<List<StudentModel>>? _studentsSubscription;

  String get subjectLabel => teacher.subjectLabel;

  @override
  void onInit() {
    super.onInit();
    _loadStudents();
    if (_hasExplicitTeacher) {
      // Handed over by the (successful) login flow: sync the session.
      if (teacher.canAccessPortal) unawaited(_session.establish(teacher));
    } else if (_requireAuth) {
      // Route-created portal: prove a real teacher login first.
      unawaited(_restoreSessionOrRedirect());
    } else if (_session.isAuthenticated) {
      _teacher.value = _session.currentTeacher!;
      unawaited(refreshTeachers());
    } else {
      // Without an injected profile, resolve the signed-in/selected teacher
      // from the repository instead of keeping the neutral placeholder.
      unawaited(refreshTeachers());
    }
  }

  /// Restores the persisted teacher session (or a Firebase Auth teacher
  /// profile); unauthenticated portal access redirects to teacher login.
  Future<void> _restoreSessionOrRedirect() async {
    final TeacherModel? restored = await _session.restore();
    if (restored != null) {
      TeacherModel? fresh;
      try {
        fresh = await _classroom.getTeacherById(restored.teacherId);
      } catch (_) {
        // Keep the persisted profile while offline.
      }
      final TeacherModel effective = fresh ?? restored;
      if (!effective.canAccessPortal) {
        // Deactivated / wrong-role accounts lose portal access at once.
        await _session.clear();
      } else {
        _teacher.value = effective;
        if (fresh != null) unawaited(_session.establish(fresh));
        return;
      }
    }

    String? uid;
    String? email;
    try {
      uid = _auth.currentUserSafely?.uid;
      email = _auth.currentUserSafely?.email;
    } catch (_) {
      uid = null;
    }
    if (uid != null && uid.isNotEmpty) {
      final TeacherModel? byUid =
          await _classroom.getTeacherById(uid) ??
          (email != null && email.isNotEmpty
              ? await _classroom.findTeacherByEmail(email)
              : null);
      if (byUid != null && byUid.canAccessPortal) {
        _teacher.value = byUid;
        await _session.establish(byUid);
        return;
      }
    }

    if (Get.currentRoute == AppRoutes.teacherPortal) {
      Get.offAllNamed(AppRoutes.teacherLogin);
    }
  }

  /// Ends the teacher session and returns to role selection.
  Future<void> signOut() async {
    await _session.clear();
    _teacher.value = TeacherModel.demo();
    try {
      await _auth.signOut();
    } catch (_) {
      // Offline / no Firebase app: local sign-out already applied.
    }
    Get.offAllNamed(AppRoutes.userSelection);
  }

  @override
  void onClose() {
    _studentsSubscription?.cancel();
    super.onClose();
  }

  void _loadStudents() {
    _studentsSubscription?.cancel();
    _studentsSubscription = _classroom.watchAllStudents().listen(
      (List<StudentModel> items) {
        students.assignAll(items);
      },
      onError: (Object _) {
        // Offline first run: keep whatever is already cached.
      },
    );
  }

  void setSearch(String value) => searchQuery.value = value.trim();

  void setGrade(int grade) => selectedGrade.value = grade;

  /// Students that belong to the teacher's assigned grades.
  List<StudentModel> get _assignedStudents => students
      .where((StudentModel student) {
        final int? number = int.tryParse(student.gradeNumber);
        if (number == null) return teacher.teachesGrade(0);
        return teacher.gradeNumbers.isEmpty || teacher.teachesGrade(number);
      })
      .toList(growable: false);

  /// Roster after grade + query filters.
  List<StudentModel> get filteredStudents {
    final int grade = selectedGrade.value;
    final String query = searchQuery.value.trim();

    return _assignedStudents
        .where((StudentModel student) {
          final int? number = int.tryParse(student.gradeNumber);
          if (grade != 0 && number != grade) return false;
          if (query.isEmpty) return true;
          // Match per field so a multi-word query can only hit within one
          // field (name / username / parent / grade), never across fields.
          return <String>[
            student.fullName,
            student.username,
            student.parentSearchText,
            student.gradeLabel,
            student.gradeNumber,
          ].any(
            (String field) =>
                field.trim().isNotEmpty && arabicSearchMatches(field, query),
          );
        })
        .toList(growable: false);
  }

  int get gradeStudentCount => filteredStudents.length;

  /// Sends a note to every student matching the current grade filter (or all
  /// assigned students when no grade is selected).
  Future<int> sendNoteToGrade(String message) async {
    final String body = message.trim();
    if (body.isEmpty) return 0;
    final List<StudentModel> targets = filteredStudents
        .where((StudentModel student) => student.parentIds.isNotEmpty)
        .toList(growable: false);
    return _dispatch(targets, body, isBulk: true);
  }

  /// Sends a note to a single student.
  Future<int> sendNoteToStudent(StudentModel student, String message) async {
    final String body = message.trim();
    if (body.isEmpty) return 0;
    return _dispatch(<StudentModel>[student], body, isBulk: false);
  }

  Future<int> _dispatch(
    List<StudentModel> targets,
    String message, {
    required bool isBulk,
  }) async {
    // Role guard: only an authenticated teacher may dispatch notes.
    if (!isAuthenticated) return 0;
    if (targets.isEmpty) return 0;
    isSending.value = true;
    final DateTime now = DateTime.now();

    final List<AppNotificationModel> notes = targets
        .map(
          (StudentModel student) => AppNotificationModel(
            id: 'note_${now.microsecondsSinceEpoch}_${student.studentId}',
            studentId: student.studentId,
            parentIds: student.parentIds,
            studentName: student.fullName,
            grade: student.gradeNumber,
            // Always a valid subject id on the wire; an explicit profile
            // subject (math/science/…) is preserved verbatim.
            subject: teacher.subjectValue.name,
            teacherName: teacher.teacherName,
            title: 'ملاحظة من ${teacher.teacherName}',
            message: message,
            createdAt: now,
          ),
        )
        .toList(growable: false);

    await _classroom.saveNotifications(notes);

    isSending.value = false;
    lastSuccessTitle.value = isBulk
        ? 'تم إرسال الملاحظة إلى ${targets.length} طالباً'
        : 'تم إرسال الملاحظة إلى ${targets.first.fullName}';
    lastSuccessSubtitle.value = isBulk
        ? 'وصلت الملاحظة إلى أولياء أمور الطلاب في $subjectLabel.'
        : 'ستظهر الملاحظة الآن في لوحة ولي الأمر.';
    showSuccess.value = true;
    return targets.length;
  }

  void dismissSuccess() => showSuccess.value = false;

  /// Applies the authenticated/selected teacher profile (name, subject and
  /// assigned grades) without any hardcoded identity, and remembers the
  /// selection on this device for the next launch.
  void applyProfile(TeacherModel profile) {
    _teacher.value = profile;
    unawaited(_persistTeacherSelection(profile.teacherId));
  }

  /// Explicit teacher selection (teacher setup state) — same as
  /// [applyProfile], named for call sites that pick from
  /// [availableTeachers].
  void selectTeacher(TeacherModel profile) => applyProfile(profile);

  /// Explicit subject selection (e.g. from teacher setup) while keeping the
  /// teacher's own display name. Unknown subjects are ignored rather than
  /// silently replaced with an invented default.
  void selectSubject(String subjectId) {
    final TeacherSubject? resolved = TeacherSubjectX.tryFromValue(subjectId);
    if (resolved == null) return;
    _teacher.value = teacher.copyWith(subject: resolved.name);
  }

  /// Loads teacher profiles and resolves the current one: authenticated
  /// Firebase uid match first, then the persisted selection, then the
  /// currently held profile, then (last resort) the only/first profile.
  Future<void> refreshTeachers() async {
    try {
      final List<TeacherModel> list = await _classroom.getTeachers();
      if (list.isEmpty) return;
      availableTeachers.assignAll(list);
      final TeacherModel? picked = await _pickTeacher(list);
      if (picked != null) _teacher.value = picked;
    } catch (_) {
      // Keep the neutral placeholder profile.
    }
  }

  Future<TeacherModel?> _pickTeacher(List<TeacherModel> list) async {
    // The authenticated session is the strongest identity signal.
    final TeacherModel? sessionTeacher = _session.currentTeacher;
    if (sessionTeacher != null) {
      for (final TeacherModel candidate in list) {
        if (candidate.teacherId == sessionTeacher.teacherId) {
          return candidate;
        }
      }
      return sessionTeacher;
    }

    String? uid;
    try {
      uid = _auth.currentUserSafely?.uid;
    } catch (_) {
      uid = null;
    }
    if (uid != null && uid.isNotEmpty) {
      for (final TeacherModel candidate in list) {
        if (candidate.teacherId == uid ||
            candidate.username == uid ||
            candidate.loginCode == uid) {
          return candidate;
        }
      }
    }

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? savedId = prefs.getString(_kSelectedTeacherId);
      if (savedId != null && savedId.isNotEmpty) {
        for (final TeacherModel candidate in list) {
          if (candidate.teacherId == savedId) return candidate;
        }
      }
    } catch (_) {
      // No persisted selection available (offline/tests).
    }

    for (final TeacherModel candidate in list) {
      if (candidate.teacherId == teacher.teacherId) return candidate;
    }
    return list.first;
  }

  Future<void> _persistTeacherSelection(String teacherId) async {
    if (teacherId.isEmpty) return;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kSelectedTeacherId, teacherId);
    } catch (_) {
      // Selection persistence is best-effort (offline/tests).
    }
  }
}
