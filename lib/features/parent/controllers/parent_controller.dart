import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/grade/student_grade.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/models.dart';
import '../../../data/services/app_progress_service.dart';
import '../../../data/services/classroom_service.dart';
import '../../../data/services/content_service.dart';
import '../../../data/services/parent_session.dart';
import '../models/parent_models.dart';

/// Arabic week names ordered from Saturday (start of the school week).
const List<String> parentDayNames = <String>[
  'السبت',
  'الأحد',
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
];

/// Saturday-first index for today (Saturday = 0, Sunday = 1, ...).
int parentTodayIndex() {
  return (DateTime.now().weekday + 1) % 7;
}

class _SubjectDef {
  const _SubjectDef(this.id, this.name, this.color);

  final String id;
  final String name;
  final Color color;
}

class _SubjectTotals {
  const _SubjectTotals({
    this.lessons = 0,
    this.homeworks = 0,
    this.challenges = 0,
    this.quizzes = 0,
  });

  final int lessons;
  final int homeworks;
  final int challenges;
  final int quizzes;

  int get total => lessons + homeworks + challenges + quizzes;
}

/// Shared reactive state for the whole parent experience.
///
/// Everything is derived from the **currently logged-in student**
/// (`AppProgressService` session + progress) rather than demo fixtures:
/// children list, KPIs, weekly activity, progress snapshots, badges and
/// subject reports all rebuild whenever the student earns points/completes
/// activities. Parent-added children, schedules and control settings are
/// persisted locally (SharedPreferences) and restored on launch.
class ParentController extends GetxController {
  ParentController({
    ClassroomService? classroomService,
    ParentSession? parentSession,
  }) : _classroom = classroomService ?? ClassroomService(),
       _parentSession = parentSession ?? ParentSession.instance;

  static const List<_SubjectDef> _subjectDefs = <_SubjectDef>[
    _SubjectDef('arabic', 'اللغة العربية', ParentColors.accentTeal),
    _SubjectDef('math', 'الرياضيات', ParentColors.royalBlue),
    _SubjectDef('science', 'العلوم', ParentColors.warning),
    _SubjectDef('english', 'English', ParentColors.info),
  ];

  static const String _kTasks = 'parent_tasks';
  static const String _kCustomChildren = 'parent_custom_children';
  static const String _kActiveChildId = 'parent_active_child_id';
  static const String _kScreenTime = 'parent_screen_time_limit';
  static const String _kBedtimeLock = 'parent_bedtime_lock';
  static const String _kSoundEffects = 'parent_sound_effects';
  static const String _kSubjectVisibility = 'parent_subject_visibility';
  static const String _kReadNotifications = 'parent_read_notifications';
  static const String _kRemovedChildren = 'parent_removed_child_ids';

  static const ParentChild _placeholderChild = ParentChild(
    id: 'none',
    name: 'لا يوجد طالب مرتبط بعد',
    grade: '—',
    loginCode: '—',
    accent: ParentColors.slateText,
  );

  final AppProgressService _service = AppProgressService.instance;
  final ClassroomService _classroom;
  final ParentSession _parentSession;

  StreamSubscription<List<StudentModel>>? _studentsSubscription;
  StreamSubscription<List<AppNotificationModel>>? _notificationsSubscription;
  final RxList<StudentModel> _linkedStudents = <StudentModel>[].obs;

  /// Stable id used inside `students.parentIds` for the signed-in parent.
  final RxString parentUid = ''.obs;

  /// Bumped on every student-progress change so computed getters
  /// ([progressSnapshot], [badges], [weeklyActivityValues]) rebuild inside
  /// `Obx` builders.
  final RxInt metricsRevision = 0.obs;

  final Map<String, _SubjectTotals> _subjectTotals = <String, _SubjectTotals>{};
  final List<ParentChild> _customChildren = <ParentChild>[];
  final Set<String> _readNotificationIds = <String>{};

  /// Children removed during this session. The remote stream may still emit
  /// them for a moment before the deletion/array-remove propagates, so they
  /// are filtered out until an explicit re-link clears the guard.
  final Set<String> _removedChildIds = <String>{};
  String? _activeChildId;
  bool _closed = false;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  Worker? _gradeWorker;
  Worker? _avatarWorker;

  @override
  void onInit() {
    super.onInit();
    _service.progress.addListener(_onStudentProgressChanged);
    _service.hasStudentSession.addListener(_onStudentProgressChanged);
    // The saved grade is part of the linked-student identity: rebuild the
    // children list (and grade-scoped subject totals) the moment it changes.
    _gradeWorker = ever<String>(_service.sessionGradeId, (String _) {
      metricsRevision.value++;
      _refreshFromStudent();
      unawaited(_loadSubjectTotals());
    });
    // Same for the selected character: Parent cards show the linked
    // student's current avatar and must follow reselection instantly.
    _avatarWorker = ever<String>(_service.sessionAvatar, (String _) {
      if (_closed) return;
      _refreshFromStudent();
    });

    // Restore persisted parent state, then rebuild from the live session.
    // initialize() also loads the linked student's cached progress (used
    // after the student logs out) so Parent metrics are correct on entry.
    unawaited(_restoreParentPrefs().then((_) => _refreshFromStudent()));
    unawaited(_service.initialize().then((_) => _refreshFromStudent()));
    unawaited(_loadSubjectTotals());
    unawaited(_initParentIdentity());

    _refreshFromStudent();
  }

