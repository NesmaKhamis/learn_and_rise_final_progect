import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../data/models/subject.dart';
import '../../../data/services/content_service.dart';

class MathModuleScreen extends StatelessWidget {
  const MathModuleScreen({super.key, required this.subject});
  final Subject subject;

  Color get _subjectThemeColor {
    if (subject.id == 'arabic') return AppColors.green2;
    if (subject.id == 'math') return AppColors.blue3;
    if (subject.id == 'science') return AppColors.yellow4;
    if (subject.id == 'english') return AppColors.brown1;

    if (subject.id == 'english' || subject.id == 'english') return Colors.green;
    return Colors.teal;
  }

  @override
  Widget build(BuildContext context) {
    final Color themeColor = _subjectThemeColor;

    final bool isAvailable = subject.id == 'arabic' ||
        subject.id == 'math' ||
        subject.id == 'science' ||
        subject.id == 'english';

    return Scaffold(
      backgroundColor: AppColors.ghostWhite,
      body: SafeArea(
        child: FutureBuilder<_ModuleCounts>(
          future: isAvailable ? _loadCounts() : Future<_ModuleCounts>.value(const _ModuleCounts()),
          builder: (context, snapshot) {
            final counts = snapshot.data ?? const _ModuleCounts();
            return Column(
              children: [
                CustomAppBar(
                  title: subject.title,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: WelcomeBannerFixed(
                    isSubjectView: true,
                    subtitle: isAvailable ? 'اختر أحد الاقسام لتبدأ رحلة التعلم' : 'قريباً في رحلة تعلمك الممتعة',
                    title: 'أهلاً يا بطل!',
                    imagePath: subject.id == 'arabic' ? 'assets/images/grade1.png' : AppImagesConstants.studentsWelcome,
                    backgroundColor: themeColor,
                    circleColor: themeColor.withValues(alpha: 0.5),
                  ),
                ),
                AppSizes.h20,
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 20.w,
                      mainAxisSpacing: 20.h,
                      children: [
                        _buildCard(context, 'الدروس', '${counts.lessons} درس', AppImagesConstants.teacher, isAvailable, AppRoutes.lessons, themeColor),
                        _buildCard(context, 'الواجبات', '${counts.homeworks} مهام', AppImagesConstants.homework, isAvailable, AppRoutes.homeworks, themeColor),
                        _buildCard(context, 'التحديات', '${counts.challenges} تحديات', AppImagesConstants.boyThinking, isAvailable, AppRoutes.challenges, themeColor),
                        CategoryCard(
                          title: 'أسئلة عامة',
                          subtitle: isAvailable ? '${counts.questions} أسئلة' : 'قريباً',
                          imagePath: AppImagesConstants.lightbulbQuestion,
                          isDisabled: false,
                          activeColor: themeColor,
                          onTap: () async {
                            if (isAvailable) {
                              final activity = await ContentService().getQuizActivity(subject);
                              if (!context.mounted) return;
                              Navigator.pushNamed(context, AppRoutes.solveQuiz, arguments: SolveFlowArgs(subject: subject, activity: activity));
                            } else {
                              _showComingSoonPage(context, 'أسئلة عامة');
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, String title, String subtitle, String img, bool available, String route, Color activeColor) {
    return CategoryCard(
      title: title,
      subtitle: available ? subtitle : 'قريباً',
      imagePath: img,
      isDisabled: false,
      activeColor: activeColor,
      onTap: () {
        if (available) {
          Navigator.pushNamed(context, route, arguments: SubjectRouteArgs(subject: subject));
        } else {
          _showComingSoonPage(context, title);
        }
      },
    );
  }

  void _showComingSoonPage(BuildContext context, String title) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (newContext) => Scaffold(
          backgroundColor: AppColors.white,
          body: SafeArea(
              child: Column(
                children: [
                  CustomAppBar(
                    title: title,
                    onBackPressed: () => Navigator.of(newContext).pop(),
                  ),
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(AppImagesConstants.boyThinking, height: 180.h),
                          AppSizes.h20,
                          PrimaryText('هذا القسم غير متاح حالياً', fontSize: 22.sp, fontWeight: FontWeight.w900, color: AppColors.gray),
                        ],
                      ),
                    ),
                  ),
                ],
              )
          ),
        ),
      ),
    );
  }

  Future<_ModuleCounts> _loadCounts() async {
    final service = ContentService();
    try {
      final results = await Future.wait([
        service.getLessons(subject.id),
        service.getHomeworks(subject.id),
        service.getChallenges(subject.id),
        service.getQuizQuestions(subject.id),
      ]);
      return _ModuleCounts(
          lessons: (results[0] as List).length,
          homeworks: (results[1] as List).length,
          challenges: (results[2] as List).length,
          questions: (results[3] as List).length
      );
    } catch (e) {
      return const _ModuleCounts();
    }
  }
}

class _ModuleCounts {
  const _ModuleCounts({this.lessons = 0, this.homeworks = 0, this.challenges = 0, this.questions = 0});
  final int lessons, homeworks, challenges, questions;
}