
import '../../../../core/imports/common_imports.dart';

class MathModuleScreen extends StatelessWidget {
  const MathModuleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ghostWhite,
      body: Column(
        children: [
          AppSizes.h30,
          CustomAppBar(
            title: 'مادة الرياضيات',
            actions: [],
            onBackPressed: () {
              //Navigator.pop(context);
            },
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: WelcomeBannerFixed(
              subtitle: 'اختر أحد الاقسام لتبدأ رحلة \nالتعلم الممتعة لليوم',
              title: 'أهلا يا بطل!',
              imagePath: AppImagesConstants.studentsWelcome,
              circleColor: AppColors.orange2.withValues(alpha: 0.58),
              backgroundColor: AppColors.brown,
              imageSize: 125,
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 20.w,
                mainAxisSpacing: 20.h,
                childAspectRatio: 1.1,
                physics: const BouncingScrollPhysics(),
                children: [
                  CategoryCard(
                    title: 'الدروس',
                    subtitle: '12 درس',
                    imagePath: AppImagesConstants.teacher,
                  ),
                  CategoryCard(
                    title: 'الواجبات',
                    subtitle: '3 مهام',
                    imagePath: AppImagesConstants.homework,
                  ),
                  CategoryCard(
                    title: 'التحديات',
                    imagePath: AppImagesConstants.boyThinking,
                  ),
                  CategoryCard(
                    title: 'أسئلة عامة',
                    imagePath: AppImagesConstants.lightbulbQuestion,
                  ),
                ],
              ),
            ),
          ),

        ],
      ),
    );
  }
}
