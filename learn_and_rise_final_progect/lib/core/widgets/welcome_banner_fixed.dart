import '../../../../core/imports/common_imports.dart';

class WelcomeBannerFixed extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imagePath;
  final Color backgroundColor;
  final Color circleColor;
  final double? imageSize;

  const WelcomeBannerFixed({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    this.backgroundColor = AppColors.green3,
    this.circleColor = AppColors.green4,
    this.imageSize,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: double.infinity,
              height: 135.h,
              margin: EdgeInsets.only(left: 45.w, right: 10.w, bottom: 40.h, top: 20.h),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(40.r),
              ),
              child: Padding(
                padding: EdgeInsets.only(right: 25.w, left: 30.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PrimaryText(
                      title,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w900,
                      color: AppColors.black,
                      textAlign: TextAlign.start,
                    ),
                    AppSizes.h10,
                    PrimaryText(
                      subtitle,
                      textAlign: TextAlign.start,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.gray4,
                      heightText: 1.2.h,
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            left: 0,
            bottom: 0,
            child: SizedBox(
              width: 150.r,
              height: 190.h,
              child: Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 160.r,
                    height: 160.r,
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Positioned(
                    bottom: 8.r,
                    child: Container(
                      width: 135.r,
                      height: 135.r,
                      decoration: BoxDecoration(
                        color: circleColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 15.h,
                    child: Image.asset(
                      imagePath,
                      height: imageSize ?? 180.h,
                      fit: BoxFit.contain,
                    ),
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