import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/grade/student_grade.dart';
import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/child_bottom_nav.dart';
import '../../../core/widgets/entrance_animation.dart';
import '../../../data/models/models.dart';
import '../../../data/services/app_progress_service.dart';
import '../../../data/services/content_service.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key, this.subject, this.showBottomNav = true});

  final Subject? subject;

  /// When hosted inside [ChildShellScreen] the shell already renders the
  /// bottom navigation bar, so it is hidden here to avoid a double bar.
  /// Standalone (routed) instances show it with tab 1 highlighted.
  final bool showBottomNav;

  void _handleTab(int index) {
    if (index == 1) return;
    HapticFeedback.selectionClick();
    switch (index) {
      case 0:
        Get.toNamed(AppRoutes.dashboard);
        break;
      case 2:
        Get.toNamed(AppRoutes.achievements);
        break;
      case 3:
        Get.toNamed(AppRoutes.profile);
        break;
    }
  }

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
      return _ChallengesSubjectsView(showBottomNav: showBottomNav);
    }

    final Color primaryColor = _getSubjectColor(subject!.id);
    final Color bgColor = _getSubjectBackgroundColor(subject!.id);

    return Scaffold(
      backgroundColor: bgColor,
      bottomNavigationBar: showBottomNav
          ? ChildBottomNav(currentIndex: 1, onTabSelected: _handleTab)
          : null,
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
                future: ContentService().getChallenges(
                  subject!.id,
                  grade:
                      StudentGrade.normalizeGradeId(subject!.grade) ??
                      AppProgressService.instance.savedGradeId,
                ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final List<Challenge> challenges =
                      snapshot.data ?? const <Challenge>[];

                  return ValueListenableBuilder<AppProgressSnapshot>(
                    valueListenable: AppProgressService.instance.progress,
                    builder: (context, progress, _) {
                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.screenPadding,
                        ),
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
                              imageSize: 104,
                              compact: true,
                            ),
                            AppSizes.h20,

                            ...challenges.asMap().entries.map((entry) {
                              final int cardIndex = entry.key;
                              final Challenge challenge = entry.value;
                              final bool isCompleted = AppProgressService
                                  .instance
                                  .isChallengeCompleted(challenge.id);
                              final int earnedPoints = AppProgressService
                                  .instance
                                  .earnedPointsForActivity(challenge.id);
                              final int earnedStars = AppProgressService
                                  .instance
                                  .earnedStarsForActivity(challenge.id);

                              return EntranceAnimation(
                                index: cardIndex,
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: 16.h),
                                  child: ChallengeCard(
                                    title: challenge.title,
                                    description: challenge.description,
                                    points: isCompleted
                                        ? '$earnedPoints نقطة'
                                        : '${challenge.pointsReward}+',
                                    starCount: challenge.starsReward,
                                    earnedStars: earnedStars,
                                    shadowColor: _challengeColor(
                                      challenge.id,
                                      subject!.id,
                                    ),
                                    isCompleted: isCompleted,
                                    actionLabel: isCompleted
                                        ? 'العب مرة أخرى'
                                        : 'ابدأ الآن',
                                    onTap: () async {
                                      final activity = await ContentService()
                                          .getChallengeActivity(challenge);
                                      if (!context.mounted) return;
                                      Navigator.pushNamed(
                                        context,
                                        subject!.id == 'math'
                                            ? AppRoutes.mathChallenge
                                            : AppRoutes.solveChallenge,
                                        arguments: SolveFlowArgs(
                                          subject: subject!,
                                          activity: activity,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            }),

                            if (subject!.id == 'arabic') ...[
                              _buildStaticChallengeCard(
                                'تحدي صائد الحروف',
                                'ابحث عن الحروف المخفية في الغابة',
                                index: challenges.length,
                              ),
                              _buildStaticChallengeCard(
                                'تحدي ترتيب الجمل',
                                'رتب الكلمات المبعثرة لتكوين جملة مفيدة',
                                index: challenges.length + 1,
                              ),
                            ],
                            AppSizes.h20,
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

  Widget _buildStaticChallengeCard(String title, String desc, {int index = 0}) {
    return EntranceAnimation(
      index: index,
      child: Padding(
        padding: EdgeInsets.only(bottom: 16.h),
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
      ),
    );
  }
}

class _ChallengesSubjectsView extends StatelessWidget {
  const _ChallengesSubjectsView({this.showBottomNav = true});

  final bool showBottomNav;

  void _handleTab(int index) {
    if (index == 1) return;
    HapticFeedback.selectionClick();
    switch (index) {
      case 0:
        Get.toNamed(AppRoutes.dashboard);
        break;
      case 2:
        Get.toNamed(AppRoutes.achievements);
        break;
      case 3:
        Get.toNamed(AppRoutes.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ghostWhite2,
      bottomNavigationBar: showBottomNav
          ? ChildBottomNav(currentIndex: 1, onTabSelected: _handleTab)
          : null,
      body: SafeArea(
        child: Column(
          children: [
            CustomAppBar(title: 'قائمة التحديات', actions: const <Widget>[]),
            Expanded(
              child: FutureBuilder<List<Subject>>(
                future: ContentService().getSubjects(
                  grade: AppProgressService.instance.savedGradeId,
                ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final List<Subject> subjects =
                      snapshot.data ?? const <Subject>[];
                  if (subjects.isEmpty) {
                    return const _ChallengesEmptyState();
                  }

                  // Live per-subject points & stars: rebuilds instantly
                  // whenever the shared progress snapshot changes.
                  return ValueListenableBuilder<AppProgressSnapshot>(
                    valueListenable: AppProgressService.instance.progress,
                    builder: (context, progress, _) {
                      final AppProgressService service =
                          AppProgressService.instance;
                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.screenPadding,
                        ),
                        child: Column(
                          children: [
                            AppSizes.h10,
                            WelcomeBannerFixed(
                              isSubjectView: false,
                              subtitle:
                                  'اختر مادة ثم ابدأ التحدي لكسب\nالمزيد من النقاط',
                              title: 'أهلاً بك يا مغامر!',
                              imagePath: AppImagesConstants.boyCharacter,
                              circleColor: AppColors.green4,
                              backgroundColor: AppColors.green3,
                              imageSize: 112,
                              compact: true,
                            ),
                            AppSizes.h20,
                            ...subjects.asMap().entries.map((entry) {
                              final int cardIndex = entry.key;
                              final Subject subject = entry.value;
                              final int earnedPoints = service
                                  .earnedPointsForSubject(subject.id);
                              final int earnedStars = service
                                  .earnedStarsForSubject(subject.id)
                                  .clamp(0, 5);
                              return EntranceAnimation(
                                index: cardIndex,
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: 16.h),
                                  child: ChallengeCard(
                                    title: 'تحديات ${subject.title}',
                                    description:
                                        'اختر هذه المادة لبدء التحديات',
                                    points: earnedPoints > 0
                                        ? '$earnedPoints نقطة'
                                        : '0+',
                                    starCount: 5,
                                    earnedStars: earnedStars,
                                    shadowColor: _subjectChallengeColor(
                                      subject.id,
                                    ),
                                    actionLabel: 'ابدأ الآن',
                                    statusLabel: 'افتح الساحة',
                                    onTap: () {
                                      Navigator.pushNamed(
                                        context,
                                        AppRoutes.challenges,
                                        arguments: SubjectRouteArgs(
                                          subject: subject,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            }),
                            AppSizes.h20,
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
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.green3.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.emoji_events_outlined,
                size: 36,
                color: AppColors.green2,
              ),
            ),
            const SizedBox(height: AppSpacing.cardSpacing),
            PrimaryText(
              'لا توجد تحديات متاحة حالياً.',
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.gray3,
            ),
            const SizedBox(height: AppSpacing.xs),
            PrimaryText(
              'عُد قريباً لتجد تحديات جديدة بانتظارك!',
              fontSize: 12.5.sp,
              color: AppColors.gray5,
            ),
          ],
        ),
      ),
    );
  }
}
