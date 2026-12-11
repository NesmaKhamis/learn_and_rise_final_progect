import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/grade/student_grade.dart';
import '../models/progress_snapshot.dart';
import '../models/solve_activity.dart';
import 'auth_service.dart';
import 'firestore_service.dart';

class AppProgressSnapshot {
  const AppProgressSnapshot({
    required this.totalPoints,
    required this.totalStars,
    required this.completedLessons,
    required this.completedHomeworks,
    required this.completedChallenges,
    required this.completedLessonIds,
    required this.completedHomeworkIds,
    required this.completedChallengeIds,
    required this.earnedPointsByActivity,
    required this.earnedStarsByActivity,
  });

  const AppProgressSnapshot.initial()
    : totalPoints = 0,
      totalStars = 0,
      completedLessons = 0,
      completedHomeworks = 0,
      completedChallenges = 0,
      completedLessonIds = const <String>{},
      completedHomeworkIds = const <String>{},
      completedChallengeIds = const <String>{},
      earnedPointsByActivity = const <String, int>{},
      earnedStarsByActivity = const <String, int>{};

  final int totalPoints;
  final int totalStars;
  final int completedLessons;
  final int completedHomeworks;
  final int completedChallenges;
  final Set<String> completedLessonIds;
  final Set<String> completedHomeworkIds;
  final Set<String> completedChallengeIds;
  final Map<String, int> earnedPointsByActivity;
  final Map<String, int> earnedStarsByActivity;

  AppProgressSnapshot copyWith({
    int? totalPoints,
    int? totalStars,
    int? completedLessons,
    int? completedHomeworks,
    int? completedChallenges,
    Set<String>? completedLessonIds,
    Set<String>? completedHomeworkIds,
    Set<String>? completedChallengeIds,
    Map<String, int>? earnedPointsByActivity,
    Map<String, int>? earnedStarsByActivity,
  }) {
    return AppProgressSnapshot(
      totalPoints: totalPoints ?? this.totalPoints,
      totalStars: totalStars ?? this.totalStars,
      completedLessons: completedLessons ?? this.completedLessons,
      completedHomeworks: completedHomeworks ?? this.completedHomeworks,
      completedChallenges: completedChallenges ?? this.completedChallenges,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      completedHomeworkIds: completedHomeworkIds ?? this.completedHomeworkIds,
      completedChallengeIds:
          completedChallengeIds ?? this.completedChallengeIds,
      earnedPointsByActivity:
          earnedPointsByActivity ?? this.earnedPointsByActivity,
      earnedStarsByActivity:
          earnedStarsByActivity ?? this.earnedStarsByActivity,
    );
  }
}

/// Single source of truth for the student session and all progress.
///
/// Responsibilities:
///  * **Session** — the active student (Firestore `students` login or
///    Firebase Auth login) is persisted in SharedPreferences and mirrored
///    in reactive fields so every screen (حسابي, dashboard, profile)
///    recognizes the signed-in student immediately.
///  * **Points & stars** — earned per activity with an anti-double-award
///    "best score" rule, mirrored into [totalPoints]/[totalStars] GetX
///    observables, persisted locally, and synced to Firestore whenever a
///    user id is available (Firebase Auth uid or student session id).
class AppProgressService {
  AppProgressService._() {
    progress.addListener(() {
      totalPoints.value = progress.value.totalPoints;
      totalStars.value = progress.value.totalStars;
    });
  }

  static final AppProgressService instance = AppProgressService._();

  /// Points/stars awarded for finishing a lesson video/activity once.
  static const int lessonCompletionPoints = 20;
  static const int lessonCompletionStars = 2;

  /// Real reward granted by the daily Surprise Box («صندوق المفاجآت»):
  /// claimable once per student per day, awarded through the same
  /// best-score pipeline as every other activity so Home, Challenges,
  /// «حسابي», «إنجازاتي» and the Parent screens all see the same totals.
  static const int surpriseBoxPoints = 50;
  static const int surpriseBoxStars = 10;

  /// Anonymous pseudo-session written by older builds. Guest login has been
  /// removed; restoring it now ends the stale session and returns to Welcome.
  static const String _legacyGuestSessionId = 'guest_user';

  // SharedPreferences keys.
  static const String _kSessionId = 'student_session_id';
  static const String _kSessionName = 'student_session_name';
  static const String _kSessionCode = 'student_session_code';
  static const String _kSessionLevel = 'student_session_level';
  static const String _kSessionAvatar = 'student_session_avatar';
  static const String _kPointsBySubject = 'progress_points_by_subject';
  static const String _kStarsBySubject = 'progress_stars_by_subject';
  static const String _kLessonsBySubject = 'progress_lessons_by_subject';
  static const String _kHomeworksBySubject = 'progress_homeworks_by_subject';
  static const String _kChallengesBySubject = 'progress_challenges_by_subject';
  static const String _kQuizzesBySubject = 'progress_quizzes_by_subject';
  static const String _kActivityDays = 'progress_activity_days';
  static const String _kLessonIds = 'progress_completed_lesson_ids';
  static const String _kHomeworkIds = 'progress_completed_homework_ids';
  static const String _kChallengeIds = 'progress_completed_challenge_ids';
  static const String _kEarnedPoints = 'progress_earned_points_by_activity';
  static const String _kEarnedStars = 'progress_earned_stars_by_activity';

  // Last-linked student record: survives student logout so the Parent
  // experience keeps showing that student's real identity and progress.
  static const String _kLinkedId = 'linked_student_id';
  static const String _kLinkedName = 'linked_student_name';
  static const String _kLinkedCode = 'linked_student_code';
  static const String _kLinkedLevel = 'linked_student_level';
  static const String _kLinkedAvatar = 'linked_student_avatar';

  // Per-student saved grade (suffixed with the student id): survives logout
  // so the one-time grade selection is remembered *for that student* even
  // when a different student later uses the same device.
  static const String _kStudentGrade = 'student_selected_grade';
  static const String _kStudentGradeCompleted =
      'student_grade_selection_completed';

  // Daily Surprise Box last-claim day (yyyy-MM-dd), suffixed per student so
  // the cooldown is remembered per student across restarts/logouts.
  static const String _kSurpriseLastClaim = 'surprise_box_last_claim_day';

  /// All progress-cache keys (per-owner suffixed variants are derived from
  /// these bases).
  static const List<String> _progressKeyBases = <String>[
    _kPointsBySubject,
    _kStarsBySubject,
    _kLessonsBySubject,
    _kHomeworksBySubject,
    _kChallengesBySubject,
    _kQuizzesBySubject,
    _kActivityDays,
    _kLessonIds,
    _kHomeworkIds,
    _kChallengeIds,
    _kEarnedPoints,
    _kEarnedStars,
  ];

