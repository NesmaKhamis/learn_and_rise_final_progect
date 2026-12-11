import 'package:get/get.dart';

import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/models.dart';
import '../../../data/services/content_service.dart';
import '../../lessons/view/lesson_video_screen.dart';

/// Friendly lesson player shown when a lesson card is tapped.
///
/// It keeps the child on a single readable page with a quick video shortcut and
/// a direct path into the subject quiz.
class LessonDetailScreen extends StatelessWidget {
  const LessonDetailScreen({
    super.key,
    required this.subject,
    required this.lesson,
  });

  final Subject subject;
  final Lesson lesson;

  Color get _accentColor {
    switch (subject.id.toLowerCase()) {
      case 'arabic':
        return ChildColors.arabic;
      case 'math':
        return ChildColors.math;
      case 'science':
        return ChildColors.science;
      case 'english':
        return ChildColors.english;
      default:
        return ChildColors.primaryOrange;
    }
  }

  /// Opens the in-app lesson video player (never the external YouTube app).
  void _openVideo() {
    Get.toNamed(
      AppRoutes.lessonVideo,
      arguments: LessonVideoArgs(
        subject: subject,
        lesson: lesson,
        videoUrl: resolveLessonVideoUrl(lesson: lesson, subject: subject),
      ),
    );
  }

  Future<void> _startQuiz() async {
    try {
      final activity = await ContentService().getQuizActivity(subject);
      Get.toNamed(
        AppRoutes.solveQuiz,
        arguments: SolveFlowArgs(subject: subject, activity: activity),
      );
    } catch (_) {
      Get.snackbar(
        'تعذّر فتح الاختبار',
        'حاول مرة أخرى بعد قليل.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = _accentColor;

    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.xs),
              CustomAppBar(title: 'الدرس', onBackPressed: () => Get.back()),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.xs,
                    AppSpacing.screenPadding,
                    AppSpacing.sectionSpacing,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.cardSpacing),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: [
                              Color.alphaBlend(
                                accent.withValues(alpha: 0.14),
                                ChildColors.cardWhite,
                              ),
                              ChildColors.cardWhite,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusLarge,
                          ),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.16),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.14),
                              blurRadius: 20,
                              offset: const Offset(0, 9),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 170.h,
                              child: Image.asset(
                                (lesson.imageUrl?.isNotEmpty ?? false)
                                    ? lesson.imageUrl!
                                    : AppImagesConstants.teacher,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.elementSpacing),
                            Text(
                              lesson.title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                color: ChildColors.textDark,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusPill,
                                ),
                              ),
                              child: Text(
                                '${lesson.durationMinutes} دقيقة',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w700,
                                  color: accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.cardSpacing),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.cardSpacing),
                        decoration: BoxDecoration(
                          color: ChildColors.cardWhite,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusLarge,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'عن الدرس',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w800,
                                color: ChildColors.textDark,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              lesson.description,
                              style: TextStyle(
                                fontSize: 13.sp,
                                height: 1.5,
                                color: ChildColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sectionSpacing),
                      ElevatedButton.icon(
                        onPressed: _openVideo,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ChildColors.primaryOrange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMedium,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.play_circle_fill_rounded),
                        label: Text(
                          'مشاهدة الشرح',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.elementSpacing),
                      OutlinedButton.icon(
                        onPressed: _startQuiz,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: accent,
                          side: BorderSide(
                            color: accent.withValues(alpha: 0.4),
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMedium,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.quiz_rounded),
                        label: Text(
                          'ابدأ الاختبار',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
