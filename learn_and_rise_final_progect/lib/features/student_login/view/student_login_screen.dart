import '../../../core/imports/common_imports.dart';
import '../../../core/widgets/bottom_navigation_bar.dart';
class StudentLoginScreen extends StatelessWidget {
  const StudentLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: Stack(
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              height: size.height * 0.78.h,
              decoration:  BoxDecoration(
                color:AppColors.archColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(500.r),
                  topRight: Radius.circular(500.r),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    AppSizes.h10,
                    Center(
                      child: Image.asset(
                        AppImagesConstants.studentsGroup,
                        height: size.height * 0.35.h,
                        fit: BoxFit.contain,
                      ),
                    ),
                    AppSizes.h20,
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      PrimaryText(
                        'اسم الطالب',
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.black,
                        heightText: 1.2.h,
                      ),
                          AppSizes.h10,
                          const CustomTextField(hint: 'أدخل اسمك'),
                          AppSizes.h20,
                          PrimaryText(
                            'الكود التعريفي',
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.black,
                            heightText: 1.2.h,
                          ),
                          AppSizes.h10,
                          const CustomTextField(hint: '******'),
                          AppSizes.h60,
                          const Center(child: LetGoButton()),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

}

class LetGoButton extends StatelessWidget {
  const LetGoButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const BottomNavigationBarScreen()),
              );
            },
            child: Container(
              width: 231.w,
              height: 55.h,
              margin: EdgeInsets.only(bottom: 5.h),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(30.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child:  PrimaryText(
                'هيا بنا!',
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.black,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Positioned(
            right: 205.w,
            bottom: 15.h,
            child: Image.asset(
              AppImagesConstants.happyKidsIcon,
              height: 85.h,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}