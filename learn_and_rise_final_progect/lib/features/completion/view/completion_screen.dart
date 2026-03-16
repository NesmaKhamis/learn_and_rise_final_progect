import '../../../../../core/imports/common_imports.dart';
import '../../../core/widgets/background_bot.dart';

class CompletionScreen extends StatelessWidget {
  const CompletionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.ghostWhite6,
        body: ScatteredDotsBackground(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppSizes.h40,
                      Container(
                        width: 120.w,
                        height: 120.w,
                        decoration:  BoxDecoration(
                          color: AppColors.orange9,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.check,
                            color: AppColors.white,
                            size: 100.sp,
                            weight: 1000,
                          ),
                        ),
                      ),
                      AppSizes.h30,
                      PrimaryText(
                        'أحسنت يا بطل!',
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w900,
                          color: AppColors.black,
                        ),
                      AppSizes.h8,
                      PrimaryText(
                        'لقد أنهيت الواجب بنجاح',
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.gray2,
                      ),
                      AppSizes.h20,
                      StarRating(),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.ghostWhite5,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(60.r),
                      topRight: Radius.circular(60.r),
                    ),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(28.w, 45.h, 28.w, 45.h),
                    child: Column(
                      children: [
                        AppSizes.h20,
                        PrimaryButton(text: 'التالي', icon: Icons.navigate_next),
                        AppSizes.h20,
                        Row(
                          children: [
                            Expanded(
                              child: ActionLongButton(
                                label: 'محاولة مرة أخرى',
                                icon: Icons.refresh_rounded,
                              ),
                            ),
                            AppSizes.w10,
                            ActionCircleButton(icon: Icons.home_outlined),
                          ],
                        ),
                      ],
                    ),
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
