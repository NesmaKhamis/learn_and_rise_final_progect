import '../../../../core/imports/common_imports.dart';
class UserCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String iconAsset;
  final Color arrowColor;
  final Color borderColor;
  final VoidCallback onTap;

  const UserCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.arrowColor,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding:  EdgeInsets.symmetric(horizontal: 24.w),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.inputBackground,
            borderRadius: BorderRadius.circular(40.r),
            border: Border.all(
              color: borderColor.withValues(alpha:0.6),
              width: 2.5.w,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha:0.04),
                blurRadius: 16.r,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Positioned(
                      top: -5,
                      right: 20,
                      child: Image.asset(
                        iconAsset,
                        height: 100.h,
                        width: 100.w,
                        fit: BoxFit.contain,
                      ),
                    ),
                    AppSizes.h20,
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PrimaryText(
                            title,
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.black,
                              letterSpacing: -0.5,
                          ),
                          PrimaryText(
                            subtitle,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.black.withValues(alpha:0.7),
                              heightText: 1.2.h,

                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 68.w,
                      height: 68.h,
                      decoration: BoxDecoration(
                        color: arrowColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: arrowColor.withValues(alpha:0.3),
                            blurRadius: 10.r,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child:  Icon(
                        Icons.navigate_next_outlined,
                        color: AppColors.white,
                        size: 32,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}