  final ValueNotifier<AppProgressSnapshot> progress =
      ValueNotifier<AppProgressSnapshot>(const AppProgressSnapshot.initial());
  final ValueNotifier<bool> isLoading = ValueNotifier<bool>(false);

  /// Reactive mirrors of the snapshot totals (GetX `Obx`-friendly).
  final RxInt totalPoints = 0.obs;
  final RxInt totalStars = 0.obs;

  /// True while a student session is active.
  final ValueNotifier<bool> hasStudentSession = ValueNotifier<bool>(false);

  /// Reactive mirror of the selected avatar path so every avatar on screen
  /// («حسابي», Home, top bars…) updates the moment a new one is chosen.
  final RxString sessionAvatar = ''.obs;

  /// Reactive mirror of the saved grade id (`grade_1`/`grade_2`/`grade_3`,
  /// empty while no grade has been chosen). Every grade label in the app —
  /// Student Home, «حسابي», Parent screens — observes this single value.
  final RxString sessionGradeId = ''.obs;

  /// Reactive mirror of [activeStudentDisplayName] so greeting banners
  /// («أهلاً بك …») rebuild the moment the active student changes, is
  /// renamed, logs out, or is forgotten after a parent removes the child.
  final RxString activeStudentName = 'بطلنا'.obs;

  /// Keeps [activeStudentName] in sync with the session/linked fields.
  void _syncActiveStudentName() {
    activeStudentName.value = activeStudentDisplayName;
  }

  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  String? _sessionStudentId;
  String? _sessionStudentName;
  String? _sessionStudentCode;
  String? _sessionLevel;
  String? _sessionAvatar;
  bool _sessionRestored = false;
  bool _gradeSelectionCompleted = false;

  /// Last Surprise Box claim day (yyyy-MM-dd) for the active owner.
  String? _surpriseLastClaimDayKey;

  String? _linkedStudentId;
  String? _linkedStudentName;
  String? _linkedStudentCode;
  String? _linkedStudentLevel;
  String? _linkedStudentAvatar;

  /// Owner whose progress cache is currently loaded (switch detection).
  String? _loadedOwnerId;

  /// Cache namespace: active session id when present, else the linked
  /// student's id (parent view after logout), else a plain local bucket.
  String get _cacheOwnerId => _sessionStudentId ?? _linkedStudentId ?? 'local';

  String _suffixedKey(String base, String owner) => '${base}_$owner';

  // Per-subject counters (offline-first mirrors, persisted locally and
  // merged with Firestore subject docs on initialize).
  final Map<String, int> _pointsBySubject = <String, int>{};
  final Map<String, int> _starsBySubject = <String, int>{};
  final Map<String, int> _lessonsBySubject = <String, int>{};
  final Map<String, int> _homeworksBySubject = <String, int>{};
  final Map<String, int> _challengesBySubject = <String, int>{};
  final Map<String, int> _quizzesBySubject = <String, int>{};

  /// yyyy-MM-dd -> number of earning activities that day (streaks/charts).
  final Map<String, int> _activityEventsByDay = <String, int>{};

  // ---------------------------------------------------------------------------
  // Session
  // ---------------------------------------------------------------------------

  String? get sessionStudentId => _sessionStudentId;
  String? get sessionStudentName => _sessionStudentName;
  String? get sessionStudentCode => _sessionStudentCode;
  String? get sessionLevel => _sessionLevel;
  String? get sessionAvatarPath => _sessionAvatar;

  /// Friendly, non-hardcoded display name for the active learner.
  ///
  /// Prefers the live session student, then the last linked student (Parent
  /// view after logout), and falls back to a neutral Arabic label only when no
  /// name is available yet.
  String get activeStudentDisplayName {
    final String? sessionName = _sessionStudentName?.trim();
    if (sessionName != null && sessionName.isNotEmpty) return sessionName;
    final String? linkedName = _linkedStudentName?.trim();
    if (linkedName != null && linkedName.isNotEmpty) return linkedName;
    return 'بطلنا';
  }

  /// Canonical saved grade id for the active session, or null when the
  /// student has not chosen a grade yet.
  String? get savedGradeId => StudentGrade.normalizeGradeId(_sessionLevel);

  /// Student-facing saved grade title (`الصف الأول`…), empty when unsaved.
  String get savedGradeTitle =>
      StudentGrade.titleForId(savedGradeId, fallback: '');

  /// Parent-facing saved grade title (`الصف الأول الابتدائي`…).
  String get savedGradeParentTitle =>
      StudentGrade.parentTitleForId(savedGradeId);

  /// True once the student has a saved grade (initial selection completed).
  bool get hasSavedGrade => savedGradeId != null;

  /// True when the one-time initial grade selection has been completed for
  /// the active student. Entry routing uses this to skip the Level
  /// Selection screen on every subsequent login/restart.
  bool get hasCompletedGradeSelection =>
      _gradeSelectionCompleted && savedGradeId != null;

  /// Saved grade of the last linked student (Parent view after logout).
  String? get linkedSavedGradeId =>
      StudentGrade.normalizeGradeId(_linkedStudentLevel);

  /// Grade to show in Parent screens: the active session's grade when
  /// signed in, otherwise the linked student's saved grade.
  String? get activeGradeId => savedGradeId ?? linkedSavedGradeId;

  /// True when a student session is persisted, i.e. the app may reopen
  /// straight into the student home.
  bool get hasRealStudentSession =>
      _sessionStudentId != null && _sessionStudentId!.isNotEmpty;

  // Last linked student (persisted across logout for the Parent screens).
  String? get linkedStudentId => _linkedStudentId;
  String? get linkedStudentName => _linkedStudentName;
  String? get linkedStudentCode => _linkedStudentCode;
  String? get linkedStudentLevel => _linkedStudentLevel;
  String? get linkedStudentAvatar => _linkedStudentAvatar;

  bool get hasLinkedStudent =>
      _linkedStudentId != null && _linkedStudentId!.isNotEmpty;

  Future<void> _saveLinkedRecord() async {
    final String? id = _sessionStudentId;
    if (id == null || id.isEmpty) return;
    _linkedStudentId = id;
    _linkedStudentName = _sessionStudentName;
    _linkedStudentCode = _sessionStudentCode;
    _linkedStudentLevel = _sessionLevel;
    _linkedStudentAvatar = _sessionAvatar;

    final SharedPreferences? prefs = await _prefs();
    if (prefs == null) return;
    await prefs.setString(_kLinkedId, id);
    if (_sessionStudentName != null) {
      await prefs.setString(_kLinkedName, _sessionStudentName!);
    }
    if (_sessionStudentCode != null) {
      await prefs.setString(_kLinkedCode, _sessionStudentCode!);
    }
    if (_sessionLevel != null) {
      await prefs.setString(_kLinkedLevel, _sessionLevel!);
    } else {
      // A different student without a grade must not inherit the previous
      // linked student's grade in the Parent screens.
      await prefs.remove(_kLinkedLevel);
    }
    if (_sessionAvatar != null) {
      await prefs.setString(_kLinkedAvatar, _sessionAvatar!);
    }
  }

