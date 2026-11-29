import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../data/models/models.dart';
import '../../../data/services/app_progress_service.dart';
import '../../../data/services/content_service.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({
    super.key,
    this.subject,
  });

  final Subject? subject;

  Color _getSubjectColor(String subjectId) {
    switch (subjectId) {
      case 'arabic':
        return AppColors.green2;
      case 'math':
        return AppColors.blue3;
      case 'science':
        return AppColors.yellow4;
      case 'english':
        return AppColors.brown1;
      default:
        return AppColors.orange;
    }
  }

  Color _getSubjectBackgroundColor(String subjectId) {
    switch (subjectId) {
      case 'arabic':
        return const Color(0xFFEEF3FF);
      case 'math':
        return const Color(0xFFFFF5EB);
      case 'science':
        return const Color(0xFFF0FFF4);
      case 'english':
        return const Color(0xFFF3F0FF);
      default:
        return AppColors.ghostWhite2;
    }
  }

  Color _challengeColor(String challengeId, String subjectId) {
    if (challengeId.contains('monster')) {
      return AppColors.bink;
    }
    return _getSubjectColor(subjectId);
  }

  @override
  Widget build(BuildContext context) {
    if (subject == null) {
      return const _ChallengesSubjectsView();
    }

    final Color primaryColor = _getSubjectColor(subject!.id);
    final Color bgColor = _getSubjectBackgroundColor(subject!.id);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            CustomAppBar(
              title: 'قائمة التحديات',
              onBackPressed: () => Navigator.pop(context),
              actions: const <Widget>[],
            ),
            Expanded(
              child: FutureBuilder<List<Challenge>>(
                future: ContentService().getChallenges(subject!.id),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final List<Challenge> challenges = snapshot.data ?? const <Challenge>[];

                  return ValueListenableBuilder<AppProgressSnapshot>(
                    valueListenable: AppProgressService.instance.progress,
                    builder: (context, progress, _) {
                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          children: [
                            AppSizes.h10,
                            WelcomeBannerFixed(
                              isSubjectView: true,
                              title: 'أهلاً يا بطل!',
                              subtitle: 'مستعد لتحدي اليوم؟',
                              imagePath: subject!.id == 'arabic'
                                  ? 'assets/images/grade3.png'
                                  : 'assets/images/kids_running.png',
                              circleColor: primaryColor.withValues(alpha: 0.4),
                              backgroundColor: primaryColor,
                              imageSize: 140,
                            ),
                            AppSizes.h50,

                            ...challenges.map((challenge) {
                              final bool isCompleted = AppProgressService.instance.isChallengeCompleted(challenge.id);
                              final int earnedPoints = AppProgressService.instance.earnedPointsForActivity(challenge.id);
                              final int earnedStars = AppProgressService.instance.earnedStarsForActivity(challenge.id);

                              return Padding(
                                padding: EdgeInsets.only(bottom: 25.h),
                                child: ChallengeCard(
                                  title: challenge.title,
                                  description: challenge.description,
                                  points: isCompleted ? '$earnedPoints نقطة' : '${challenge.pointsReward}+',
                                  starCount: challenge.starsReward,
                                  earnedStars: earnedStars,
                                  shadowColor: _challengeColor(challenge.id, subject!.id),
                                  isCompleted: isCompleted,
                                  actionLabel: isCompleted ? 'العب مرة أخرى' : 'ابدأ الآن',
                                  onTap: () async {
                                    final activity = await ContentService().getChallengeActivity(challenge);
                                    if (!context.mounted) return;
                                    Navigator.pushNamed(
                                      context,
                                      subject!.id == 'math' ? AppRoutes.mathChallenge : AppRoutes.solveChallenge,
                                      arguments: SolveFlowArgs(subject: subject!, activity: activity),
                                    );
                                  },
                                ),
                              );
                            }),

                            if (subject!.id == 'arabic') ...[
                              _buildStaticChallengeCard('تحدي صائد الحروف', 'ابحث عن الحروف المخفية في الغابة'),
                              _buildStaticChallengeCard('تحدي ترتيب الجمل', 'رتب الكلمات المبعثرة لتكوين جملة مفيدة'),
                            ],
                            AppSizes.h30,
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaticChallengeCard(String title, String desc) {
    return Padding(
      padding: EdgeInsets.only(bottom: 25.h),
      child: ChallengeCard(
        title: title,
        description: desc,
        points: '50+',
        starCount: 5,
        earnedStars: 0,
        shadowColor: AppColors.blue,
        actionLabel: 'قريباً',
        onTap: () {},
      ),
    );
  }
}

class _ChallengesSubjectsView extends StatelessWidget {
  const _ChallengesSubjectsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ghostWhite2,
      body: SafeArea(
        child: Column(
          children: [
            CustomAppBar(
              title: 'قائمة التحديات',
              actions: const <Widget>[],
            ),
            Expanded(
              child: FutureBuilder<List<Subject>>(
                future: ContentService().getSubjects(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final List<Subject> subjects = snapshot.data ?? const <Subject>[];
                  if (subjects.isEmpty) {
                    return const _ChallengesEmptyState();
                  }

                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      children: [
                        AppSizes.h10,
                        WelcomeBannerFixed(
                          isSubjectView: false,
                          subtitle: 'اختر مادة ثم ابدأ التحدي لكسب\nالمزيد من النقاط',
                          title: 'أهلاً بك يا مغامر!',
                          imagePath: AppImagesConstants.boyCharacter,
                          circleColor: AppColors.green4,
                          backgroundColor: AppColors.green3,
                          imageSize: 150,
                        ),
                        AppSizes.h50,
                        ...subjects.map((subject) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: 25.h),
                            child: ChallengeCard(
                              title: 'تحديات ${subject.title}',
                              description: 'اختر هذه المادة لبدء التحديات',
                              points: '0+',
                              starCount: 5,
                              earnedStars: 0,
                              shadowColor: _subjectChallengeColor(subject.id),
                              actionLabel: 'ابدأ الآن',
                              statusLabel: 'افتح الساحة',
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.challenges,
                                  arguments: SubjectRouteArgs(subject: subject),
                                );
                              },
                            ),
                          );
                        }),
                        AppSizes.h30,
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _subjectChallengeColor(String subjectId) {
  switch (subjectId) {
    case 'math':
      return AppColors.orange;
    case 'arabic':
      return AppColors.blue;
    case 'science':
      return AppColors.green5;
    case 'english':
      return AppColors.move;
    default:
      return AppColors.blue;
  }
}

class _ChallengesEmptyState extends StatelessWidget {
  const _ChallengesEmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: PrimaryText(
        'لا توجد تحديات متاحة حالياً.',
        fontSize: 18.sp,
        fontWeight: FontWeight.w800,
        color: AppColors.gray3,
      ),
    );
  }
}