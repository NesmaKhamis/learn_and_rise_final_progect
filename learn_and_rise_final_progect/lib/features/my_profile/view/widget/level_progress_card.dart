
import '../../../../core/imports/common_imports.dart';

class LevelProgressCard extends StatelessWidget {
  final double progress;
  final String pointsText;

  const LevelProgressCard({
    super.key,
    required this.progress,
    required this.pointsText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15.r,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PrimaryText(
                "تقدم المستوى",
                fontSize: 20.sp,
                fontWeight: FontWeight.w900,
                color: AppColors.orange8,
              ),
              PrimaryText(
                pointsText,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.gray2,
              ),

            ],
          ),
          SizedBox(height: 20.h),

          LinearPercentIndicator(
            lineHeight: 22.h,
            percent: progress,
            animation: true,
            animationDuration: 1000,
            isRTL: true,
            backgroundColor: const Color(0xFFF2F2F2),
            progressColor: AppColors.orange8,
            barRadius: Radius.circular(15.r),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}