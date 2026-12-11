import 'package:get/get.dart';

import '../../../core/grade/student_grade.dart';
import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/subject.dart';
import '../../../data/services/app_progress_service.dart';
import '../../../data/services/content_service.dart';

class MathModuleScreen extends StatelessWidget {
  const MathModuleScreen({super.key, required this.subject});
  final Subject subject;

  static const Set<String> _supportedSubjects = <String>{
    'arabic',
    'math',
    'science',
    'english',
  };

  bool get _isAvailable =>
      _supportedSubjects.contains(subject.id.toLowerCase());

  /// Subject-aware palette so the same screen works for every subject.
  Color get _subjectThemeColor {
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

  @override
  Widget build(BuildContext context) {
    final Color themeColor = _subjectThemeColor;

    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      body: SafeArea(
        child: FutureBuilder<_ModuleCounts>(
          future: _isAvailable
              ? _loadCounts()
              : Future<_ModuleCounts>.value(const _ModuleCounts()),
          builder: (context, snapshot) {
            final _ModuleCounts counts = snapshot.data ?? const _ModuleCounts();

            return Column(
              children: [
                CustomAppBar(
                  title: subject.title,
                  onBackPressed: () => Get.back(),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: WelcomeBannerFixed(
                    isSubjectView: true,
                    subtitle: _isAvailable
                        ? 'اختر أحد الأقسام لتبدأ رحلة التعلم'
                        : 'قريباً في رحلة تعلمك الممتعة',
                    title: 'أهلاً يا بطل!',
                    imagePath: subject.id == 'arabic'
                        ? AppImagesConstants.grade1
                        : AppImagesConstants.studentsWelcome,
                    backgroundColor: themeColor,
                    circleColor: themeColor.withValues(alpha: 0.55),
                  ),
                ),
                Expanded(
                  child: GridView.count(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenPadding,
                      AppSpacing.xs,
                      AppSpacing.screenPadding,
                      AppSpacing.sectionSpacing,
                    ),
                    physics: const BouncingScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSpacing.cardSpacing,
                    mainAxisSpacing: AppSpacing.cardSpacing,
                    childAspectRatio: 0.92,
                    children: [
                      _buildCard(
                        context,
                        title: 'الدروس',
                        subtitle: '${counts.lessons} درس',
                        imagePath: AppImagesConstants.teacher,
                        route: AppRoutes.lessons,
                        themeColor: themeColor,
                      ),
                      _buildCard(
                        context,
                        title: 'الواجبات',
                        subtitle: '${counts.homeworks} مهام',
                        imagePath: AppImagesConstants.homework,
                        route: AppRoutes.homeworks,
                        themeColor: themeColor,
                      ),
                      _buildCard(
                        context,
                        title: 'التحديات',
                        subtitle: '${counts.challenges} تحديات',
                        imagePath: AppImagesConstants.boyThinking,
                        route: AppRoutes.challenges,
                        themeColor: themeColor,
                      ),
                      CategoryCard(
                        title: 'أسئلة عامة',
                        subtitle: _isAvailable
                            ? '${counts.questions} أسئلة'
                            : 'قريباً',
                        imagePath: AppImagesConstants.lightbulbQuestion,
                        isDisabled: !_isAvailable,
                        activeColor: themeColor,
                        onTap: _isAvailable
                            ? _openQuiz
                            : () => _showComingSoon('أسئلة عامة'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String imagePath,
    required String route,
    required Color themeColor,
  }) {
    return CategoryCard(
      title: title,
      subtitle: _isAvailable ? subtitle : 'قريباً',
      imagePath: imagePath,
      isDisabled: !_isAvailable,
      activeColor: themeColor,
      onTap: () {
        if (_isAvailable) {
          Get.toNamed(route, arguments: SubjectRouteArgs(subject: subject));
        } else {
          _showComingSoon(title);
        }
      },
    );
  }

  Future<void> _openQuiz() async {
    try {
      final activity = await ContentService().getQuizActivity(subject);
      Get.toNamed(
        AppRoutes.solveQuiz,
        arguments: SolveFlowArgs(subject: subject, activity: activity),
      );
    } catch (error) {
      Get.snackbar(
        'تعذّر فتح الأسئلة',
        'حاول مرة أخرى بعد قليل.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _showComingSoon(String title) {
    Get.dialog<void>(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        ),
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              AppImagesConstants.boyThinking,
              height: 140.h,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'هذا القسم غير متاح حالياً، لكنه قادم قريباً!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: ChildColors.textMuted),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('حسناً')),
        ],
      ),
    );
  }

  Future<_ModuleCounts> _loadCounts() async {
    final ContentService service = ContentService();
    final String? grade =
        StudentGrade.normalizeGradeId(subject.grade) ??
        AppProgressService.instance.savedGradeId;
    try {
      final results = await Future.wait([
        service.getLessons(subject.id, grade: grade),
        service.getHomeworks(subject.id, grade: grade),
        service.getChallenges(subject.id, grade: grade),
        service.getQuizQuestions(subject.id, grade: grade),
      ]);
      return _ModuleCounts(
        lessons: (results[0] as List).length,
        homeworks: (results[1] as List).length,
        challenges: (results[2] as List).length,
        questions: (results[3] as List).length,
      );
    } catch (e) {
      return const _ModuleCounts();
    }
  }
}

class _ModuleCounts {
  const _ModuleCounts({
    this.lessons = 0,
    this.homeworks = 0,
    this.challenges = 0,
    this.questions = 0,
  });

  final int lessons;
  final int homeworks;
  final int challenges;
  final int questions;
}