  @override
  void onClose() {
    _closed = true;
    _gradeWorker?.dispose();
    _avatarWorker?.dispose();
    _studentsSubscription?.cancel();
    _notificationsSubscription?.cancel();
    _service.progress.removeListener(_onStudentProgressChanged);
    _service.hasStudentSession.removeListener(_onStudentProgressChanged);
    super.onClose();
  }

  Future<void> _initParentIdentity() async {
    final String id = await _parentSession.ensure();
    if (_closed) return;
    parentUid.value = id;

    _studentsSubscription?.cancel();
    _studentsSubscription = _classroom
        .watchStudentsForParent(id)
        .listen(
          (List<StudentModel> students) {
            if (_closed) return;
            _linkedStudents.assignAll(students);
            _refreshFromStudent();
          },
          onError: (Object _) {
            // Offline reads fall back to the locally cached children.
          },
        );

    _notificationsSubscription?.cancel();
    _notificationsSubscription = _classroom
        .watchNotificationsForParent(id)
        .listen(
          (List<AppNotificationModel> items) {
            if (_closed) return;
            _applyRemoteNotifications(items);
          },
          onError: (Object _) {
            // Keep the locally known read state on a network failure.
          },
        );
  }

  void _applyRemoteNotifications(List<AppNotificationModel> items) {
    final List<ParentNotification> mapped = items
        .map(ParentNotification.fromAppNotification)
        .map(
          (ParentNotification item) => item.copyWith(
            isRead: item.isRead || _readNotificationIds.contains(item.id),
          ),
        )
        .toList();
    mapped.sort(
      (ParentNotification a, ParentNotification b) =>
          (b.createdAt ?? DateTime(2000)).compareTo(
            a.createdAt ?? DateTime(2000),
          ),
    );
    notifications.assignAll(mapped);
  }

  void _onStudentProgressChanged() {
    if (_closed) return;
    metricsRevision.value++;
    _refreshFromStudent();
  }

  // ---------------------------------------------------------------------------
  // Children (dynamic: session student + parent-added children)
  // ---------------------------------------------------------------------------
  final RxList<ParentChild> children = <ParentChild>[_placeholderChild].obs;

  final RxInt activeChildIndex = 0.obs;

  ParentChild get activeChild {
    if (children.isEmpty) return _placeholderChild;
    final int index = activeChildIndex.value.clamp(0, children.length - 1);
    return children[index];
  }

  bool get hasRealChildren =>
      children.any((ParentChild child) => child.id != _placeholderChild.id);

  List<ParentChild> get switcherChildren => children
      .where((ParentChild child) => child.id != _placeholderChild.id)
      .toList(growable: false);

  void selectChild(int index) {
    if (index < 0 || index >= children.length) return;
    activeChildIndex.value = index;
    _activeChildId = children[index].id;
    unawaited(_persistParentState());
  }

  void _refreshFromStudent() {
    if (_closed) return;

    final List<ParentChild> built = <ParentChild>[];
    final Set<String> seenIds = <String>{};

    // Primary student: active session when present, otherwise the last
    // linked student (kept across student logout/login cycles).
    final ParentChild? primaryChild = _primaryStudentChild();
    if (primaryChild != null && !_removedChildIds.contains(primaryChild.id)) {
      built.add(primaryChild);
      seenIds.add(primaryChild.id);
    }

    // Real Firestore students whose `parentIds` contains this parent.
    for (final StudentModel student in _linkedStudents) {
      if (_removedChildIds.contains(student.studentId)) continue;
      if (seenIds.contains(student.studentId)) continue;
      final ParentChild child = _studentToChild(student);
      built.add(child);
      seenIds.add(child.id);
    }

    // Locally cached children (offline-first + newly created profiles).
    for (final ParentChild custom in _customChildren) {
      if (_removedChildIds.contains(custom.id)) continue;
      if (seenIds.contains(custom.id)) continue;
      built.add(custom);
      seenIds.add(custom.id);
    }

    if (built.isEmpty) {
      built.add(_placeholderChild);
    }

    children.assignAll(built);

    final int restoredIndex = _activeChildId == null
        ? -1
        : built.indexWhere((ParentChild child) => child.id == _activeChildId);
    activeChildIndex.value = restoredIndex >= 0
        ? restoredIndex
        : activeChildIndex.value.clamp(0, built.length - 1).toInt();

    subjectReports.assignAll(_buildReports());
  }

  ParentChild _studentToChild(StudentModel student) {
    final String? gradeLabel = student.gradeLabel.isEmpty
        ? null
        : student.gradeLabel;
    return ParentChild(
      id: student.studentId,
      name: student.fullName.isEmpty ? 'بطلنا' : student.fullName,
      grade: gradeLabel ?? '—',
      loginCode: student.loginCode.isEmpty ? '—' : student.loginCode,
      accent: _accentFor(student.studentId),
      username: student.username,
      parentLinkCode: student.parentLinkCode,
      avatarPath: student.avatarPath,
      dailyMinutes: student.dailyMinutes,
      overallCompletion: student.overallCompletion,
      streakDays: student.streakDays,
    );
  }

  Color _accentFor(String id) {
    const List<Color> accents = <Color>[
      ParentColors.royalBlue,
      ParentColors.accentTeal,
      ParentColors.warning,
      ParentColors.info,
      ParentColors.chartViolet,
    ];
    final int hash = id.codeUnits.fold<int>(
      0,
      (int sum, int unit) => sum + unit,
    );
    return accents[hash % accents.length];
  }

