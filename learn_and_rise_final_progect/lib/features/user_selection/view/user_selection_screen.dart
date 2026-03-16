import '../../../core/imports/common_imports.dart';
class UserSelectionScreen extends StatelessWidget {
  const UserSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              Center(
                child: Image.asset(
                  AppImagesConstants.headerCharacters,
                  height: size.height * 0.32.h,
                  fit: BoxFit.contain,
                ),
              ),
              AppSizes.h20,
               Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: PrimaryText(
                  'مرحباً بك! من سيستخدم التطبيق اليوم؟',
                  textAlign: TextAlign.center,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.gray,
                    heightText: 1.3.h,
                  ),
                ),
              AppSizes.h30,
              UserCard(
                title: 'طالب/ة',
                subtitle: 'أريد استكشاف الدروس والتحديات والتعلم أكثر',
                iconAsset: AppImagesConstants.studentIcon,
                arrowColor: AppColors.orange,
                borderColor:  AppColors.orange,
                onTap: () {

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const StudentLoginScreen()),
                  );
                },
              ),
              AppSizes.h30,
              UserCard(
                title: 'ولي أمر',
                subtitle: 'أريد متابعة تقدم طفلي وادارة الدروس',
                iconAsset: AppImagesConstants.parentIcon,
                arrowColor: AppColors.yellow,
                borderColor: AppColors.yellow,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
