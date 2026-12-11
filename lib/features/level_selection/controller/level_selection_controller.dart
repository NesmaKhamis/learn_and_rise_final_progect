import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_images.dart';
import '../../../core/grade/student_grade.dart';
import '../../../data/services/app_progress_service.dart';

/// Visual + textual data for one school grade on the level selection screen.
class GradeOption {
  const GradeOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.levelLabel,
    required this.imagePath,
    required this.gradientColors,
    required this.accentColor,
  });

  /// Stable id saved for the grade (e.g. `grade_1`).
  final String id;
  final String title;
  final String subtitle;
  final String levelLabel;
  final String imagePath;
  final List<Color> gradientColors;
  final Color accentColor;
}

/// Reactive state for the grade selection screen.
///
/// Selecting a grade persists it immediately through
/// `AppProgressService.saveGradeSelection` (SharedPreferences + Firestore +
/// reactive session grade), so the choice is remembered for that student
/// and every screen showing the grade updates at once.
class LevelSelectionController extends GetxController {
  final RxInt selectedIndex = 0.obs;
  final RxBool isSaving = false.obs;

  Worker? _gradeWorker;

  static const List<GradeOption> grades = <GradeOption>[
    GradeOption(
      id: StudentGrade.grade1Id,
      title: 'الصف الأول',
      subtitle: 'خطوتك الأولى في عالم الحروف والأرقام',
      levelLabel: 'المستوى الأول',
      imagePath: AppImagesConstants.grade1,
      gradientColors: <Color>[Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
      accentColor: Color(0xFF0369A1),
    ),
    GradeOption(
      id: StudentGrade.grade2Id,
      title: 'الصف الثاني',
      subtitle: 'مغامرات جديدة تنتظر بطلك الصغير',
      levelLabel: 'المستوى الثاني',
      imagePath: AppImagesConstants.grade2,
      gradientColors: <Color>[Color(0xFFDCFCE7), Color(0xFFA7F3D0)],
      accentColor: Color(0xFF15803D),
    ),
    GradeOption(
      id: StudentGrade.grade3Id,
      title: 'الصف الثالث',
      subtitle: 'اكتشف مهاراتك العبقرية وتحدَّ نفسك',
      levelLabel: 'المستوى الثالث',
      imagePath: AppImagesConstants.grade3,
      gradientColors: <Color>[Color(0xFFFEF3C7), Color(0xFFFDE68A)],
      accentColor: Color(0xFFB45309),
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    syncFromSavedGrade();
    // Keep the highlighted card in sync when the saved grade changes
    // (e.g. a manual switch made elsewhere in the app).
    _gradeWorker = ever<String>(
      AppProgressService.instance.sessionGradeId,
      (String gradeId) => syncFromSavedGrade(),
    );
  }

  @override
  void onClose() {
    _gradeWorker?.dispose();
    super.onClose();
  }

  GradeOption get selected => grades[selectedIndex.value];

  String get selectedGradeId => selected.id;

  String get selectedGradeTitle => selected.title;

  /// Zero-based index for a grade id (0 when unknown/absent).
  static int indexForGradeId(Object? gradeId) {
    final int index = StudentGrade.indexForId(gradeId);
    return index < 0 ? 0 : index;
  }

  /// Student-facing title for a grade id.
  static String titleForGradeId(Object? gradeId, {String fallback = ''}) {
    return StudentGrade.titleForId(gradeId, fallback: fallback);
  }

  /// Highlights the student's already-saved grade, when there is one.
  void syncFromSavedGrade() {
    final String? saved = AppProgressService.instance.savedGradeId;
    if (saved == null) return;
    final int index = indexForGradeId(saved);
    if (selectedIndex.value != index) {
      selectedIndex.value = index;
    }
  }

  void select(int index) {
    if (index < 0 || index >= grades.length) return;
    selectedIndex.value = index;
  }

  /// Selects and immediately persists the grade at [index].
  Future<void> chooseGrade(int index) async {
    if (index < 0 || index >= grades.length || isSaving.value) return;
    select(index);
    isSaving.value = true;
    try {
      await AppProgressService.instance.saveGradeSelection(grades[index].id);
    } finally {
      isSaving.value = false;
    }
  }

  /// Selects and immediately persists the grade with id [gradeId].
  Future<void> chooseGradeById(String gradeId) async {
    final String? normalized = StudentGrade.normalizeGradeId(gradeId);
    if (normalized == null) return;
    await chooseGrade(indexForGradeId(normalized));
  }
}
