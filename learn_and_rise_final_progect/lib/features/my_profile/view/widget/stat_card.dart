import '../../../../core/imports/common_imports.dart';

class StatCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isMedal;

  const StatCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isMedal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 10.w),
      height: 200.w,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(45.r),
        boxShadow: [
          BoxShadow(
            color: isMedal
                ? AppColors.blue
                : AppColors.bink,
            blurRadius: 20.r,
            offset: const Offset(3, 12),
            spreadRadius: -3,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLeadingIcon(),
          AppSizes.h15,
          PrimaryText(
            title,
            fontSize: 20.sp,
            fontWeight: FontWeight.w900,
            color: AppColors.black,
          ),
          AppSizes.h5,
          PrimaryText(
            subtitle,
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.gray2,
          ),
        ],
      ),
    );
  }

  Widget _buildLeadingIcon() {
    if (isMedal) {
      return Image.asset(
        AppImagesConstants.medal,
        width: 80.w,
        height: 80.w,
        fit: BoxFit.contain,
      );
    } else {
      return Container(
        width: 70.w,
        height: 70.w,
        decoration: BoxDecoration(
          color: AppColors.orange8,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.orange8.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Center(
          child: Icon(
            Icons.star_rounded,
            color: AppColors.white,
            size: 45.sp,
          ),
        ),
      );
    }
  }
}