  /// The student this device is linked to: the active session student
  /// when signed in, otherwise the last linked student record (which
  /// survives student logout so Parent screens stay accurate).
  ParentChild? _primaryStudentChild() {
    final String? sessionId = _service.sessionStudentId;
    if (sessionId != null && sessionId.isNotEmpty) {
      return _buildStudentChild(
        id: sessionId,
        name: _service.sessionStudentName ?? 'بطلنا',
        code: _service.sessionStudentCode ?? '',
        level: _service.sessionLevel,
      );
    }

    if (_service.hasLinkedStudent) {
      return _buildStudentChild(
        id: _service.linkedStudentId!,
        name: _service.linkedStudentName ?? 'بطلنا',
        code: _service.linkedStudentCode ?? '',
        level: _service.linkedStudentLevel,
      );
    }

    return null;
  }

  ParentChild _buildStudentChild({
    required String id,
    required String name,
    required String code,
    required String? level,
  }) {
    final AppProgressSnapshot snapshot = _service.progress.value;

    final String sessionAvatar = _service.sessionAvatar.value;
    return ParentChild(
      id: id,
      name: name,
      grade: _gradeLabel(level),
      loginCode: code.isNotEmpty ? code : '—',
      accent: ParentColors.royalBlue,
      avatarPath: sessionAvatar.isNotEmpty
          ? sessionAvatar
          : _service.linkedStudentAvatar,
      // Derived from today's recorded earning activities (5 min each).
      dailyMinutes: _service.activityEventsOn(DateTime.now()) * 5,
      overallCompletion: _overallPercent(snapshot),
      streakDays: _service.currentStreakDays(),
    );
  }

  int _overallPercent(AppProgressSnapshot snapshot) {
    final int completed =
        snapshot.completedLessons +
        snapshot.completedHomeworks +
        snapshot.completedChallenges;
    final int total = _knownTotals.total;
    if (total <= 0) return 0;
    return (completed / total * 100).round().clamp(0, 100);
  }

  _SubjectTotals get _knownTotals {
    int lessons = 0;
    int homeworks = 0;
    int challenges = 0;
    int quizzes = 0;
    for (final _SubjectTotals totals in _subjectTotals.values) {
      lessons += totals.lessons;
      homeworks += totals.homeworks;
      challenges += totals.challenges;
      quizzes += totals.quizzes;
    }
    return _SubjectTotals(
      lessons: lessons,
      homeworks: homeworks,
      challenges: challenges,
      quizzes: quizzes,
    );
  }

  String _gradeLabel(String? level) {
    if (level == null || level.trim().isEmpty) return '—';
    // Canonical grades 1–3 share the student's exact saved-grade label.
    final String canonical = StudentGrade.parentTitleForId(level, fallback: '');
    if (canonical.isNotEmpty) return canonical;
    final String trimmed = level.trim();
    final RegExpMatch? match = RegExp(r'grade[_-]?(\d+)').firstMatch(trimmed);
    if (match != null) {
      const List<String> ordinals = <String>[
        'الأول',
        'الثاني',
        'الثالث',
        'الرابع',
        'الخامس',
        'السادس',
      ];
      final int? number = int.tryParse(match.group(1) ?? '');
      if (number != null && number >= 4 && number <= ordinals.length) {
        return 'الصف ${ordinals[number - 1]} الابتدائي';
      }
    }
    return trimmed;
  }

  /// Grade label of the currently active child, for screens that bind to
  /// the active linked student (dashboard, reports, progress, controls).
  String get activeChildGradeLabel => activeChild.grade;

  // ---------------------------------------------------------------------------
  // Child progress (derived from recorded activity)
  // ---------------------------------------------------------------------------
  final RxInt selectedTimeframe = 0.obs;

  static const List<String> timeframeLabels = <String>[
    'هذا الأسبوع',
    'هذا الشهر',
    'الفصل الدراسي',
  ];

  ParentProgressSnapshot get progressSnapshot {
    // Subscribe Obx builders to student-progress changes.
    metricsRevision.value;

    final AppProgressSnapshot snapshot = _service.progress.value;
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    final DateTime from;
    final int windowDays;
    switch (selectedTimeframe.value) {
      case 0:
        from = today.subtract(const Duration(days: 6));
        windowDays = 7;
      case 1:
        from = today.subtract(const Duration(days: 29));
        windowDays = 30;
      default:
        from = DateTime(2000);
        windowDays = 120;
    }

    final int events = _service.activityEventsInRange(from, today);
    final int activeDays = _service.activeDaysInRange(from, today);
    final int allCompleted =
        snapshot.completedLessons +
        snapshot.completedHomeworks +
        snapshot.completedChallenges;

    return ParentProgressSnapshot(
      overallPercent: _overallPercent(snapshot),
      attendancePercent: windowDays <= 0
          ? 0
          : (activeDays / windowDays * 100).round().clamp(0, 100),
      tasksDone: selectedTimeframe.value == 2 ? allCompleted : events,
      tasksTotal: _knownTotals.total > 0
          ? _knownTotals.total
          : (selectedTimeframe.value == 2 ? allCompleted : events),
      rankLabel: _rankLabel(snapshot.totalPoints),
      streakDays: _service.currentStreakDays(),
    );
  }

