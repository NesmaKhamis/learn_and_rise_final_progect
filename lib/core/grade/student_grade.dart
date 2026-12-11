/// Canonical definition of the three school grades used across the app.
///
/// A grade is always identified by its stable id (`grade_1`, `grade_2`,
/// `grade_3`) — the value persisted in SharedPreferences (via
/// `AppProgressService`) and in Firestore (`selectedLevel` / `grade`).
/// Display titles are derived from the id so every screen (Student Home,
/// «حسابي», Parent dashboard/reports/controls…) shows the exact same label
/// for the saved grade.
class StudentGrade {
  const StudentGrade({
    required this.id,
    required this.number,
    required this.title,
    required this.parentTitle,
    required this.levelLabel,
  });

  /// Stable persisted id, e.g. `grade_1`.
  final String id;

  /// 1-based grade number.
  final int number;

  /// Short title shown to the student, e.g. `الصف الأول`.
  final String title;

  /// Longer title shown in the Parent experience, e.g.
  /// `الصف الأول الابتدائي`.
  final String parentTitle;

  /// Level label used on the selection screen, e.g. `المستوى الأول`.
  final String levelLabel;

  static const StudentGrade grade1 = StudentGrade(
    id: 'grade_1',
    number: 1,
    title: 'الصف الأول',
    parentTitle: 'الصف الأول الابتدائي',
    levelLabel: 'المستوى الأول',
  );

  static const StudentGrade grade2 = StudentGrade(
    id: 'grade_2',
    number: 2,
    title: 'الصف الثاني',
    parentTitle: 'الصف الثاني الابتدائي',
    levelLabel: 'المستوى الثاني',
  );

  static const StudentGrade grade3 = StudentGrade(
    id: 'grade_3',
    number: 3,
    title: 'الصف الثالث',
    parentTitle: 'الصف الثالث الابتدائي',
    levelLabel: 'المستوى الثالث',
  );

  static const List<StudentGrade> all = <StudentGrade>[grade1, grade2, grade3];

  static const String grade1Id = 'grade_1';
  static const String grade2Id = 'grade_2';
  static const String grade3Id = 'grade_3';

  /// Resolves any historically stored representation to a [StudentGrade].
  ///
  /// Accepts the canonical ids (`grade_1`), compact forms (`grade1`),
  /// bare numbers (`1`), and the Arabic display titles
  /// (`الصف الأول`, `الصف الأول الابتدائي`, `المستوى الأول`).
  /// Returns null for empty/unknown values so callers can distinguish
  /// "no grade chosen yet" from a real selection.
  static StudentGrade? fromId(Object? value) {
    if (value == null) return null;
    final String text = value.toString().trim();
    if (text.isEmpty) return null;

    final String lower = text.toLowerCase().replaceAll(' ', '');
    for (final StudentGrade grade in all) {
      final String compactId = grade.id.replaceAll('_', '');
      if (lower == grade.id || lower == compactId) return grade;
    }

    final RegExpMatch? match = RegExp(r'grade[_-]?(\d+)').firstMatch(lower);
    final int? number = match != null
        ? int.tryParse(match.group(1) ?? '')
        : int.tryParse(text);
    if (number != null) {
      for (final StudentGrade grade in all) {
        if (grade.number == number) return grade;
      }
      return null;
    }

    for (final StudentGrade grade in all) {
      if (text == grade.title ||
          text == grade.parentTitle ||
          text == grade.levelLabel) {
        return grade;
      }
    }
    return null;
  }

  /// Canonical id for [value], or null when it is not a known grade.
  static String? normalizeGradeId(Object? value) => fromId(value)?.id;

  /// True when [value] denotes one of the three supported grades.
  static bool isValidGradeId(Object? value) => fromId(value) != null;

  /// Student-facing title (`الصف الأول`…) for [gradeId], or [fallback]
  /// when no valid grade is supplied.
  static String titleForId(Object? gradeId, {String fallback = ''}) {
    return fromId(gradeId)?.title ?? fallback;
  }

  /// Parent-facing title (`الصف الأول الابتدائي`…) for [gradeId].
  static String parentTitleForId(Object? gradeId, {String fallback = '—'}) {
    return fromId(gradeId)?.parentTitle ?? fallback;
  }

  /// Zero-based index of [gradeId] in [all], or -1 when unknown.
  static int indexForId(Object? gradeId) {
    final StudentGrade? grade = fromId(gradeId);
    if (grade == null) return -1;
    return all.indexWhere((StudentGrade candidate) => candidate.id == grade.id);
  }

  /// Grade at [index], clamped into range (used by index-based UIs).
  static StudentGrade gradeAt(int index) {
    final int safe = index.clamp(0, all.length - 1).toInt();
    return all[safe];
  }
}