  String _studentGradeKey(String studentId) =>
      _suffixedKey(_kStudentGrade, studentId);

  String _studentGradeCompletedKey(String studentId) =>
      _suffixedKey(_kStudentGradeCompleted, studentId);

  /// Owner the Surprise Box cooldown is keyed by (session student, else
  /// Firebase Auth uid, else the local offline bucket).
  String get _surpriseOwnerId =>
      _sessionStudentId ?? _authService.currentUserSafely?.uid ?? 'local';

  String _surpriseClaimKey(String ownerId) =>
      _suffixedKey(_kSurpriseLastClaim, ownerId);

  /// True when today's Surprise Box reward was already claimed.
  bool get hasClaimedSurpriseBoxToday =>
      hasClaimedSurpriseBoxOn(DateTime.now());

  bool hasClaimedSurpriseBoxOn(DateTime day) =>
      _surpriseLastClaimDayKey != null &&
      _surpriseLastClaimDayKey == _dayKey(day);

  /// Claims today's Surprise Box reward: awards real points/stars exactly
  /// once per owner per day (persisted locally + included in the shared
  /// progress snapshot every screen observes). Returns true only when a
  /// new reward was actually granted.
  Future<bool> claimSurpriseBox({DateTime? at}) async {
    final String dayKey = _dayKey(at ?? DateTime.now());
    final String ownerId = _surpriseOwnerId;

    final SharedPreferences? prefs = await _prefs();
    final String? storedClaim = prefs?.getString(_surpriseClaimKey(ownerId));
    if (storedClaim != null) {
      _surpriseLastClaimDayKey = storedClaim;
    }
    if (_surpriseLastClaimDayKey == dayKey) return false;

    final AppProgressSnapshot updated = _applyAward(
      activityId: 'surprise_box:$dayKey',
      points: surpriseBoxPoints,
      stars: surpriseBoxStars,
    );
    _recordActivityEvent();
    progress.value = updated;
    await _persistLocal();

    _surpriseLastClaimDayKey = dayKey;
    await prefs?.setString(_surpriseClaimKey(ownerId), dayKey);
    return true;
  }

  /// The id progress/drawings are keyed by: Firebase Auth uid when signed in
  /// that way, otherwise the Firestore-student session id.
  String? get effectiveUserId =>
      _authService.currentUserSafely?.uid ?? _sessionStudentId;

  bool get isSignedIn {
    final String? id = effectiveUserId;
    return id != null && id.isNotEmpty;
  }

  /// Persists a Firestore-students login (name + code) as the active session
  /// and loads/merges its progress.
  Future<void> establishStudentSession({
    required String studentId,
    required String name,
    String code = '',
    String? level,
    String? avatarPath,
  }) async {
    _sessionStudentId = studentId;
    _sessionStudentName = name;
    _sessionStudentCode = code;
    _sessionAvatar = avatarPath;
    _syncActiveStudentName();
    sessionAvatar.value = avatarPath ?? '';
    _sessionRestored = true;
    hasStudentSession.value = studentId.isNotEmpty;

    final SharedPreferences? prefs = await _prefs();

    // Resolve the saved grade for *this* student: an explicit valid level
    // (from the Firestore student/user profile at login) wins, otherwise
    // the grade previously saved for this student on this device. There is
    // deliberately no default — a missing grade means "not chosen yet".
    String? resolvedGrade = StudentGrade.normalizeGradeId(level);
    if (resolvedGrade == null && prefs != null && studentId.isNotEmpty) {
      resolvedGrade = StudentGrade.normalizeGradeId(
        prefs.getString(_studentGradeKey(studentId)),
      );
    }
    _sessionLevel = resolvedGrade;
    sessionGradeId.value = resolvedGrade ?? '';
    _gradeSelectionCompleted = resolvedGrade != null;
    _surpriseLastClaimDayKey = studentId.isNotEmpty
        ? prefs?.getString(_surpriseClaimKey(studentId))
        : null;

    if (prefs != null) {
      await prefs.setString(_kSessionId, studentId);
      await prefs.setString(_kSessionName, name);
      await prefs.setString(_kSessionCode, code);
      if (resolvedGrade != null) {
        await prefs.setString(_kSessionLevel, resolvedGrade);
        if (studentId.isNotEmpty) {
          await prefs.setString(_studentGradeKey(studentId), resolvedGrade);
          await prefs.setBool(_studentGradeCompletedKey(studentId), true);
        }
      } else {
        await prefs.remove(_kSessionLevel);
      }
      if (avatarPath != null) {
        await prefs.setString(_kSessionAvatar, avatarPath);
      }
    }

    // Remember this student as the linked record for the Parent screens
    // (survives a later student logout).
    await _saveLinkedRecord();

    await initialize();
  }

  /// Persists a newly selected avatar everywhere: in-memory Rx (all
  /// screens rebuild), SharedPreferences (survives restarts), and the
  /// Firestore `users/{effectiveId}` doc when reachable (best-effort).
  Future<void> updateSelectedAvatar(String avatarPath) async {
    _sessionAvatar = avatarPath;
    sessionAvatar.value = avatarPath;
    if (hasRealStudentSession) {
      _linkedStudentAvatar = avatarPath;
    }

    final SharedPreferences? prefs = await _prefs();
    await prefs?.setString(_kSessionAvatar, avatarPath);
    if (hasRealStudentSession) {
      await prefs?.setString(_kLinkedAvatar, avatarPath);
    }

    final String? userId = effectiveUserId;
    if (userId == null) return;
    try {
      await _firestoreService.updateUserAvatar(userId, avatarPath);
    } catch (_) {
      // Offline or rules denied: local persistence already applied.
    }
  }

  /// Updates the session display name (profile edit) and persists it.
  Future<void> updateSessionName(String name) async {
    _sessionStudentName = name;
    if (hasRealStudentSession) {
      _linkedStudentName = name;
    }
    _syncActiveStudentName();
    final SharedPreferences? prefs = await _prefs();
    await prefs?.setString(_kSessionName, name);
    if (hasRealStudentSession) {
      await prefs?.setString(_kLinkedName, name);
    }
  }