  String _rankLabel(int totalPoints) {
    if (totalPoints <= 0) return 'بدون ترتيب بعد';
    if (totalPoints < 100) return 'في البداية';
    if (totalPoints < 300) return 'متقدم';
    return 'بطل المجموعة';
  }

  void selectTimeframe(int index) {
    if (index < 0 || index >= timeframeLabels.length) return;
    selectedTimeframe.value = index;
  }

  /// Earned badges derived from real completion counters.
  List<ParentBadge> get badges {
    metricsRevision.value;
    final AppProgressSnapshot snapshot = _service.progress.value;
    final int streak = _service.currentStreakDays();

    return <ParentBadge>[
      ParentBadge(
        title: 'قارئ متميز',
        description: 'أكملت 5 دروس',
        icon: Icons.menu_book_rounded,
        color: ParentColors.accentTeal,
        isEarned: snapshot.completedLessons >= 5,
      ),
      ParentBadge(
        title: 'سلسلة 5 أيام',
        description: 'تعلّمت 5 أيام متتالية',
        icon: Icons.local_fire_department_rounded,
        color: ParentColors.warning,
        isEarned: streak >= 5,
      ),
      ParentBadge(
        title: 'بطل الرياضيات',
        description: 'أنجزت 3 أنشطة رياضيات',
        icon: Icons.functions_rounded,
        color: ParentColors.royalBlue,
        isEarned:
            _service.completedHomeworksForSubject('math') +
                _service.completedChallengesForSubject('math') >=
            3,
      ),
      ParentBadge(
        title: 'مستكشف العلوم',
        description: 'أكملت 3 دروس علوم',
        icon: Icons.science_rounded,
        color: ParentColors.chartViolet,
        isEarned: _service.completedLessonsForSubject('science') >= 3,
      ),
    ];
  }

  /// Saturday-first activity counts for the current week, normalized 0..1.
  List<double> get weeklyActivityValues {
    metricsRevision.value;
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime weekStart = today.subtract(
      Duration(days: parentTodayIndex()),
    );

    final List<int> counts = List<int>.generate(
      parentDayNames.length,
      (int index) =>
          _service.activityEventsOn(weekStart.add(Duration(days: index))),
    );
    final int maxCount = counts.fold<int>(0, (int a, int b) => a > b ? a : b);
    if (maxCount <= 0) {
      return List<double>.filled(parentDayNames.length, 0);
    }
    return counts.map((int count) => count / maxCount).toList();
  }

  /// Week-over-week activity trend label (derived; '—' with no data yet).
  String get weeklyTrendLabel {
    metricsRevision.value;
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime weekStart = today.subtract(
      Duration(days: parentTodayIndex()),
    );
    final int thisWeek = _service.activityEventsInRange(
      weekStart,
      weekStart.add(const Duration(days: 6)),
    );
    final int lastWeek = _service.activityEventsInRange(
      weekStart.subtract(const Duration(days: 7)),
      weekStart.subtract(const Duration(days: 1)),
    );
    if (thisWeek == 0 && lastWeek == 0) return '—';
    if (lastWeek == 0) return '+100%';
    final int change = ((thisWeek - lastWeek) / lastWeek * 100).round();
    return change >= 0 ? '+$change%' : '$change%';
  }

  // ---------------------------------------------------------------------------
  // Subject reports (derived per subject)
  // ---------------------------------------------------------------------------
  final RxInt selectedSubjectIndex = 0.obs;

  final RxList<ParentSubjectReport> subjectReports =
      <ParentSubjectReport>[].obs;

  ParentSubjectReport get selectedReport {
    if (subjectReports.isEmpty) {
      const _SubjectDef def = _SubjectDef(
        'arabic',
        'اللغة العربية',
        ParentColors.accentTeal,
      );
      return ParentSubjectReport(
        name: def.name,
        color: def.color,
        lessonsDone: 0,
        lessonsTotal: 0,
        homeworksDone: 0,
        homeworksTotal: 0,
        quizzesDone: 0,
        quizzesTotal: 0,
      );
    }
    final int index = selectedSubjectIndex.value.clamp(
      0,
      subjectReports.length - 1,
    );
    return subjectReports[index];
  }

  List<String> get subjectNames =>
      _subjectDefs.map((_SubjectDef def) => def.name).toList();

  void selectSubject(int index) {
    if (index < 0 || index >= _subjectDefs.length) return;
    selectedSubjectIndex.value = index;
  }

  List<ParentSubjectReport> _buildReports() {
    return _subjectDefs.map((_SubjectDef def) {
      final _SubjectTotals? totals = _subjectTotals[def.id];
      final int lessonsDone = _service.completedLessonsForSubject(def.id);
      final int homeworksDone = _service.completedHomeworksForSubject(def.id);
      final int quizzesDone =
          _service.completedQuizzesForSubject(def.id) +
          _service.completedChallengesForSubject(def.id);

      return ParentSubjectReport(
        name: def.name,
        color: def.color,
        lessonsDone: lessonsDone,
        lessonsTotal: totals?.lessons ?? lessonsDone,
        homeworksDone: homeworksDone,
        homeworksTotal: totals?.homeworks ?? homeworksDone,
        quizzesDone: quizzesDone,
        quizzesTotal: totals?.quizzes ?? quizzesDone,
      );
    }).toList();
  }

