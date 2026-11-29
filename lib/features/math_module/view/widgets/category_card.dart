import '../../../../core/imports/common_imports.dart';

class CategoryCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String imagePath;
  final VoidCallback? onTap;
  final bool isDisabled;
  final Color activeColor;

  const CategoryCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.imagePath,
    this.onTap,
    this.isDisabled = false,
    this.activeColor = AppColors.orange,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isDisabled ? null : onTap,
      borderRadius: BorderRadius.circular(30.r),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(30.r),
          boxShadow: [
            BoxShadow(
              color: activeColor.withValues(alpha: 0.25),
              blurRadius: 15.r,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            PrimaryText(
              title,
              fontSize: 16.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.gray,
            ),
            if (subtitle != null) ...[
              AppSizes.h2,
              PrimaryText(
                subtitle!,
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.gray5,
              ),
            ],
            AppSizes.h10,
          ],
        ),
      ),
    );
  }
}