  /// Persists the student's grade selection immediately and marks the
  /// one-time initial selection as completed for that student.
  ///
  /// Writes, in order: the reactive [sessionGradeId] (every grade label in
  /// the app rebuilds), SharedPreferences (session + per-student keys +
  /// linked-student record, so it survives restarts/logouts on this
  /// device), and finally Firestore (`selectedLevel` + `grade` on both the
  /// `users` and `students` documents, best-effort when offline).
  Future<void> saveGradeSelection(String gradeId) async {
    final String? normalized = StudentGrade.normalizeGradeId(gradeId);
    if (normalized == null) return;

    _sessionLevel = normalized;
    sessionGradeId.value = normalized;
    _gradeSelectionCompleted = true;
    if (hasRealStudentSession) {
      _linkedStudentLevel = normalized;
    }

    final String ownerId =
        _sessionStudentId ?? _authService.currentUserSafely?.uid ?? 'local';

    final SharedPreferences? prefs = await _prefs();
    if (prefs != null) {
      await prefs.setString(_kSessionLevel, normalized);
      await prefs.setString(_studentGradeKey(ownerId), normalized);
      await prefs.setBool(_studentGradeCompletedKey(ownerId), true);
      if (hasRealStudentSession) {
        await prefs.setString(_kLinkedLevel, normalized);
      }
    }

    // Firestore mirror (best-effort): local persistence above already
    // applied, so an offline device still remembers the choice.
    final String? userId = effectiveUserId;
    if (userId != null) {
      try {
        await _firestoreService.updateUserGrade(userId, normalized);
      } catch (_) {
        // Offline or rules denied: the local copy remains authoritative.
      }
      try {
        await _firestoreService.updateStudentGrade(userId, normalized);
      } catch (_) {
        // The student-profile write is best-effort by design.
      }
    }
  }

  /// Alias kept for readability at call sites that "update" the grade.
  Future<void> updateSelectedGrade(String gradeId) =>
      saveGradeSelection(gradeId);

  /// Restores the persisted session (idempotent; called by [initialize]).
  Future<void> restoreSession() async {
    if (_sessionRestored) return;
    _sessionRestored = true;

    final SharedPreferences? prefs = await _prefs();
    if (prefs == null) return;

    final String? storedSessionId = prefs.getString(_kSessionId);
    if (storedSessionId == _legacyGuestSessionId) {
      // Guest login no longer exists: end the stale anonymous session and
      // remove its keys so this launch starts from Welcome / user selection.
      _sessionStudentId = null;
      await prefs.remove(_kSessionId);
      await prefs.remove(_kSessionName);
      await prefs.remove(_kSessionCode);
      await prefs.remove(_kSessionLevel);
      await prefs.remove(_kSessionAvatar);
      await prefs.remove(_studentGradeKey(_legacyGuestSessionId));
      await prefs.remove(_studentGradeCompletedKey(_legacyGuestSessionId));
      await prefs.remove(_surpriseClaimKey(_legacyGuestSessionId));
    } else {
      _sessionStudentId = storedSessionId;
    }
    _sessionStudentName = prefs.getString(_kSessionName);
    _sessionStudentCode = prefs.getString(_kSessionCode);
    _sessionLevel = StudentGrade.normalizeGradeId(
      prefs.getString(_kSessionLevel),
    );
    // Fall back to this student's own saved grade when the session key was
    // written by an older build without one.
    if (_sessionLevel == null &&
        _sessionStudentId != null &&
        _sessionStudentId!.isNotEmpty) {
      _sessionLevel = StudentGrade.normalizeGradeId(
        prefs.getString(_studentGradeKey(_sessionStudentId!)),
      );
    }
    _gradeSelectionCompleted = _sessionLevel != null;
    sessionGradeId.value = _sessionLevel ?? '';
    _sessionAvatar = prefs.getString(_kSessionAvatar);
    sessionAvatar.value = _sessionAvatar ?? '';
    hasStudentSession.value =
        _sessionStudentId != null && _sessionStudentId!.isNotEmpty;

    _linkedStudentId = prefs.getString(_kLinkedId);
    _linkedStudentName = prefs.getString(_kLinkedName);
    _linkedStudentCode = prefs.getString(_kLinkedCode);
    _linkedStudentLevel = StudentGrade.normalizeGradeId(
      prefs.getString(_kLinkedLevel),
    );
    _linkedStudentAvatar = prefs.getString(_kLinkedAvatar);
    _syncActiveStudentName();

    final String surpriseOwner =
        _sessionStudentId ?? effectiveUserId ?? 'local';
    _surpriseLastClaimDayKey = prefs.getString(
      _surpriseClaimKey(surpriseOwner),
    );
  }

  /// Signs out of Firebase (when applicable) and ends the *active* session.
  /// The linked-student record and that student's cached progress stay
  /// intact so the Parent flow (entered right after logout) still shows
  /// the same student's real identity and metrics.
  Future<void> signOutSession() async {
    try {
      if (_authService.currentUserSafely != null) {
        await _authService.signOut();
      }
    } catch (_) {
      // Offline / no Firebase app: clearing local state is enough.
    }
    await _endActiveSession();
  }

  Future<void> _endActiveSession() async {
    _sessionStudentId = null;
    _sessionStudentName = null;
    _sessionStudentCode = null;
    _sessionLevel = null;
    _gradeSelectionCompleted = false;
    sessionGradeId.value = '';
    _surpriseLastClaimDayKey = null;
    _sessionAvatar = null;
    sessionAvatar.value = _linkedStudentAvatar ?? '';
    hasStudentSession.value = false;
    _syncActiveStudentName();

    final SharedPreferences? prefs = await _prefs();
    if (prefs == null) return;
    await prefs.remove(_kSessionId);
    await prefs.remove(_kSessionName);
    await prefs.remove(_kSessionCode);
    await prefs.remove(_kSessionLevel);
    await prefs.remove(_kSessionAvatar);
  }

