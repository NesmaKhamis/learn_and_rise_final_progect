import '../../../../core/imports/common_imports.dart';

class CategoryCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String imagePath;

  const CategoryCard({super.key,
    required this.title,
    this.subtitle,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(35.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withValues(alpha: 0.3),
            blurRadius: 25.r,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Padding(
              padding: EdgeInsets.fromLTRB(15.w, 20.h, 15.w, 0),
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              PrimaryText(
                title,
                fontSize: 18.sp,
                fontWeight: FontWeight.w900,
                color: AppColors.gray,
              ),
              if (subtitle != null) ...[
                AppSizes.h2,
                PrimaryText(
                  subtitle!,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.gray5,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}