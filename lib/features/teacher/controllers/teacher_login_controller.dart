import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../../data/models/models.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/classroom_service.dart';
import '../../../data/services/teacher_session.dart';
import '../../../routes/app_routes.dart';

/// Authenticates a teacher against school-issued restricted credentials —
/// there is no open/self registration anywhere in the app.
///
/// Primary path: **Teacher Code** (`T-MATH-01`) + **Secret Code**
/// (`passcode`), verified strictly against Firestore `teachers` records
/// whose `role == 'teacher'` and whose account is active
/// ([TeacherModel.canAccessPortal]). Email/password (Firebase Auth) and
/// the legacy username + login-code lookup remain as compatibility paths,
/// always resolving a Firestore `teachers` record and applying the same
/// role/active gate.
///
/// On success the profile is persisted in [TeacherSession] and the portal
/// becomes reachable; anonymous/student navigation is redirected to login.
class TeacherLoginController extends GetxController {
  TeacherLoginController({
    ClassroomService? classroomService,
    AuthService? authService,
    TeacherSession? session,
    Future<String?> Function(String email, String password)? emailSignIn,
  }) : _classroom = classroomService ?? ClassroomService(),
       _auth = authService ?? AuthService(),
       _session = session ?? TeacherSession.instance,
       _emailSignIn = emailSignIn;

  final ClassroomService _classroom;
  final AuthService _auth;
  final TeacherSession _session;

  /// Injectable email sign-in returning the Firebase uid (unit tests).
  final Future<String?> Function(String email, String password)? _emailSignIn;

  final RxBool isLoading = false.obs;
  final RxBool obscureSecret = true.obs;
  final RxString errorText = ''.obs;

  bool _redirected = false;

  @override
  void onInit() {
    super.onInit();
    unawaited(_bootstrap());
  }

  /// Startup/auth helper: make sure the default school teachers exist in
  /// Firestore (no manual Console documents needed), then restore any
  /// persisted teacher session.
  Future<void> _bootstrap() async {
    await _ensureDefaultTeachersSeeded();
    await _restoreExistingSession();
  }

  Future<void> _ensureDefaultTeachersSeeded() async {
    try {
      await _classroom.ensureDefaultTeachersSeeded();
    } catch (_) {
      // Offline: the in-memory fallback seeding inside the service still
      // applies; lookup below surfaces a clean error if truly missing.
    }
  }

  /// Returning teachers with a persisted session skip the form entirely —
  /// but only while the (refreshed) record is still an active teacher.
  Future<void> _restoreExistingSession() async {
    final TeacherModel? restored = await _session.restore();
    if (restored == null || _redirected) return;
    TeacherModel? fresh;
    try {
      fresh = await _classroom.getTeacherById(restored.teacherId);
    } catch (_) {
      // Keep the persisted profile when offline.
    }
    final TeacherModel effective = fresh ?? restored;
    if (!effective.canAccessPortal) {
      await _session.clear();
      return;
    }
    if (fresh != null) await _session.establish(fresh);
    _goToPortal(effective);
  }

  /// Returns [teacher] only when it is a verified, active teacher record.
  TeacherModel? _verified(TeacherModel? teacher) =>
      (teacher != null && teacher.canAccessPortal) ? teacher : null;

  /// Restricted-access sign-in with school-issued [teacherCode] and its
  /// secret [passcode], verified against the `teachers` collection.
  Future<TeacherModel?> signInWithTeacherCode({
    required String teacherCode,
    required String passcode,
  }) async {
    final String code = teacherCode.trim();
    final String secret = passcode.trim();
    errorText.value = '';
    if (code.isEmpty || secret.isEmpty) {
      errorText.value = 'من فضلك أدخل رمز المعلم ورمز الدخول السري.';
      return null;
    }
    if (isLoading.value) return null;

    isLoading.value = true;
    try {
      await _ensureDefaultTeachersSeeded();
      final TeacherModel? teacher = _verified(
        await _classroom.findTeacherByTeacherCode(code, passcode: secret),
      );
      if (teacher == null) {
        errorText.value =
            'رمز المعلم أو رمز الدخول السري غير صحيح، أو الحساب غير مفعّل.';
        return null;
      }
      await _session.establish(teacher);
      return teacher;
    } catch (_) {
      errorText.value = 'حدث خطأ أثناء التحقق من البيانات. حاول مرة أخرى.';
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  void toggleSecretVisibility() => obscureSecret.value = !obscureSecret.value;

  /// Compatibility sign-in used by older call sites/tests:
  ///  * identifier containing `@` → Firebase email/password, then the
  ///    linked Firestore teacher record (role/active gated);
  ///  * otherwise the identifier is treated as a Teacher Code verified
  ///    with [secret] as its passcode, falling back to the legacy
  ///    username + login-code lookup. Every path is role/active gated.
  Future<TeacherModel?> signIn({
    required String identifier,
    required String secret,
  }) async {
    final String id = identifier.trim();
    final String code = secret.trim();
    errorText.value = '';
    if (id.isEmpty || code.isEmpty) {
      errorText.value = 'من فضلك أدخل بيانات تسجيل الدخول كاملة.';
      return null;
    }
    if (isLoading.value) return null;

    isLoading.value = true;
    try {
      await _ensureDefaultTeachersSeeded();
      TeacherModel? teacher;
      if (id.contains('@')) {
        teacher = _verified(await _signInWithEmail(id, code));
      } else {
        teacher = _verified(
          await _classroom.findTeacherByTeacherCode(id, passcode: code),
        );
        teacher ??= _verified(
          await _classroom.findTeacherByLoginCode(code, username: id),
        );
      }
      if (teacher == null) {
        errorText.value = id.contains('@')
            ? 'بيانات الدخول غير صحيحة أو لا يوجد حساب معلم مرتبط بهذا البريد.'
            : 'رمز المعلم أو رمز الدخول السري غير صحيح، أو الحساب غير مفعّل.';
        return null;
      }
      await _session.establish(teacher);
      return teacher;
    } on FirebaseAuthException {
      errorText.value = 'بيانات الدخول غير صحيحة. تأكد من البريد وكلمة المرور.';
      return null;
    } catch (_) {
      errorText.value = 'حدث خطأ أثناء التحقق من البيانات. حاول مرة أخرى.';
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<TeacherModel?> _signInWithEmail(String email, String password) async {
    final String? uid = _emailSignIn != null
        ? await _emailSignIn(email, password)
        : (await _auth.signInWithEmailAndPassword(
            email: email,
            password: password,
          )).user?.uid;
    if (uid == null || uid.isEmpty) return null;
    return await _classroom.getTeacherById(uid) ??
        await _classroom.findTeacherByEmail(email) ??
        await _classroom.findTeacherByUsername(email);
  }

  /// Navigates to the protected portal (replacing the login route).
  void goToPortal(TeacherModel teacher) => _goToPortal(teacher);

  void _goToPortal(TeacherModel teacher) {
    if (_redirected) return;
    _redirected = true;
    Get.offAndToNamed(AppRoutes.teacherPortal, arguments: teacher);
  }
}