  /// Forgets [studentId] locally: ends the active session and/or clears the
  /// linked-student record when they point at this student, and drops the
  /// student's locally cached grade/progress keys.
  ///
  /// Used when a parent removes/unlinks a child so no greeting, Parent card
  /// or cached progress keeps presenting the removed child on this device.
  /// Exactly the matching identity is cleared; a different active student
  /// is left untouched.
  Future<void> forgetStudent(String studentId) async {
    if (studentId.isEmpty) return;
    final bool wasSession = _sessionStudentId == studentId;
    final bool wasLinked = _linkedStudentId == studentId;
    if (!wasSession && !wasLinked) return;

    if (wasSession) await _endActiveSession();

    final SharedPreferences? prefs = await _prefs();
    if (wasLinked) {
      _linkedStudentId = null;
      _linkedStudentName = null;
      _linkedStudentCode = null;
      _linkedStudentLevel = null;
      _linkedStudentAvatar = null;
      if (_sessionStudentId == null) sessionAvatar.value = '';
      if (prefs != null) {
        await prefs.remove(_kLinkedId);
        await prefs.remove(_kLinkedName);
        await prefs.remove(_kLinkedCode);
        await prefs.remove(_kLinkedLevel);
        await prefs.remove(_kLinkedAvatar);
      }
    }

    if (_loadedOwnerId == studentId) _loadedOwnerId = null;
    if (prefs != null) {
      await prefs.remove(_studentGradeKey(studentId));
      await prefs.remove(_studentGradeCompletedKey(studentId));
      await prefs.remove(_surpriseClaimKey(studentId));
      for (final String base in _progressKeyBases) {
        await prefs.remove(_suffixedKey(base, studentId));
      }
    }
    _syncActiveStudentName();
  }

  // ---------------------------------------------------------------------------
  // Loading / merging / persistence
  // ---------------------------------------------------------------------------

  Future<void> initialize() async {
    await restoreSession();

    // Owner resolution: active session first, then the linked student
    // (Parent view after student logout), so each student's cached
    // progress stays cleanly separated when accounts switch.
    final String? userId = effectiveUserId ?? _linkedStudentId;
    final String ownerKey = userId ?? 'local';

    final AppProgressSnapshot? local = await _restoreLocalSnapshot(ownerKey);
    if (local != null) {
      progress.value = local;
    } else if (_loadedOwnerId != ownerKey) {
      // Switching accounts (or first launch): never carry the previous
      // student's snapshot into this owner's state.
      progress.value = const AppProgressSnapshot.initial();
    }
    _loadedOwnerId = ownerKey;

    if (userId == null) {
      return;
    }

    isLoading.value = true;
    try {
      final List<ProgressSnapshot> progressDocs = await _firestoreService
          .getAllProgress(userId);

      final Set<String> lessonIds = <String>{
        ...progress.value.completedLessonIds,
      };
      final Set<String> homeworkIds = <String>{
        ...progress.value.completedHomeworkIds,
      };
      final Set<String> challengeIds = <String>{
        ...progress.value.completedChallengeIds,
      };
      final Map<String, int> earnedPointsByActivity = <String, int>{
        ...progress.value.earnedPointsByActivity,
      };
      final Map<String, int> earnedStarsByActivity = <String, int>{
        ...progress.value.earnedStarsByActivity,
      };

      for (final ProgressSnapshot doc in progressDocs) {
        lessonIds.addAll(doc.completedLessonIds);
        homeworkIds.addAll(doc.completedHomeworkIds);
        challengeIds.addAll(doc.completedChallengeIds);
        // Merge per-subject counters from this subject's document.
        _pointsBySubject[doc.subjectId] = math.max(
          _pointsBySubject[doc.subjectId] ?? 0,
          doc.totalPoints,
        );
        _starsBySubject[doc.subjectId] = math.max(
          _starsBySubject[doc.subjectId] ?? 0,
          doc.totalStars,
        );
        _lessonsBySubject[doc.subjectId] = math.max(
          _lessonsBySubject[doc.subjectId] ?? 0,
          doc.completedLessons,
        );
        _homeworksBySubject[doc.subjectId] = math.max(
          _homeworksBySubject[doc.subjectId] ?? 0,
          doc.completedHomeworks,
        );
        _challengesBySubject[doc.subjectId] = math.max(
          _challengesBySubject[doc.subjectId] ?? 0,
          doc.completedChallenges,
        );
        doc.earnedPointsByActivity.forEach((String key, int value) {
          earnedPointsByActivity[key] = math.max(
            earnedPointsByActivity[key] ?? 0,
            value,
          );
        });
        doc.earnedStarsByActivity.forEach((String key, int value) {
          earnedStarsByActivity[key] = math.max(
            earnedStarsByActivity[key] ?? 0,
            value,
          );
        });
      }

      progress.value = _snapshotFrom(
        lessonIds: lessonIds,
        homeworkIds: homeworkIds,
        challengeIds: challengeIds,
        earnedPointsByActivity: earnedPointsByActivity,
        earnedStarsByActivity: earnedStarsByActivity,
      );
      await _persistLocal();
    } catch (_) {
      // Offline or Firebase unavailable: keep the locally persisted state.
    } finally {
      isLoading.value = false;
    }
  }

