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
      padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 10.w),
      height: 160.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(35.r),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLeadingIcon(),
          AppSizes.h10,
          PrimaryText(
            title,
            fontSize: 18.sp,
            fontWeight: FontWeight.w900,
            color: AppColors.black,
          ),
          AppSizes.h2,
          PrimaryText(
            subtitle,
            fontSize: 12.sp,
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
        width: 60.w,
        height: 60.w,
        fit: BoxFit.contain,
      );
    } else {
      return Container(
        width: 55.w,
        height: 55.w,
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
            size: 35.sp,
          ),
        ),
      );
    }
  }
}