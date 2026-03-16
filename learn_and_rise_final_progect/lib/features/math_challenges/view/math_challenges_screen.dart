
import 'package:learn_and_rise_final_progect/features/math_challenges/view/widgets/build_challenge_card.dart';
import 'package:learn_and_rise_final_progect/features/math_challenges/view/widgets/build_welcome_banner.dart';
import '../../../core/imports/common_imports.dart';


class MathChallengesScreen extends StatelessWidget {
  const MathChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brown,
      body: SafeArea(
        child: Column(
          children: [
            buildTopProfileBar(
              trailing:
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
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
                    Text(
                      '1,250',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 18.sp,
                      ),
                    ),
                    AppSizes.w6,
                    Icon(Icons.stars, color: AppColors.white, size: 24.sp),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    AppSizes.h10,
                    buildWelcomeBanner(),
                    AppSizes.h10,
                    buildChallengeCard(
                      title: 'تحدي السرعة',
                      subtitle: 'حل 10 مسائل جمع خلال دقيقة واحدة',
                      stars: 4,
                      points: '+50',
                      borderColor: AppColors.green7,
                    ),
                    buildChallengeCard(
                      title: 'تحدي الوحش',
                      subtitle: 'لغز ضرب للمحترفين فقط',
                      stars: 5,
                      points: '+100',
                      borderColor: AppColors.move,
                    ),
                    buildChallengeCard(
                      title: 'تحدي السرعة',
                      subtitle: 'حل 10 مسائل قسمة خلال دقيقتين',
                      stars: 4,
                      points: '+80',
                      borderColor: AppColors.blue5,
                    ),
                    buildChallengeCard(
                      title: 'تحدي السرعة',
                      subtitle: 'حل 10 مسائل جمع خلال دقيقة واحدة',
                      stars: 4,
                      points: '+30',
                      borderColor: AppColors.bink1,
                    ),
                    AppSizes.h20
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