  Future<void> _loadSubjectTotals() async {
    final ContentService content = ContentService();
    // Totals belong to the active linked student's grade.
    final String? grade =
        _service.activeGradeId ??
        StudentGrade.normalizeGradeId(activeChild.grade);
    for (final _SubjectDef def in _subjectDefs) {
      try {
        final List<Lesson> lessons = await content.getLessons(
          def.id,
          grade: grade,
        );
        final List<Homework> homeworks = await content.getHomeworks(
          def.id,
          grade: grade,
        );
        final List<Challenge> challenges = await content.getChallenges(
          def.id,
          grade: grade,
        );
        int quizzes = challenges.length;
        try {
          final List<QuizQuestion> questions = await content.getQuizQuestions(
            def.id,
            grade: grade,
          );
          if (questions.isNotEmpty) quizzes = questions.length;
        } catch (_) {
          // Quiz totals stay at the challenge count when unavailable.
        }
        _subjectTotals[def.id] = _SubjectTotals(
          lessons: lessons.length,
          homeworks: homeworks.length,
          challenges: challenges.length,
          quizzes: quizzes,
        );
      } catch (_) {
        _subjectTotals[def.id] = const _SubjectTotals();
      }
    }
    _refreshFromStudent();
  }

  // ---------------------------------------------------------------------------
  // Notifications & teacher insight
  // ---------------------------------------------------------------------------
  final RxBool showUnreadOnly = false.obs;

  final RxList<ParentNotification> notifications = <ParentNotification>[].obs;

  int get unreadCount =>
      notifications.where((ParentNotification item) => !item.isRead).length;

  List<ParentNotification> get visibleNotifications {
    if (!showUnreadOnly.value) return notifications;
    return notifications
        .where((ParentNotification item) => !item.isRead)
        .toList();
  }

  void setUnreadFilter(bool unreadOnly) {
    showUnreadOnly.value = unreadOnly;
  }

  void toggleNotificationRead(String id) {
    final int index = notifications.indexWhere(
      (ParentNotification item) => item.id == id,
    );
    if (index == -1) return;
    final bool nowRead = !notifications[index].isRead;
    if (nowRead) {
      _readNotificationIds.add(id);
    } else {
      _readNotificationIds.remove(id);
    }
    notifications[index] = notifications[index].copyWith(isRead: nowRead);
    unawaited(_persistParentState());
    if (nowRead) {
      final String uid = parentUid.value;
      if (uid.isNotEmpty) {
        unawaited(_classroom.markNotificationRead(id, uid));
      }
    }
  }

  void markAllNotificationsRead() {
    final List<String> ids = notifications
        .map((ParentNotification item) => item.id)
        .toList(growable: false);
    _readNotificationIds.addAll(ids);
    notifications.assignAll(
      notifications.map(
        (ParentNotification item) => item.copyWith(isRead: true),
      ),
    );
    unawaited(_persistParentState());
    final String uid = parentUid.value;
    if (uid.isNotEmpty && ids.isNotEmpty) {
      unawaited(_classroom.markNotificationsRead(ids, uid));
    }
  }

  // ---------------------------------------------------------------------------
  // Schedules & tasks (persisted locally)
  // ---------------------------------------------------------------------------
  final RxInt selectedDay = parentTodayIndex().obs;

  final RxList<ParentTask> tasks = <ParentTask>[].obs;

  int get todayIndex => parentTodayIndex();

  List<ParentTask> get selectedDayTasks => tasks
      .where((ParentTask task) => task.dayIndex == selectedDay.value)
      .toList();

  String dayNameFor(int index) {
    return parentDayNames[index % parentDayNames.length];
  }

  DateTime dateForDay(int index) {
    final DateTime now = DateTime.now();
    final DateTime startOfWeek = now.subtract(Duration(days: todayIndex));
    return startOfWeek.add(Duration(days: index));
  }

  void selectDay(int index) {
    if (index < 0 || index >= parentDayNames.length) return;
    selectedDay.value = index;
  }

  void toggleTask(String id) {
    final int index = tasks.indexWhere((ParentTask task) => task.id == id);
    if (index == -1) return;
    tasks[index] = tasks[index].copyWith(isDone: !tasks[index].isDone);
    unawaited(_persistParentState());
  }