  /// Full reset (used by tests and complete wipe flows): active session,
  /// linked-student record, and cached progress for known owners.
  Future<void> clear() async {
    final Set<String> owners = <String>{
      ?_sessionStudentId,
      ?_linkedStudentId,
      _loadedOwnerId ?? 'local',
      _legacyGuestSessionId,
      'local',
    };

    _sessionStudentId = null;
    _sessionStudentName = null;
    _sessionStudentCode = null;
    _sessionLevel = null;
    _gradeSelectionCompleted = false;
    sessionGradeId.value = '';
    _surpriseLastClaimDayKey = null;
    _sessionAvatar = null;
    _linkedStudentId = null;
    _linkedStudentName = null;
    _linkedStudentCode = null;
    _linkedStudentLevel = null;
    _linkedStudentAvatar = null;
    _loadedOwnerId = null;
    sessionAvatar.value = '';
    activeStudentName.value = 'بطلنا';
    _sessionRestored = false;
    _pointsBySubject.clear();
    _starsBySubject.clear();
    _lessonsBySubject.clear();
    _homeworksBySubject.clear();
    _challengesBySubject.clear();
    _quizzesBySubject.clear();
    _activityEventsByDay.clear();
    hasStudentSession.value = false;
    progress.value = const AppProgressSnapshot.initial();
    isLoading.value = false;

    final SharedPreferences? prefs = await _prefs();
    if (prefs != null) {
      await prefs.remove(_kSessionId);
      await prefs.remove(_kSessionName);
      await prefs.remove(_kSessionCode);
      await prefs.remove(_kSessionLevel);
      await prefs.remove(_kSessionAvatar);
      await prefs.remove(_kLinkedId);
      await prefs.remove(_kLinkedName);
      await prefs.remove(_kLinkedCode);
      await prefs.remove(_kLinkedLevel);
      await prefs.remove(_kLinkedAvatar);
      for (final String owner in owners) {
        await prefs.remove(_studentGradeKey(owner));
        await prefs.remove(_studentGradeCompletedKey(owner));
        await prefs.remove(_surpriseClaimKey(owner));
      }
      await prefs.remove(_kSurpriseLastClaim);
      for (final String owner in owners) {
        for (final String base in _progressKeyBases) {
          await prefs.remove(_suffixedKey(base, owner));
        }
        // Legacy unsuffixed keys from earlier versions.
        for (final String base in _progressKeyBases) {
          await prefs.remove(base);
        }
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Queries
  // ---------------------------------------------------------------------------

  bool isLessonCompleted(String lessonId) =>
      progress.value.completedLessonIds.contains(lessonId);

  bool isHomeworkCompleted(String homeworkId) =>
      progress.value.completedHomeworkIds.contains(homeworkId);

  bool isChallengeCompleted(String challengeId) =>
      progress.value.completedChallengeIds.contains(challengeId);

  int earnedPointsForActivity(String activityId) =>
      progress.value.earnedPointsByActivity[activityId] ?? 0;

  int earnedStarsForActivity(String activityId) =>
      progress.value.earnedStarsByActivity[activityId] ?? 0;

  // Per-subject aggregates (live counters behind subject challenge cards
  // and the parent reports).
  int earnedPointsForSubject(String subjectId) =>
      _pointsBySubject[subjectId] ?? 0;

  int earnedStarsForSubject(String subjectId) =>
      _starsBySubject[subjectId] ?? 0;

  int completedLessonsForSubject(String subjectId) =>
      _lessonsBySubject[subjectId] ?? 0;

  int completedHomeworksForSubject(String subjectId) =>
      _homeworksBySubject[subjectId] ?? 0;

  int completedChallengesForSubject(String subjectId) =>
      _challengesBySubject[subjectId] ?? 0;

  int completedQuizzesForSubject(String subjectId) =>
      _quizzesBySubject[subjectId] ?? 0;

  /// Earning activities recorded on [day] (local date).
  int activityEventsOn(DateTime day) => _activityEventsByDay[_dayKey(day)] ?? 0;

  /// Earning activities recorded between [from] and [to] inclusive.
  int activityEventsInRange(DateTime from, DateTime to) {
    final String fromKey = _dayKey(from);
    final String toKey = _dayKey(to);
    int total = 0;
    _activityEventsByDay.forEach((String key, int count) {
      if (key.compareTo(fromKey) >= 0 && key.compareTo(toKey) <= 0) {
        total += count;
      }
    });
    return total;
  }

  /// Distinct days with recorded activity between [from] and [to] inclusive.
  int activeDaysInRange(DateTime from, DateTime to) {
    final String fromKey = _dayKey(from);
    final String toKey = _dayKey(to);
    return _activityEventsByDay.keys
        .where(
          (String key) =>
              key.compareTo(fromKey) >= 0 && key.compareTo(toKey) <= 0,
        )
        .length;
  }

  /// Consecutive active days ending today (or yesterday if today is quiet).
  int currentStreakDays() {
    final DateTime now = DateTime.now();
    DateTime cursor = DateTime(now.year, now.month, now.day);
    if ((_activityEventsByDay[_dayKey(cursor)] ?? 0) == 0) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while ((_activityEventsByDay[_dayKey(cursor)] ?? 0) > 0) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static String _dayKey(DateTime day) {
    final String month = day.month.toString().padLeft(2, '0');
    final String date = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$date';
  }

  void _recordActivityEvent() {
    final String key = _dayKey(DateTime.now());
    _activityEventsByDay[key] = (_activityEventsByDay[key] ?? 0) + 1;
  }

  double subjectLessonProgress({
    required String subjectId,
    required int totalLessons,
  }) {
    if (totalLessons == 0) return 0;
    final int completed = progress.value.completedLessonIds
        .where((lessonId) => lessonId.startsWith('${subjectId}_'))
        .length;
    return completed / totalLessons;
  }

  // ---------------------------------------------------------------------------
  // Recording progress (local-first, Firestore-synced when possible)
  // ---------------------------------------------------------------------------

  /// Marks a homework as completed and (optionally) awards points/stars.
  /// Awards use the best-score rule: replaying never double-counts, but a
  /// better score tops the activity's earned total up.
  Future<void> saveHomeworkProgress({
    required String homeworkId,
    required bool isCompleted,
    int points = 0,
    int stars = 0,
    String? subjectId,
  }) async {
    if (!isCompleted) return;

    final bool isNewHomework = !progress.value.completedHomeworkIds.contains(
      homeworkId,
    );
    final Set<String> updatedIds = <String>{
      ...progress.value.completedHomeworkIds,
      homeworkId,
    };

    // Compute first, update counters/activity, then publish the snapshot
    // so listeners (Parent screens, achievements) rebuild with final data.
    final AppProgressSnapshot updated = _applyAward(
      activityId: homeworkId,
      points: points,
      stars: stars,
      subjectId: subjectId,
      homeworkIds: updatedIds,
    );
    if (isNewHomework && subjectId != null) {
      _homeworksBySubject[subjectId] =
          (_homeworksBySubject[subjectId] ?? 0) + 1;
    }
    _recordActivityEvent();
    progress.value = updated;

    await _persistLocal();
    if (subjectId != null) {
      await _syncToFirestore(subjectId);
    }
  }

  /// Marks a lesson as completed and awards its one-time points/stars.
  Future<void> completeLesson({
    required String subjectId,
    required String lessonId,
    int points = lessonCompletionPoints,
    int stars = lessonCompletionStars,
  }) async {
    final String awardKey = 'lesson:$lessonId';
    final bool alreadyAwarded =
        (progress.value.earnedPointsByActivity[awardKey] ?? 0) >= points &&
        (progress.value.earnedStarsByActivity[awardKey] ?? 0) >= stars;
    final bool alreadyCompleted = isLessonCompleted(lessonId);
    if (alreadyAwarded && alreadyCompleted) return;

    final Set<String> lessonIds = <String>{
      ...progress.value.completedLessonIds,
      lessonId,
    };

    final AppProgressSnapshot updated = _applyAward(
      activityId: awardKey,
      points: points,
      stars: stars,
      subjectId: subjectId,
      lessonIds: lessonIds,
    );
    if (!alreadyCompleted) {
      _lessonsBySubject[subjectId] = (_lessonsBySubject[subjectId] ?? 0) + 1;
    }
    _recordActivityEvent();
    progress.value = updated;

    await _persistLocal();
    await _syncToFirestore(subjectId);
  }

  /// Scores an activity, awards points/stars exactly once per best score,
  /// persists locally, and syncs to Firestore when a user id is available.
  Future<SolveResult> submitActivity({
    required String subjectId,
    required SolveActivity activity,
    required List<String?> selectedAnswers,
  }) async {
    int correctAnswers = 0;
    for (int index = 0; index < activity.questions.length; index++) {
      final String expectedAnswer = activity.questions[index].correctAnswer;
      final String selectedAnswer = selectedAnswers[index] ?? '';
      if (expectedAnswer == selectedAnswer) correctAnswers++;
    }

    final int totalQuestions = activity.questions.length;
    final double scoreRatio = totalQuestions == 0
        ? 0
        : correctAnswers / totalQuestions;
    final int earnedPoints = (activity.pointsReward * scoreRatio).round();
    final int earnedStars = activity.type == SolveActivityType.challenge
        ? _starsFromRatio(scoreRatio, maxStars: activity.starsReward)
        : _starsFromRatio(scoreRatio, maxStars: 3);

    final Set<String> homeworkIds = <String>{
      ...progress.value.completedHomeworkIds,
    };
    final Set<String> challengeIds = <String>{
      ...progress.value.completedChallengeIds,
    };
    if (activity.type == SolveActivityType.homework) {
      homeworkIds.add(activity.id);
    } else if (activity.type == SolveActivityType.challenge) {
      challengeIds.add(activity.id);
    }

    final bool wasAwardedBefore = progress.value.earnedPointsByActivity
        .containsKey(activity.id);

    final AppProgressSnapshot updated = _applyAward(
      activityId: activity.id,
      points: earnedPoints,
      stars: earnedStars,
      subjectId: subjectId,
      homeworkIds: homeworkIds,
      challengeIds: challengeIds,
    );

    if (!wasAwardedBefore) {
      switch (activity.type) {
        case SolveActivityType.homework:
          _homeworksBySubject[subjectId] =
              (_homeworksBySubject[subjectId] ?? 0) + 1;
        case SolveActivityType.challenge:
          _challengesBySubject[subjectId] =
              (_challengesBySubject[subjectId] ?? 0) + 1;
        case SolveActivityType.quiz:
          _quizzesBySubject[subjectId] =
              (_quizzesBySubject[subjectId] ?? 0) + 1;
      }
    }
    _recordActivityEvent();
    progress.value = updated;

    await _persistLocal();
    await _syncToFirestore(subjectId);

    // Replays report the activity's best earned total, matching the totals.
    return SolveResult(
      activity: activity,
      correctAnswers: correctAnswers,
      totalQuestions: totalQuestions,
      earnedPoints: earnedPointsForActivity(activity.id),
      earnedStars: earnedStarsForActivity(activity.id),
    );
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  AppProgressSnapshot _snapshotFrom({
    required Set<String> lessonIds,
    required Set<String> homeworkIds,
    required Set<String> challengeIds,
    required Map<String, int> earnedPointsByActivity,
    required Map<String, int> earnedStarsByActivity,
  }) {
    return AppProgressSnapshot(
      totalPoints: earnedPointsByActivity.values.fold<int>(
        0,
        (int a, int b) => a + b,
      ),
      totalStars: earnedStarsByActivity.values.fold<int>(
        0,
        (int a, int b) => a + b,
      ),
      completedLessons: lessonIds.length,
      completedHomeworks: homeworkIds.length,
      completedChallenges: challengeIds.length,
      completedLessonIds: lessonIds,
      completedHomeworkIds: homeworkIds,
      completedChallengeIds: challengeIds,
      earnedPointsByActivity: earnedPointsByActivity,
      earnedStarsByActivity: earnedStarsByActivity,
    );
  }

  /// Applies the best-score award rule and returns the updated snapshot.
  /// When [subjectId] is given, the per-subject totals grow by the delta
  /// only, so replays never double-count.
  AppProgressSnapshot _applyAward({
    required String activityId,
    required int points,
    required int stars,
    String? subjectId,
    Set<String>? lessonIds,
    Set<String>? homeworkIds,
    Set<String>? challengeIds,
  }) {
    final int previousPoints =
        progress.value.earnedPointsByActivity[activityId] ?? 0;
    final int previousStars =
        progress.value.earnedStarsByActivity[activityId] ?? 0;
    final int bestPoints = math.max(previousPoints, points);
    final int bestStars = math.max(previousStars, stars);

    if (subjectId != null) {
      _pointsBySubject[subjectId] =
          (_pointsBySubject[subjectId] ?? 0) + (bestPoints - previousPoints);
      _starsBySubject[subjectId] =
          (_starsBySubject[subjectId] ?? 0) + (bestStars - previousStars);
    }

    final Map<String, int> earnedPoints = <String, int>{
      ...progress.value.earnedPointsByActivity,
      activityId: bestPoints,
    };
    final Map<String, int> earnedStars = <String, int>{
      ...progress.value.earnedStarsByActivity,
      activityId: bestStars,
    };

    return _snapshotFrom(
      lessonIds: lessonIds ?? progress.value.completedLessonIds,
      homeworkIds: homeworkIds ?? progress.value.completedHomeworkIds,
      challengeIds: challengeIds ?? progress.value.completedChallengeIds,
      earnedPointsByActivity: earnedPoints,
      earnedStarsByActivity: earnedStars,
    );
  }

  /// Best-effort Firestore sync of the local snapshot for one subject.
  /// Silently skipped when there is no user id or Firebase is unavailable
  /// (local persistence remains the source of truth until then).
  Future<void> _syncToFirestore(String subjectId) async {
    final String? userId = effectiveUserId;
    if (userId == null) return;

    try {
      final ProgressSnapshot current = await _currentSubjectProgress(
        userId: userId,
        subjectId: subjectId,
      );

      final Map<String, int> earnedPoints = <String, int>{
        ...current.earnedPointsByActivity,
      };
      progress.value.earnedPointsByActivity.forEach((String key, int value) {
        earnedPoints[key] = math.max(earnedPoints[key] ?? 0, value);
      });
      final Map<String, int> earnedStars = <String, int>{
        ...current.earnedStarsByActivity,
      };
      progress.value.earnedStarsByActivity.forEach((String key, int value) {
        earnedStars[key] = math.max(earnedStars[key] ?? 0, value);
      });

      final ProgressSnapshot updated = current.copyWith(
        completedLessons: progress.value.completedLessonIds.length,
        completedHomeworks: progress.value.completedHomeworkIds.length,
        completedChallenges: progress.value.completedChallengeIds.length,
        totalPoints: earnedPoints.values.fold<int>(0, (int a, int b) => a + b),
        totalStars: earnedStars.values.fold<int>(0, (int a, int b) => a + b),
        completedLessonIds: progress.value.completedLessonIds.toList(),
        completedHomeworkIds: progress.value.completedHomeworkIds.toList(),
        completedChallengeIds: progress.value.completedChallengeIds.toList(),
        earnedPointsByActivity: earnedPoints,
        earnedStarsByActivity: earnedStars,
        updatedAt: DateTime.now(),
      );

      await _firestoreService.saveProgress(updated);
    } catch (_) {
      // Offline / rules denied: local state already persisted above.
    }
  }

  Future<ProgressSnapshot> _currentSubjectProgress({
    required String userId,
    required String subjectId,
  }) async {
    final ProgressSnapshot? existing = await _firestoreService.getProgress(
      userId: userId,
      subjectId: subjectId,
    );

    return existing ??
        ProgressSnapshot(
          id: subjectId,
          userId: userId,
          subjectId: subjectId,
          completedLessons: 0,
          completedChallenges: 0,
          completedHomeworks: 0,
          totalPoints: 0,
          totalStars: 0,
          updatedAt: DateTime.now(),
        );
  }

  int _starsFromRatio(double ratio, {required int maxStars}) {
    if (ratio >= 1) return maxStars;
    if (ratio >= 0.66) return maxStars > 1 ? maxStars - 1 : 1;
    if (ratio > 0) return 1;
    return 0;
  }

  // ---------------------------------------------------------------------------
  // Local persistence (SharedPreferences)
  // ---------------------------------------------------------------------------

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  Future<void> _persistLocal() async {
    final SharedPreferences? prefs = await _prefs();
    if (prefs == null) return;

    final String owner = _cacheOwnerId;
    final AppProgressSnapshot snapshot = progress.value;
    await prefs.setStringList(
      _suffixedKey(_kLessonIds, owner),
      snapshot.completedLessonIds.toList(),
    );
    await prefs.setStringList(
      _suffixedKey(_kHomeworkIds, owner),
      snapshot.completedHomeworkIds.toList(),
    );
    await prefs.setStringList(
      _suffixedKey(_kChallengeIds, owner),
      snapshot.completedChallengeIds.toList(),
    );
    await prefs.setStringList(
      _suffixedKey(_kEarnedPoints, owner),
      _encodeAwardMap(snapshot.earnedPointsByActivity),
    );
    await prefs.setStringList(
      _suffixedKey(_kEarnedStars, owner),
      _encodeAwardMap(snapshot.earnedStarsByActivity),
    );
    await prefs.setStringList(
      _suffixedKey(_kPointsBySubject, owner),
      _encodeAwardMap(_pointsBySubject),
    );
    await prefs.setStringList(
      _suffixedKey(_kStarsBySubject, owner),
      _encodeAwardMap(_starsBySubject),
    );
    await prefs.setStringList(
      _suffixedKey(_kLessonsBySubject, owner),
      _encodeAwardMap(_lessonsBySubject),
    );
    await prefs.setStringList(
      _suffixedKey(_kHomeworksBySubject, owner),
      _encodeAwardMap(_homeworksBySubject),
    );
    await prefs.setStringList(
      _suffixedKey(_kChallengesBySubject, owner),
      _encodeAwardMap(_challengesBySubject),
    );
    await prefs.setStringList(
      _suffixedKey(_kQuizzesBySubject, owner),
      _encodeAwardMap(_quizzesBySubject),
    );
    await prefs.setStringList(
      _suffixedKey(_kActivityDays, owner),
      _encodeAwardMap(_activityEventsByDay),
    );
  }

  Future<AppProgressSnapshot?> _restoreLocalSnapshot(String owner) async {
    final SharedPreferences? prefs = await _prefs();
    if (prefs == null) return null;

    // Restore per-subject counters + activity log alongside the snapshot.
    _pointsBySubject
      ..clear()
      ..addAll(
        _decodeAwardMap(
          prefs.getStringList(_suffixedKey(_kPointsBySubject, owner)) ??
              const <String>[],
        ),
      );
    _starsBySubject
      ..clear()
      ..addAll(
        _decodeAwardMap(
          prefs.getStringList(_suffixedKey(_kStarsBySubject, owner)) ??
              const <String>[],
        ),
      );
    _lessonsBySubject
      ..clear()
      ..addAll(
        _decodeAwardMap(
          prefs.getStringList(_suffixedKey(_kLessonsBySubject, owner)) ??
              const <String>[],
        ),
      );
    _homeworksBySubject
      ..clear()
      ..addAll(
        _decodeAwardMap(
          prefs.getStringList(_suffixedKey(_kHomeworksBySubject, owner)) ??
              const <String>[],
        ),
      );
    _challengesBySubject
      ..clear()
      ..addAll(
        _decodeAwardMap(
          prefs.getStringList(_suffixedKey(_kChallengesBySubject, owner)) ??
              const <String>[],
        ),
      );
    _quizzesBySubject
      ..clear()
      ..addAll(
        _decodeAwardMap(
          prefs.getStringList(_suffixedKey(_kQuizzesBySubject, owner)) ??
              const <String>[],
        ),
      );
    _activityEventsByDay
      ..clear()
      ..addAll(
        _decodeAwardMap(
          prefs.getStringList(_suffixedKey(_kActivityDays, owner)) ??
              const <String>[],
        ),
      );

    final List<String> lessonIds =
        prefs.getStringList(_suffixedKey(_kLessonIds, owner)) ??
        const <String>[];
    final List<String> homeworkIds =
        prefs.getStringList(_suffixedKey(_kHomeworkIds, owner)) ??
        const <String>[];
    final List<String> challengeIds =
        prefs.getStringList(_suffixedKey(_kChallengeIds, owner)) ??
        const <String>[];
    final Map<String, int> earnedPoints = _decodeAwardMap(
      prefs.getStringList(_suffixedKey(_kEarnedPoints, owner)) ??
          const <String>[],
    );
    final Map<String, int> earnedStars = _decodeAwardMap(
      prefs.getStringList(_suffixedKey(_kEarnedStars, owner)) ??
          const <String>[],
    );

    if (lessonIds.isEmpty &&
        homeworkIds.isEmpty &&
        challengeIds.isEmpty &&
        earnedPoints.isEmpty &&
        earnedStars.isEmpty) {
      return null;
    }

    return _snapshotFrom(
      lessonIds: lessonIds.toSet(),
      homeworkIds: homeworkIds.toSet(),
      challengeIds: challengeIds.toSet(),
      earnedPointsByActivity: earnedPoints,
      earnedStarsByActivity: earnedStars,
    );
  }

  List<String> _encodeAwardMap(Map<String, int> awards) {
    return awards.entries
        .map((MapEntry<String, int> entry) => '${entry.key}=${entry.value}')
        .toList();
  }

  Map<String, int> _decodeAwardMap(List<String> encoded) {
    final Map<String, int> awards = <String, int>{};
    for (final String entry in encoded) {
      final int separator = entry.lastIndexOf('=');
      if (separator <= 0) continue;
      final String key = entry.substring(0, separator);
      final int? value = int.tryParse(entry.substring(separator + 1));
      if (value != null) {
        awards[key] = value;
      }
    }
    return awards;
  }
}
