import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../core/grade/student_grade.dart';
import '../../../data/services/app_progress_service.dart';
import '../../level_selection/controller/level_selection_controller.dart';

/// Reactive state for the child dashboard.
///
/// It merges the live progress snapshot with the lightweight grade selection
/// and the (optional) Firestore profile so the header always has real data.
class DashboardController extends GetxController {
  static const int dailyStarGoal = 20;

  /// Real daily Surprise Box reward (see `AppProgressService`).
  static const int dailyRewardStars = AppProgressService.surpriseBoxStars;
  static const int dailyRewardPoints = AppProgressService.surpriseBoxPoints;

  final RxString displayName = 'بطل'.obs;

  /// Profile avatar path; empty until the student picks a character (the
  /// header then shows the clean fallback icon instead of a hard-coded
  /// unrelated character).
  final RxString avatarPath = ''.obs;

  /// Student-facing saved grade title; empty until a grade is chosen
  /// (the dashboard badge then shows a neutral label instead of a
  /// guessed grade).
  final RxString gradeTitle = ''.obs;

  /// Canonical id of the saved grade (`grade_1`…), mirroring [gradeTitle].
  final RxString gradeId = ''.obs;

  final RxInt totalStars = 0.obs;
  final RxInt completedLessons = 0.obs;
  final RxInt completedChallenges = 0.obs;
  final RxInt streakDays = 1.obs;
  final RxInt todayStars = 0.obs;

  /// Mirrors the persisted daily Surprise Box claim state.
  final RxBool rewardClaimed = false.obs;

  Worker? _gradeWorker;
  Worker? _savedGradeWorker;
  Worker? _avatarWorker;

  @override
  void onInit() {
    super.onInit();
    _bindGradeSelection();
    _loadProfile();
    AppProgressService.instance.progress.addListener(_syncProgress);
    _syncProgress();
    // Live avatar: mirror the unified session avatar as soon as any
    // selection screen changes it.
    final String existingAvatar =
        AppProgressService.instance.sessionAvatar.value;
    if (existingAvatar.isNotEmpty) {
      avatarPath.value = existingAvatar;
    }
    _avatarWorker = ever<String>(AppProgressService.instance.sessionAvatar, (
      String value,
    ) {
      // Mirror clears too (logout / reselection) so no stale character
      // can linger in the header.
      avatarPath.value = value;
    });
  }

  @override
  void onClose() {
    _gradeWorker?.dispose();
    _savedGradeWorker?.dispose();
    _avatarWorker?.dispose();
    AppProgressService.instance.progress.removeListener(_syncProgress);
    super.onClose();
  }

  /// Stars shown in the header — the real shared total (a claimed
  /// Surprise Box reward is already included by `AppProgressService`).
  int get displayedStars => totalStars.value;

  double get dailyProgress =>
      (todayStars.value / dailyStarGoal).clamp(0.0, 1.0).toDouble();

  int get remainingTodayStars => math.max(0, dailyStarGoal - todayStars.value);

  String get streakLabel {
    final int days = streakDays.value;
    if (days <= 1) return 'يوم واحد';
    if (days == 2) return 'يومان';
    return '$days أيام';
  }

  /// Claims today's Surprise Box reward through `AppProgressService`
  /// (persisted per student/day; totals update everywhere). Returns true
  /// only when a new reward was granted.
  Future<bool> claimDailyReward() async {
    if (rewardClaimed.value) return false;
    final bool awarded = await AppProgressService.instance.claimSurpriseBox();
    rewardClaimed.value =
        AppProgressService.instance.hasClaimedSurpriseBoxToday;
    _syncProgress();
    return awarded;
  }

  void _applyGradeId(String? value) {
    final String? normalized = StudentGrade.normalizeGradeId(value);
    if (normalized == null) return;
    gradeId.value = normalized;
    gradeTitle.value = StudentGrade.titleForId(normalized);
  }

  void _bindGradeSelection() {
    // Primary source of truth: the student's saved grade in
    // AppProgressService (persisted locally + in Firestore).
    final String? saved = AppProgressService.instance.savedGradeId;
    if (saved != null) {
      _applyGradeId(saved);
    }
    _savedGradeWorker = ever<String>(
      AppProgressService.instance.sessionGradeId,
      (String value) => _applyGradeId(value),
    );

    // Legacy in-memory selection (onboarding preview before the choice is
    // persisted) still drives the badge until a grade is saved.
    if (!Get.isRegistered<LevelSelectionController>()) return;
    final LevelSelectionController selection =
        Get.find<LevelSelectionController>();
    if (saved == null) {
      gradeTitle.value = selection.selectedGradeTitle;
      gradeId.value = selection.selectedGradeId;
    }
    _gradeWorker = ever(selection.selectedIndex, (_) {
      if (AppProgressService.instance.savedGradeId == null) {
        gradeTitle.value = selection.selectedGradeTitle;
        gradeId.value = selection.selectedGradeId;
      }
    });
  }

  void _syncProgress() {
    final AppProgressSnapshot progress =
        AppProgressService.instance.progress.value;

    totalStars.value = progress.totalStars;
    completedLessons.value = progress.completedLessons;
    completedChallenges.value = progress.completedChallenges;
    streakDays.value = math.max(
      1,
      progress.completedChallenges + progress.completedHomeworks,
    );
    todayStars.value = math.min(dailyStarGoal, progress.totalStars);
    rewardClaimed.value =
        AppProgressService.instance.hasClaimedSurpriseBoxToday;
  }

  Future<void> _loadProfile() async {
    final AppProgressService service = AppProgressService.instance;

    // Session name first (Firestore-student login), restored from
    // local storage so the greeting is correct even before Firestore loads.
    try {
      await service.restoreSession();
    } catch (_) {
      // Local storage unavailable (tests): fall through to defaults.
    }
    final String? sessionName = service.sessionStudentName;
    if (sessionName != null && sessionName.trim().isNotEmpty) {
      displayName.value = sessionName.trim();
    }
    final String? sessionAvatar = service.sessionAvatarPath;
    if (sessionAvatar != null && sessionAvatar.trim().isNotEmpty) {
      avatarPath.value = sessionAvatar.trim();
    }
    _applyGradeId(service.savedGradeId);
    rewardClaimed.value = service.hasClaimedSurpriseBoxToday;

    final String? userId = service.effectiveUserId;
    if (userId == null) return;

    try {
      final DocumentSnapshot<Map<String, dynamic>> doc = await FirebaseFirestore
          .instance
          .collection('users')
          .doc(userId)
          .get();
      if (!doc.exists) return;

      final Map<String, dynamic> data = doc.data() ?? <String, dynamic>{};
      final String? name = data['displayName']?.toString();
      if (name != null && name.trim().isNotEmpty) {
        displayName.value = name.trim();
      }

      final String? avatar = data['avatarUrl']?.toString();
      if (avatar != null && avatar.trim().isNotEmpty) {
        avatarPath.value = avatar.trim();
      }

      // Saved grade from the profile wins when the local session has none.
      final String? profileGrade = StudentGrade.normalizeGradeId(
        data['selectedLevel'] ?? data['grade'],
      );
      if (profileGrade != null && service.savedGradeId == null) {
        _applyGradeId(profileGrade);
        await service.saveGradeSelection(profileGrade);
      }
    } catch (_) {
      // The dashboard must stay usable offline.
    }
  }
}
