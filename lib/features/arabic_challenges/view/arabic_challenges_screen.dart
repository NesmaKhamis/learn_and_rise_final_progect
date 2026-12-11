import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/child_bottom_nav.dart';
import '../../../data/services/app_progress_service.dart';
import '../../math_challenges/view/widgets/build_challenge_card.dart';
import '../../math_challenges/view/widgets/build_welcome_banner.dart';

class ArabicChallengesScreen extends StatelessWidget {
  const ArabicChallengesScreen({super.key, this.showBottomNav = true});

  /// Mirrors the other child tabs: hidden when hosted inside the shell.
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
      backgroundColor: AppColors.brown,
      bottomNavigationBar: showBottomNav
          ? ChildBottomNav(currentIndex: 1, onTabSelected: _handleTab)
          : null,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              buildTopProfileBar(
                trailing: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.orange10,
                    borderRadius: BorderRadius.circular(25.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Live points from the shared progress service.
                      ValueListenableBuilder<AppProgressSnapshot>(
                        valueListenable: AppProgressService.instance.progress,
                        builder:
                            (
                              BuildContext context,
                              AppProgressSnapshot snapshot,
                              Widget? child,
                            ) {
                              return Text(
                                '${snapshot.totalPoints}',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18.sp,
                                ),
                              );
                            },
                      ),
                      SizedBox(width: 6.w),
                      Icon(Icons.stars, color: AppColors.white, size: 24.sp),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: Column(
                    children: [
                      AppSizes.h10,
                      buildWelcomeBanner(),
                      AppSizes.h10,
                      buildChallengeCard(
                        title: 'تحدي صائد الحروف',
                        subtitle: 'ابحث عن الحروف المخفية في الغابة',
                        stars: 4,
                        points: '+50',
                        borderColor: AppColors.green7,
                      ),
                      buildChallengeCard(
                        title: 'تحدي صانع الكلمات',
                        subtitle: 'اسحب الحروف لتركيب العديد من الكلمات',
                        stars: 5,
                        points: '+100',
                        borderColor: AppColors.move,
                      ),
                      buildChallengeCard(
                        title: 'نحلة التهجئة',
                        subtitle: 'استمع للكلمة وتهجاها بذكاء',
                        stars: 4,
                        points: '+80',
                        borderColor: AppColors.blue5,
                      ),
                      buildChallengeCard(
                        title: 'تحدي صائد الكلمات',
                        subtitle: 'ابحث عن الكلمات المخفية في الغابة',
                        stars: 4,
                        points: '+30',
                        borderColor: AppColors.bink1,
                      ),
                      AppSizes.h20,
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
