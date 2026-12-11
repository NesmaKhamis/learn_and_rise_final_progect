import 'package:flutter/material.dart';

import '../../../core/grade/student_grade.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/subject_palette.dart';
import '../../../data/models/app_notification.dart';

/// A child profile linked to the parent account.
class ParentChild {
  const ParentChild({
    required this.id,
    required this.name,
    required this.grade,
    required this.loginCode,
    required this.accent,
    this.username = '',
    this.parentLinkCode = '',
    this.avatarPath,
    this.dailyMinutes = 0,
    this.overallCompletion = 0,
    this.streakDays = 0,
  });

  final String id;
  final String name;
  final String grade;
  final String loginCode;

  /// Generated student sign-in username (new parent-created profiles).
  final String username;

  /// Short family code another parent can use to link this child.
  final String parentLinkCode;
  final Color accent;

  /// Selected character avatar of the linked student (null for
  /// parent-added children without a chosen character yet).
  final String? avatarPath;
  final int dailyMinutes;
  final int overallCompletion;
  final int streakDays;

  String get initial {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return '؟';
    return trimmed.substring(0, 1);
  }

  /// Canonical grade id (`grade_1` …) derived from the display label.
  String get gradeId => StudentGrade.normalizeGradeId(grade) ?? '';

  /// Bare grade number (`'1'`, `'2'`, `'3'`).
  String get gradeNumber => gradeId.isEmpty ? '' : gradeId.split('_').last;
}

/// Outcome of adding/linking a child from the parent dialog.
class ParentChildActionResult {
  const ParentChildActionResult.success(this.child) : error = null;
  const ParentChildActionResult.failure(this.error) : child = null;

  final ParentChild? child;
  final String? error;

  bool get isSuccess => child != null;
}

/// Outcome of removing/unlinking a child from the parent account.
class ParentChildRemovalResult {
  const ParentChildRemovalResult.success({required this.deletedStudent})
    : error = null;

  const ParentChildRemovalResult.failure(this.error) : deletedStudent = false;

  /// True when the student record was deleted because no other parent
  /// remained linked; false when only this parent's link was removed.
  final bool deletedStudent;
  final String? error;

  bool get isSuccess => error == null;
}

/// Aggregated performance numbers for a single subject.
class ParentSubjectReport {
  const ParentSubjectReport({
    required this.name,
    required this.color,
    required this.lessonsDone,
    required this.lessonsTotal,
    required this.homeworksDone,
    required this.homeworksTotal,
    required this.quizzesDone,
    required this.quizzesTotal,
  });

  final String name;
  final Color color;
  final int lessonsDone;
  final int lessonsTotal;
  final int homeworksDone;
  final int homeworksTotal;
  final int quizzesDone;
  final int quizzesTotal;

  int get lessonsRemaining =>
      (lessonsTotal - lessonsDone).clamp(0, lessonsTotal);
  int get homeworksRemaining =>
      (homeworksTotal - homeworksDone).clamp(0, homeworksTotal);
  int get quizzesRemaining =>
      (quizzesTotal - quizzesDone).clamp(0, quizzesTotal);

  double get lessonProgress => _ratio(lessonsDone, lessonsTotal);
  double get homeworkProgress => _ratio(homeworksDone, homeworksTotal);
  double get quizProgress => _ratio(quizzesDone, quizzesTotal);

  int get performancePercent {
    final double average =
        (lessonProgress + homeworkProgress + quizProgress) / 3 * 100;
    return average.round().clamp(0, 100);
  }

  static double _ratio(int done, int total) {
    if (total <= 0) return done > 0 ? 1.0 : 0.0;
    return (done / total).clamp(0.0, 1.0);
  }
}

/// Progress values shown on the child-performance screen.
class ParentProgressSnapshot {
  const ParentProgressSnapshot({
    required this.overallPercent,
    required this.attendancePercent,
    required this.tasksDone,
    required this.tasksTotal,
    required this.rankLabel,
    required this.streakDays,
  });

  final int overallPercent;
  final int attendancePercent;
  final int tasksDone;
  final int tasksTotal;
  final String rankLabel;
  final int streakDays;
}

/// Achievement / milestone badge displayed on the progress screen.
class ParentBadge {
  const ParentBadge({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.isEarned = true,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool isEarned;
}

enum ParentNotificationKind { teacher, homework, quiz, achievement, system }

/// A single notification or teacher insight entry.
class ParentNotification {
  const ParentNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timeLabel,
    required this.groupLabel,
    required this.kind,
    this.isRead = false,
    this.actionLabel,
    this.subject = SubjectPalette.arabic,
    this.teacherName,
    this.childName,
    this.studentId = '',
    this.createdAt,
  });

  final String id;
  final String title;
  final String message;
  final String timeLabel;
  final String groupLabel;
  final ParentNotificationKind kind;
  final bool isRead;
  final String? actionLabel;

  /// Subject id (`arabic`, `math`, `science`, `english`) for the badge.
  final String subject;
  final String? teacherName;
  final String? childName;

  /// Owning student id (empty for locally seeded entries); used to drop a
  /// child's notifications when the parent removes that child.
  final String studentId;
  final DateTime? createdAt;

  String get subjectLabel => SubjectPalette.label(subject);
  Color get subjectColor => SubjectPalette.color(subject);
  Color get subjectSurface => SubjectPalette.surface(subject);
  IconData get subjectIcon => SubjectPalette.icon(subject);