  void addTask({
    required String title,
    required String subject,
    required int dayIndex,
    required String timeLabel,
    required ParentTaskKind kind,
  }) {
    tasks.add(
      ParentTask(
        id: 'task-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        subject: subject,
        dayIndex: dayIndex,
        timeLabel: timeLabel,
        kind: kind,
      ),
    );
    selectedDay.value = dayIndex;
    unawaited(_persistParentState());
    Get.snackbar(
      'تمت الإضافة',
      'تمت إضافة «$title» إلى جدول ${dayNameFor(dayIndex)}.',
      backgroundColor: ParentColors.deepNavy,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  static const List<ParentTask> _seedTasks = <ParentTask>[
    ParentTask(
      id: 'task-1',
      title: 'مراجعة درس الكسور',
      subject: 'الرياضيات',
      dayIndex: 0,
      timeLabel: '04:00 م',
      kind: ParentTaskKind.lesson,
      isDone: true,
    ),
    ParentTask(
      id: 'task-2',
      title: 'قراءة قصة قصيرة',
      subject: 'اللغة العربية',
      dayIndex: 0,
      timeLabel: '06:30 م',
      kind: ParentTaskKind.homework,
    ),
    ParentTask(
      id: 'task-3',
      title: 'واجب دورة الماء',
      subject: 'العلوم',
      dayIndex: 1,
      timeLabel: '05:00 م',
      kind: ParentTaskKind.homework,
    ),
    ParentTask(
      id: 'task-4',
      title: 'اختبار قصير في اللغة الإنجليزية',
      subject: 'English',
      dayIndex: 2,
      timeLabel: '09:00 ص',
      kind: ParentTaskKind.quiz,
    ),
    ParentTask(
      id: 'task-5',
      title: 'حل تمارين الضرب',
      subject: 'الرياضيات',
      dayIndex: 2,
      timeLabel: '04:30 م',
      kind: ParentTaskKind.homework,
    ),
    ParentTask(
      id: 'task-6',
      title: 'ترتيب الحقيبة المدرسية',
      subject: 'تذكير يومي',
      dayIndex: 2,
      timeLabel: '08:00 م',
      kind: ParentTaskKind.reminder,
    ),
    ParentTask(
      id: 'task-7',
      title: 'درس الجملة الاسمية',
      subject: 'اللغة العربية',
      dayIndex: 3,
      timeLabel: '03:00 م',
      kind: ParentTaskKind.lesson,
    ),
    ParentTask(
      id: 'task-8',
      title: 'واجب الكسور المتكافئة',
      subject: 'الرياضيات',
      dayIndex: 4,
      timeLabel: '04:00 م',
      kind: ParentTaskKind.homework,
    ),
    ParentTask(
      id: 'task-9',
      title: 'اختبار العلوم الشهري',
      subject: 'العلوم',
      dayIndex: 5,
      timeLabel: '10:00 ص',
      kind: ParentTaskKind.quiz,
    ),
    ParentTask(
      id: 'task-10',
      title: 'مراجعة أسبوعية مع الوالد',
      subject: 'تذكير عائلي',
      dayIndex: 6,
      timeLabel: '05:00 م',
      kind: ParentTaskKind.reminder,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Parental controls (persisted locally)
  // ---------------------------------------------------------------------------
  final RxDouble screenTimeLimit = 60.0.obs;
  final RxBool bedtimeLock = true.obs;
  final RxBool soundEffects = true.obs;

  final RxMap<String, bool> subjectVisibility = <String, bool>{
    'اللغة العربية': true,
    'الرياضيات': true,
    'العلوم': true,
    'English': false,
  }.obs;

  void setScreenTimeLimit(double minutes) {
    screenTimeLimit.value = minutes.clamp(30, 120);
    unawaited(_persistParentState());
  }

  void setBedtimeLock(bool value) {
    bedtimeLock.value = value;
    unawaited(_persistParentState());
  }

  void setSoundEffects(bool value) {
    soundEffects.value = value;
    unawaited(_persistParentState());
  }

  void toggleSubjectVisibility(String subject, bool isVisible) {
    subjectVisibility[subject] = isVisible;
    unawaited(_persistParentState());
  }

  /// Creates a brand-new student profile owned by the signed-in parent.
  ///
  /// Generates a unique username, numeric login code and `LR-XXXX` family
  /// linking code, then mirrors the profile to Firestore (best-effort) and the
  /// local offline cache so the child can log in immediately.
  Future<ParentChildActionResult> createChild({
    required String name,
    required String grade,
  }) async {
    final String trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return const ParentChildActionResult.failure('اكتب اسم الطفل أولاً.');
    }

    final String normalizedGrade = StudentModel.normalizeGradeNumber(grade);
    final String gradeNumber = normalizedGrade.isEmpty ? '1' : normalizedGrade;

    final String parentId = await _parentSession.ensure();
    if (_closed) {
      return const ParentChildActionResult.failure('تم إغلاق الشاشة.');
    }
    parentUid.value = parentId;

    final int stamp = DateTime.now().microsecondsSinceEpoch;
    final String username =
        'student${stamp.toString().substring(stamp.toString().length - 7)}';
    final String loginCode = '${100000 + _random.nextInt(900000)}';
    final String parentLinkCode = 'LR-${1000 + _random.nextInt(9000)}';
    final String studentId = 'student_$stamp';

    final StudentModel student = StudentModel(
      studentId: studentId,
      fullName: trimmedName,
      username: username,
      loginCode: loginCode,
      grade: gradeNumber,
      parentLinkCode: parentLinkCode,
      parentIds: <String>[parentId],
      parentNames: <String>[_parentSession.parentName],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final ParentChild child = _studentToChild(student);
    _removedChildIds.remove(child.id);
    _storeCustomChild(child);
    _activeChildId = child.id;
    _refreshFromStudent();
    await _persistParentState();

    await _classroom.saveStudent(student);

    return ParentChildActionResult.success(child);
  }

  /// Links an existing student to this parent using their `parentLinkCode`.
  Future<ParentChildActionResult> linkChildByCode(String code) async {
    final String normalized = code.trim().toUpperCase();
    if (!RegExp(r'^LR-[A-Z0-9]{3,}$').hasMatch(normalized)) {
      return const ParentChildActionResult.failure(
        'رمز الربط غير صحيح. مثال صحيح: LR-1234',
      );
    }

    final String parentId = await _parentSession.ensure();
    if (_closed) {
      return const ParentChildActionResult.failure('تم إغلاق الشاشة.');
    }
    parentUid.value = parentId;

    final StudentModel? found = await _classroom.findStudentByLinkCode(
      normalized,
    );
    if (found == null) {
      return const ParentChildActionResult.failure(
        'لم نعثر على طفل بهذا الرمز. تأكد من الرمز وحاول مرة أخرى.',
      );
    }

    await _classroom.addParentToStudent(
      studentId: found.studentId,
      parentId: parentId,
      parentName: _parentSession.parentName,
    );

    final Set<String> parentIds = <String>{...found.parentIds, parentId};
    final Set<String> parentNames = <String>{
      ...found.parentNames,
      _parentSession.parentName,
    };
    final StudentModel linked = found.copyWith(
      parentIds: parentIds.toList(growable: false),
      parentNames: parentNames.toList(growable: false),
      updatedAt: DateTime.now(),
    );

    final ParentChild child = _studentToChild(linked);
    _removedChildIds.remove(child.id);
    _storeCustomChild(child);
    _activeChildId = child.id;
    _refreshFromStudent();
    await _persistParentState();

    return ParentChildActionResult.success(child);
  }

  /// Removes [child] from this parent account.
  ///
  /// The repository deletes the student document when this is the last linked
  /// parent (and cleans its notifications), otherwise it only detaches this
  /// parent's id so other parents keep their access. The active selection is
  /// moved to another child (or the clean add-child placeholder) without ever
  /// leaving a stale index behind.
  Future<ParentChildRemovalResult> removeChild(ParentChild child) async {
    if (child.id.isEmpty || child.id == _placeholderChild.id) {
      return const ParentChildRemovalResult.failure(
        'لا يوجد طفل صالح لإزالته من الحساب.',
      );
    }

    final String parentId = parentUid.value.isNotEmpty
        ? parentUid.value
        : await _parentSession.ensure();
    if (_closed) {
      return const ParentChildRemovalResult.failure('تم إغلاق الشاشة.');
    }
    parentUid.value = parentId;

    final int removedIndex = children.indexWhere(
      (ParentChild item) => item.id == child.id,
    );
    final bool wasActive = activeChild.id == child.id;

    _removedChildIds.add(child.id);
    _customChildren.removeWhere((ParentChild item) => item.id == child.id);
    _linkedStudents.removeWhere(
      (StudentModel student) => student.studentId == child.id,
    );

    bool deletedStudent = false;
    try {
      deletedStudent = await _classroom.removeParentFromStudent(
        studentId: child.id,
        parentId: parentId,
      );
    } catch (_) {
      // Local state was already cleaned; keep the offline-first behaviour.
    }

    // Drop this child's cached notes and, when the removed child is the
    // device's session/linked student, forget that identity so greetings
    // and Parent cards never keep presenting the removed child.
    notifications.removeWhere(
      (ParentNotification item) => item.studentId == child.id,
    );
    await _service.forgetStudent(child.id);
    if (_closed) {
      return ParentChildRemovalResult.success(deletedStudent: deletedStudent);
    }

    if (wasActive || _activeChildId == child.id) {
      _activeChildId = null;
    }

    _refreshFromStudent();

    if (wasActive && children.isNotEmpty) {
      final int fallbackIndex = removedIndex < 0
          ? 0
          : removedIndex.clamp(0, children.length - 1);
      activeChildIndex.value = fallbackIndex;
      final ParentChild fallback = children[fallbackIndex];
      _activeChildId = fallback.id == _placeholderChild.id ? null : fallback.id;
    }

    await _persistParentState();

    return ParentChildRemovalResult.success(deletedStudent: deletedStudent);
  }

  void _storeCustomChild(ParentChild child) {
    final int index = _customChildren.indexWhere(
      (ParentChild item) => item.id == child.id,
    );
    if (index >= 0) {
      _customChildren[index] = child;
    } else {
      _customChildren.add(child);
    }
  }

  /// Backwards-compatible fire-and-forget helper.
  void addChild({required String name, required String grade}) {
    unawaited(
      createChild(name: name, grade: grade).then((
        ParentChildActionResult result,
      ) {
        if (!result.isSuccess) return;
        final ParentChild? child = result.child;
        Get.snackbar(
          'تمت إضافة الطفل',
          'تم إنشاء حساب ${child?.name ?? name} برمز الدخول '
              '${child?.loginCode ?? ''}',
          backgroundColor: ParentColors.deepNavy,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          borderRadius: 14,
          duration: const Duration(seconds: 3),
          icon: const Icon(
            Icons.check_circle_rounded,
            color: ParentColors.chartTeal,
          ),
        );
      }),
    );
  }

  Future<void> copyLoginCode(String code) =>
      copyText(code, label: 'رمز الدخول');

  Future<void> copyText(String value, {String label = 'القيمة'}) async {
    await Clipboard.setData(ClipboardData(text: value));
    Get.snackbar(
      'تم النسخ',
      'تم نسخ $label: $value',
      backgroundColor: ParentColors.deepNavy,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
      icon: const Icon(Icons.content_copy_rounded, color: Colors.white),
    );
  }

  final Random _random = Random();

  // ---------------------------------------------------------------------------
  // Parent local persistence (SharedPreferences, offline-first)
  // ---------------------------------------------------------------------------

  Future<void> _restoreParentPrefs() async {
    final SharedPreferences? prefs = await _prefs();
    if (prefs == null) {
      tasks.assignAll(_seedTasks);
      return;
    }

    // Tasks (fall back to the seed schedule on first launch).
    final String? tasksRaw = prefs.getString(_kTasks);
    if (tasksRaw != null && tasksRaw.isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(tasksRaw) as List<dynamic>;
        tasks.assignAll(
          decoded
              .whereType<Map<dynamic, dynamic>>()
              .map(_taskFromJson)
              .whereType<ParentTask>(),
        );
      } catch (_) {
        tasks.assignAll(_seedTasks);
      }
    } else {
      tasks.assignAll(_seedTasks);
    }

    // Parent-added children.
    final String? childrenRaw = prefs.getString(_kCustomChildren);
    if (childrenRaw != null && childrenRaw.isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(childrenRaw) as List<dynamic>;
        _customChildren
          ..clear()
          ..addAll(
            decoded
                .whereType<Map<dynamic, dynamic>>()
                .map(_childFromJson)
                .whereType<ParentChild>(),
          );
      } catch (_) {
        _customChildren.clear();
      }
    }

    _activeChildId = prefs.getString(_kActiveChildId);

    final double? screenTime = prefs.getDouble(_kScreenTime);
    if (screenTime != null) {
      screenTimeLimit.value = screenTime.clamp(30, 120);
    }
    final bool? bedtime = prefs.getBool(_kBedtimeLock);
    if (bedtime != null) bedtimeLock.value = bedtime;
    final bool? sound = prefs.getBool(_kSoundEffects);
    if (sound != null) soundEffects.value = sound;

    final String? visibilityRaw = prefs.getString(_kSubjectVisibility);
    if (visibilityRaw != null && visibilityRaw.isNotEmpty) {
      try {
        final Map<String, dynamic> decoded =
            jsonDecode(visibilityRaw) as Map<String, dynamic>;
        decoded.forEach((String key, dynamic value) {
          if (value is bool) subjectVisibility[key] = value;
        });
      } catch (_) {
        // Keep defaults.
      }
    }

    _readNotificationIds
      ..clear()
      ..addAll(prefs.getStringList(_kReadNotifications) ?? const <String>[]);

    // Children removed in earlier sessions stay filtered out until an
    // explicit re-link clears the guard (see createChild/linkChildByCode).
    _removedChildIds
      ..clear()
      ..addAll(prefs.getStringList(_kRemovedChildren) ?? const <String>[]);
  }

  Future<void> _persistParentState() async {
    final SharedPreferences? prefs = await _prefs();
    if (prefs == null) return;

    await prefs.setString(_kTasks, jsonEncode(tasks.map(_taskToJson).toList()));
    await prefs.setString(
      _kCustomChildren,
      jsonEncode(_customChildren.map(_childToJson).toList()),
    );
    if (_activeChildId != null && _activeChildId!.isNotEmpty) {
      await prefs.setString(_kActiveChildId, _activeChildId!);
    } else {
      // Never resurrect a removed child as the restored active selection.
      await prefs.remove(_kActiveChildId);
    }
    await prefs.setStringList(
      _kRemovedChildren,
      _removedChildIds.toList(growable: false),
    );
    await prefs.setDouble(_kScreenTime, screenTimeLimit.value);
    await prefs.setBool(_kBedtimeLock, bedtimeLock.value);
    await prefs.setBool(_kSoundEffects, soundEffects.value);
    await prefs.setString(_kSubjectVisibility, jsonEncode(subjectVisibility));
    await prefs.setStringList(
      _kReadNotifications,
      _readNotificationIds.toList(),
    );
  }

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _taskToJson(ParentTask task) {
    return <String, dynamic>{
      'id': task.id,
      'title': task.title,
      'subject': task.subject,
      'dayIndex': task.dayIndex,
      'timeLabel': task.timeLabel,
      'kind': task.kind.name,
      'isDone': task.isDone,
    };
  }

  ParentTask? _taskFromJson(Map<dynamic, dynamic> json) {
    try {
      final String kindName = (json['kind'] as String?) ?? 'reminder';
      final ParentTaskKind kind = ParentTaskKind.values.firstWhere(
        (ParentTaskKind candidate) => candidate.name == kindName,
        orElse: () => ParentTaskKind.reminder,
      );
      return ParentTask(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        subject: json['subject']?.toString() ?? '',
        dayIndex: (json['dayIndex'] as num?)?.toInt() ?? 0,
        timeLabel: json['timeLabel']?.toString() ?? '',
        kind: kind,
        isDone: json['isDone'] as bool? ?? false,
      );
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _childToJson(ParentChild child) {
    return <String, dynamic>{
      'id': child.id,
      'name': child.name,
      'grade': child.grade,
      'loginCode': child.loginCode,
      'username': child.username,
      'parentLinkCode': child.parentLinkCode,
      'accent': child.accent.toARGB32(),
      'avatarPath': child.avatarPath,
    };
  }

  ParentChild? _childFromJson(Map<dynamic, dynamic> json) {
    try {
      final int accentValue = (json['accent'] as num?)?.toInt() ?? 0;
      return ParentChild(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        grade: json['grade']?.toString() ?? '',
        loginCode: json['loginCode']?.toString() ?? '',
        username: json['username']?.toString() ?? '',
        parentLinkCode: json['parentLinkCode']?.toString() ?? '',
        accent: accentValue == 0 ? ParentColors.royalBlue : Color(accentValue),
        avatarPath: json['avatarPath']?.toString(),
      );
    } catch (_) {
      return null;
    }
  }
}
