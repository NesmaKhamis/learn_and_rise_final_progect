import 'package:flutter/foundation.dart';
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
      completedHomeworkIds:
      completedHomeworkIds ?? this.completedHomeworkIds,
      completedChallengeIds:
      completedChallengeIds ?? this.completedChallengeIds,
      earnedPointsByActivity:
      earnedPointsByActivity ?? this.earnedPointsByActivity,
      earnedStarsByActivity:
      earnedStarsByActivity ?? this.earnedStarsByActivity,
    );
  }
}

class AppProgressService {
  AppProgressService._();

  static final AppProgressService instance = AppProgressService._();

  final ValueNotifier<AppProgressSnapshot> progress =
  ValueNotifier<AppProgressSnapshot>(const AppProgressSnapshot.initial());
  final ValueNotifier<bool> isLoading = ValueNotifier<bool>(false);

  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  Future<void> initialize() async {
    final user = _authService.currentUser;
    if (user == null) {
      progress.value = const AppProgressSnapshot.initial();
      return;
    }
    Future<void> saveHomeworkProgress({required String homeworkId, required bool isCompleted}) async {
      debugPrint("Saving progress: $homeworkId -> $isCompleted");
    }

    isLoading.value = true;
    final List<ProgressSnapshot> progressDocs =
    await _firestoreService.getAllProgress(user.uid);

    final Set<String> lessonIds = <String>{};
    final Set<String> homeworkIds = <String>{};
    final Set<String> challengeIds = <String>{};
    final Map<String, int> earnedPointsByActivity = <String, int>{};
    final Map<String, int> earnedStarsByActivity = <String, int>{};
    int totalPoints = 0;

    for (final ProgressSnapshot doc in progressDocs) {
      lessonIds.addAll(doc.completedLessonIds);
      homeworkIds.addAll(doc.completedHomeworkIds);
      challengeIds.addAll(doc.completedChallengeIds);
      totalPoints += doc.totalPoints;
      earnedPointsByActivity.addAll(doc.earnedPointsByActivity);
      earnedStarsByActivity.addAll(doc.earnedStarsByActivity);
    }

    progress.value = AppProgressSnapshot(
      totalPoints: totalPoints,
      totalStars: earnedStarsByActivity.values.fold<int>(0, (a, b) => a + b),
      completedLessons: lessonIds.length,
      completedHomeworks: homeworkIds.length,
      completedChallenges: challengeIds.length,
      completedLessonIds: lessonIds,
      completedHomeworkIds: homeworkIds,
      completedChallengeIds: challengeIds,
      earnedPointsByActivity: earnedPointsByActivity,
      earnedStarsByActivity: earnedStarsByActivity,
    );
    isLoading.value = false;
  }

  // الميثود الجديدة اللي رح تشيل الإيرور وتخلي الدوائر تصير خضراء
  Future<void> saveHomeworkProgress({
    required String homeworkId,
    required bool isCompleted,
  }) async {
    // تحديث الحالة محلياً عشان القائمة تتغير فوراً
    if (isCompleted) {
      final Set<String> updatedIds = Set<String>.from(progress.value.completedHomeworkIds)
        ..add(homeworkId);

      progress.value = progress.value.copyWith(
        completedHomeworkIds: updatedIds,
        completedHomeworks: updatedIds.length,
      );
    }
  }

  Future<void> clear() async {
    progress.value = const AppProgressSnapshot.initial();
    isLoading.value = false;
  }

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

  Future<void> completeLesson({
    required String subjectId,
    required String lessonId,
  }) async {
    final String? userId = _authService.currentUser?.uid;
    if (userId == null) return;

    final ProgressSnapshot current = await _currentSubjectProgress(
      userId: userId,
      subjectId: subjectId,
    );
    final Set<String> lessonIds = <String>{
      ...current.completedLessonIds,
      lessonId,
    };

    final ProgressSnapshot updated = current.copyWith(
      completedLessons: lessonIds.length,
      completedLessonIds: lessonIds.toList(),
      lastLessonId: lessonId,
      updatedAt: DateTime.now(),
    );

    await _firestoreService.saveProgress(updated);
    await initialize();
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
    final double scoreRatio = totalQuestions == 0 ? 0 : correctAnswers / totalQuestions;
    final int earnedPoints = (activity.pointsReward * scoreRatio).round();
    final int earnedStars = activity.type == SolveActivityType.challenge
        ? _starsFromRatio(scoreRatio, maxStars: activity.starsReward)
        : _starsFromRatio(scoreRatio, maxStars: 3);

    final String? userId = _authService.currentUser?.uid;
    if (userId != null) {
      final ProgressSnapshot current = await _currentSubjectProgress(
        userId: userId,
        subjectId: subjectId,
      );

      final Set<String> homeworkIds = <String>{...current.completedHomeworkIds};
      final Set<String> challengeIds = <String>{...current.completedChallengeIds};
      if (activity.type == SolveActivityType.homework) {
        homeworkIds.add(activity.id);
      } else if (activity.type == SolveActivityType.challenge) {
        challengeIds.add(activity.id);
      }

      final Map<String, int> earnedMap = <String, int>{
        ...current.earnedPointsByActivity,
        activity.id: earnedPoints,
      };
      final Map<String, int> earnedStarsMap = <String, int>{
        ...current.earnedStarsByActivity,
        activity.id: earnedStars,
      };

      final ProgressSnapshot updated = current.copyWith(
        completedHomeworks: homeworkIds.length,
        completedChallenges: challengeIds.length,
        totalPoints: earnedMap.values.fold<int>(0, (a, b) => a + b),
        totalStars: earnedStarsMap.values.fold<int>(0, (a, b) => a + b),
        completedHomeworkIds: homeworkIds.toList(),
        completedChallengeIds: challengeIds.toList(),
        earnedPointsByActivity: earnedMap,
        earnedStarsByActivity: earnedStarsMap,
        updatedAt: DateTime.now(),
      );

      await _firestoreService.saveProgress(updated);
      await initialize();
    }

    return SolveResult(
      activity: activity,
      correctAnswers: correctAnswers,
      totalQuestions: totalQuestions,
      earnedPoints: earnedPoints,
      earnedStars: earnedStars,
    );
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
}