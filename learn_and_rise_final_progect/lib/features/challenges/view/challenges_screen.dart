
import '../../../core/imports/common_imports.dart';
import '../../../core/widgets/welcome_banner_fixed.dart';


class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:AppColors.ghostWhite2,
      body: SafeArea(
        child: Column(
          children: [
            CustomAppBar(
              title: 'قائمة التحديات',
              actions: [],
              onBackPressed:() {
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    AppSizes.h10,
                    WelcomeBannerFixed(
                      subtitle: 'هيا ابدأ التحدي لكسب\nالمزيد من النقاط',
                      title:'أهلا بك يا مغامر!' ,
                      imagePath: AppImagesConstants.boyCharacterHappy ,
                      circleColor: AppColors.green4 ,
                      backgroundColor:AppColors.green3 ,
                      imageSize: 125,

                    ),
                    AppSizes.h50,
                    const ChallengeCard(
                      title: 'تحديات اللغة العربية',
                      points: '1000+',
                      shadowColor: AppColors.orange,
                    ),
                    AppSizes.h25,
                    const ChallengeCard(
                      title: 'تحديات مادة الرياضيات',
                      points: '1000+',
                      shadowColor: AppColors.bink,
                    ),
                    AppSizes.h25,
                    const ChallengeCard(
                      title: 'تحديات مادة العلوم',
                      points: '1000+',
                      shadowColor: AppColors.yellow,
                    ),
                    AppSizes.h25,
                    const ChallengeCard(
                      title: 'تحديات مادة اللغة الانجليزية',
                      points: '1000+',
                      shadowColor: AppColors.green,
                    ),
                    AppSizes.h30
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




