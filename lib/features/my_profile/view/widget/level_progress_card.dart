import '../../../../core/imports/common_imports.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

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
      padding: const EdgeInsets.all(AppSpacing.cardSpacing),
      decoration: BoxDecoration(
        color: ChildColors.cardWhite,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: ChildColors.primaryOrange.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'تقدم المستوى',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: ChildColors.textDark,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  pointsText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: ChildColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.cardSpacing.h),
          LinearPercentIndicator(
            lineHeight: 20.h,
            percent: progress.clamp(0.0, 1.0),
            animation: true,
            animationDuration: 900,
            isRTL: true,
            backgroundColor: ChildColors.divider,
            progressColor: ChildColors.primaryOrange,
            barRadius: Radius.circular(AppSpacing.radiusPill.r),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}
