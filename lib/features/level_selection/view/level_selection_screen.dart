import 'package:learn_and_rise_final_progect/features/level_selection/view/widgets/level_card.dart';
import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../data/services/app_progress_service.dart';

class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({super.key});

  Future<void> _goToHome(BuildContext context) async {
    await AppProgressService.instance.initialize();
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.homeShell);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.inputBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 16.0, right: 20.0, left: 20.0),
              child: HeaderSection(),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AppSizes.h20,
                    Container(
                      width: 110.w,
                      height: 110.h,
                      decoration: BoxDecoration(
                        color: AppColors.bgColor,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.menu_book_rounded,
                        size: 58,
                        color: AppColors.orange,
                      ),
                    ),
                    AppSizes.h20,
                    PrimaryText(
                      'أهلاً بك يا بطل, اختر مستواك الدراسي',
                      textAlign: TextAlign.center,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.gray,
                      letterSpacing: -0.5,
                    ),
                    AppSizes.h20,
                    LevelCard(
                      title: 'الصف الأول',
                      subtitle: 'ابدأ رحلة التعلم الممتعة',
                      imagePath: AppImagesConstants.grade1,
                      gradientColors: AppColors.levelCardGradient.colors,
                      textColor: AppColors.blue2,
                      onTap: () => _goToHome(context),
                      isDisabled: false,
                    ),
                    AppSizes.h20,
                    LevelCard(
                      title: 'الصف الثاني',
                      subtitle: 'مغامرات جديدة بانتظارك!',
                      imagePath: AppImagesConstants.grade2,
                      gradientColors: AppColors.levelCardGradient2.colors,
                      textColor: AppColors.green2,
                      onTap: null,
                      isDisabled: true,
                    ),
                    AppSizes.h20,
                    LevelCard(
                      title: 'الصف الثالث',
                      subtitle: 'اكتشف مهاراتك العبقرية',
                      imagePath: AppImagesConstants.grade3,
                      gradientColors: AppColors.levelCardGradient3.colors,
                      textColor: AppColors.white,
                      isYellow: true,
                      onTap: null,
                      isDisabled: true,
                    ),
                    AppSizes.h30,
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
