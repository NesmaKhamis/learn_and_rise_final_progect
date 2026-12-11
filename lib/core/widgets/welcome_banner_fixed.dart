import '../../../../core/imports/common_imports.dart';

class WelcomeBannerFixed extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imagePath;
  final Color backgroundColor;
  final Color circleColor;
  final double? imageSize;
  final Color textColor;

  const WelcomeBannerFixed({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    this.backgroundColor = AppColors.green3,
    this.circleColor = AppColors.green4,
    this.imageSize,
    this.textColor = Colors.white,
    required bool isSubjectView,

    /// Balanced, more compact proportions (used by the Challenges
    /// screens) without changing the default layout elsewhere.
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: compact ? 176.h : 190.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: double.infinity,
              height: compact ? 132.h : 135.h,
              margin: EdgeInsets.only(
                left: 45.w,
                right: 10.w,
                bottom: 40.h,
                top: 20.h,
              ),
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
                      fontSize: compact ? 19.sp : 22.sp,
                      fontWeight: FontWeight.w900,
                      color: textColor,
                      textAlign: TextAlign.start,
                    ),
                    AppSizes.h10,
                    PrimaryText(
                      subtitle,
                      textAlign: TextAlign.start,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: textColor.withValues(alpha: 0.85),
                      heightText: 1.2.h,
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            left: -5.w,
            bottom: 0,
            child: SizedBox(
              width: compact ? 132.r : 160.r,
              height: compact ? 150.h : 180.h,
              child: Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: compact ? 128.r : 155.r,
                    height: compact ? 128.r : 155.r,
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                  ),

                  Positioned(
                    bottom: 10.h,
                    child: Container(
                      width: compact ? 112.r : 135.r,
                      height: compact ? 112.r : 135.r,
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
                      height: imageSize ?? 150.h,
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
