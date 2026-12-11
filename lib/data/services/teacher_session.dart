import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// Persisted authenticated-teacher identity (role-separated from the
/// student/parent sessions).
///
/// The teacher portal is only reachable while [isAuthenticated] is true:
/// [TeacherSession] is established by the teacher login flow and restored
/// on later launches so a returning teacher does not have to sign in again,
/// while students/unauthenticated users are redirected to teacher login.
class TeacherSession {
  TeacherSession();

  static final TeacherSession instance = TeacherSession();

  static const String _kTeacherSessionJson = 'teacher_session_json';
  static const String _kSelectedTeacherId = 'teacher_selected_id';

  TeacherModel? _current;
  bool _restored = false;

  /// The signed-in teacher profile, when authenticated.
  TeacherModel? get currentTeacher => _current;

  bool get isAuthenticated => _current != null;

  /// Restores the persisted teacher session (idempotent).
  Future<TeacherModel?> restore() async {
    if (_restored) return _current;
    _restored = true;
    try {
      final SharedPreferences? prefs = await _prefs();
      final String? raw = prefs?.getString(_kTeacherSessionJson);
      if (raw == null || raw.isEmpty) return null;
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final Map<String, dynamic> map = Map<String, dynamic>.from(
        decoded.cast<dynamic, dynamic>(),
      );
      final String id = map['teacherId']?.toString().trim() ?? '';
      if (id.isEmpty) return null;
      _current = TeacherModel.fromMap(id, map);
      return _current;
    } catch (_) {
      return null;
    }
  }

  /// Marks [teacher] as the signed-in teacher and persists the session.
  Future<void> establish(TeacherModel teacher) async {
    _current = teacher;
    _restored = true;
    try {
      final SharedPreferences? prefs = await _prefs();
      if (prefs == null) return;
      await prefs.setString(
        _kTeacherSessionJson,
        jsonEncode(<String, Object?>{
          'teacherId': teacher.teacherId,
          'teacherName': teacher.teacherName,
          'name': teacher.teacherName,
          'subject': teacher.subject,
          'gradeNumbers': teacher.gradeNumbers,
          'username': teacher.username,
          'loginCode': teacher.loginCode,
          'email': teacher.email,
          'teacherCode': teacher.teacherCode,
          'passcode': teacher.passcode,
          'role': teacher.role,
          'isActive': teacher.isActive,
          'avatarPath': teacher.avatarPath,
        }),
      );
      await prefs.setString(_kSelectedTeacherId, teacher.teacherId);
    } catch (_) {
      // In-memory session above still protects this run.
    }
  }

  /// Clears the persisted teacher session (logout / test isolation).
  Future<void> clear() async {
    _current = null;
    _restored = false;
    try {
      final SharedPreferences? prefs = await _prefs();
      await prefs?.remove(_kTeacherSessionJson);
      await prefs?.remove(_kSelectedTeacherId);
    } catch (_) {
      // Nothing else to do.
    }
  }

  /// Test-only shortcut: set the in-memory profile without persistence.
  void debugSetCurrentTeacher(TeacherModel? teacher) {
    _current = teacher;
    _restored = true;
  }

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }
}