  ParentNotification copyWith({bool? isRead}) {
    return ParentNotification(
      id: id,
      title: title,
      message: message,
      timeLabel: timeLabel,
      groupLabel: groupLabel,
      kind: kind,
      isRead: isRead ?? this.isRead,
      actionLabel: actionLabel,
      subject: subject,
      teacherName: teacherName,
      childName: childName,
      studentId: studentId,
      createdAt: createdAt,
    );
  }

  /// Maps one real Firestore notification to the presentation model.
  factory ParentNotification.fromAppNotification(
    AppNotificationModel notification,
  ) {
    return ParentNotification(
      id: notification.id,
      title: notification.title,
      message: notification.message,
      timeLabel: parentNotificationTimeLabel(notification.createdAt),
      groupLabel: parentNotificationGroupLabel(notification.createdAt),
      kind: ParentNotificationKind.teacher,
      isRead: notification.isRead,
      subject: notification.subject,
      teacherName: notification.teacherName,
      childName: notification.studentName,
      studentId: notification.studentId,
      createdAt: notification.createdAt,
    );
  }
}

/// Dynamic grouping label used by the notifications screen.
String parentNotificationGroupLabel(DateTime? date) {
  if (date == null) return 'أقدم';
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime day = DateTime(date.year, date.month, date.day);
  final int difference = today.difference(day).inDays;
  if (difference <= 0) return 'اليوم';
  if (difference == 1) return 'أمس';
  if (difference < 7) return 'هذا الأسبوع';
  return 'أقدم';
}

/// Short Arabic timestamp for a notification card.
String parentNotificationTimeLabel(DateTime? date) {
  if (date == null) return '';
  final DateTime now = DateTime.now();
  final Duration difference = now.difference(date);
  if (difference.inMinutes < 1) return 'الآن';
  if (difference.inMinutes < 60) return 'قبل ${difference.inMinutes} دقيقة';
  if (difference.inHours < 24 && now.day == date.day) {
    return _clockLabel(date);
  }
  if (difference.inDays == 1) return 'أمس • ${_clockLabel(date)}';
  if (difference.inDays < 7) {
    return 'قبل ${difference.inDays} أيام • ${_clockLabel(date)}';
  }
  return '${date.year}/${date.month}/${date.day} • ${_clockLabel(date)}';
}

String _clockLabel(DateTime date) {
  final int hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final String minute = date.minute.toString().padLeft(2, '0');
  final String period = date.hour < 12 ? 'ص' : 'م';
  return '$hour:$minute $period';
}

extension ParentNotificationKindX on ParentNotificationKind {
  IconData get icon {
    switch (this) {
      case ParentNotificationKind.teacher:
        return Icons.co_present_rounded;
      case ParentNotificationKind.homework:
        return Icons.assignment_turned_in_outlined;
      case ParentNotificationKind.quiz:
        return Icons.quiz_outlined;
      case ParentNotificationKind.achievement:
        return Icons.workspace_premium_outlined;
      case ParentNotificationKind.system:
        return Icons.shield_outlined;
    }
  }

  Color get color {
    switch (this) {
      case ParentNotificationKind.teacher:
        return ParentColors.royalBlue;
      case ParentNotificationKind.homework:
        return ParentColors.warning;
      case ParentNotificationKind.quiz:
        return ParentColors.info;
      case ParentNotificationKind.achievement:
        return ParentColors.success;
      case ParentNotificationKind.system:
        return ParentColors.slateText;
    }
  }
}

enum ParentTaskKind { lesson, homework, quiz, reminder }

/// A scheduled lesson, homework, quiz or custom reminder for one day.
class ParentTask {
  const ParentTask({
    required this.id,
    required this.title,
    required this.subject,
    required this.dayIndex,
    required this.timeLabel,
    required this.kind,
    this.isDone = false,
  });

  final String id;
  final String title;
  final String subject;
  final int dayIndex;
  final String timeLabel;
  final ParentTaskKind kind;
  final bool isDone;

  ParentTask copyWith({bool? isDone}) {
    return ParentTask(
      id: id,
      title: title,
      subject: subject,
      dayIndex: dayIndex,
      timeLabel: timeLabel,
      kind: kind,
      isDone: isDone ?? this.isDone,
    );
  }
}

extension ParentTaskKindX on ParentTaskKind {
  IconData get icon {
    switch (this) {
      case ParentTaskKind.lesson:
        return Icons.menu_book_rounded;
      case ParentTaskKind.homework:
        return Icons.edit_note_rounded;
      case ParentTaskKind.quiz:
        return Icons.quiz_rounded;
      case ParentTaskKind.reminder:
        return Icons.notifications_active_outlined;
    }
  }

  Color get color {
    switch (this) {
      case ParentTaskKind.lesson:
        return ParentColors.royalBlue;
      case ParentTaskKind.homework:
        return ParentColors.warning;
      case ParentTaskKind.quiz:
        return ParentColors.info;
      case ParentTaskKind.reminder:
        return ParentColors.accentTeal;
    }
  }

  String get label {
    switch (this) {
      case ParentTaskKind.lesson:
        return 'درس';
      case ParentTaskKind.homework:
        return 'واجب';
      case ParentTaskKind.quiz:
        return 'اختبار';
      case ParentTaskKind.reminder:
        return 'تذكير';
    }
  }
}
