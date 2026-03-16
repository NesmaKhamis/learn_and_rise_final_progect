import 'package:learn_and_rise_final_progect/features/math_module/view/math_module_screen.dart';

import '../../../core/imports/common_imports.dart';
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.inputBackground,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 16.0, right: 20.0, left: 20.0),
              child: HeaderSection(),
            ),
            AppSizes.h10,
            Image.asset(
              AppImagesConstants.boyThinking,
              height: 160.h,
              fit: BoxFit.contain,
            ),
            AppSizes.h16,
            PrimaryText(
              'أي مادة تريد استكشافها؟',
              textAlign: TextAlign.center,
              fontSize: 20.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.yellow2,
              heightText: 1.1.h,

            ),
            AppSizes.h10,
            PrimaryText(
              'اختر رحلتك التعليمية القادمة',
              textAlign: TextAlign.center,
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.gray3,

            ),
            AppSizes.h30,
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 24,
                  childAspectRatio: 0.88,
                  physics: const BouncingScrollPhysics(),
                  children:  [
                    SubjectCard(
                      title: 'اللغة العربية',
                      imagePath: AppImagesConstants.arabic,
                      shadowColor: AppColors.yellow2,
                      () {

                      },
                    ),
                    SubjectCard(
                      title: 'الرياضيات',
                      imagePath: AppImagesConstants.math,
                      shadowColor: AppColors.bink,
                          () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => const MathModuleScreen()),
                            );
                      },
                    ),
                    SubjectCard(
                      title: 'العلوم',
                      imagePath: AppImagesConstants.science,
                      shadowColor: AppColors.blue,
                          () {

                      },
                    ),
                    SubjectCard(
                      title: 'English',
                      imagePath: AppImagesConstants.english,
                      shadowColor: AppColors.green,
                          () {

                      },
                    ),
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
