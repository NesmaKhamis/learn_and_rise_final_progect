import '../../../../core/imports/common_imports.dart';
import '../../../../core/theme/app_spacing.dart';

class ChallengeCard extends StatelessWidget {
  final String title;
  final String description;
  final String points;
  final int starCount;
  final int earnedStars;
  final Color shadowColor;
  final VoidCallback? onTap;
  final bool isCompleted;
  final String actionLabel;
  final String statusLabel;

  const ChallengeCard({
    super.key,
    required this.title,
    this.description = '',
    required this.points,
    required this.starCount,
    this.earnedStars = 0,
    required this.shadowColor,
    this.onTap,
    this.isCompleted = false,
    this.actionLabel = 'ابدأ الآن',
    this.statusLabel = 'غير مكتمل',
  });

  @override
  Widget build(BuildContext context) {
    final Color subjectThemeColor =
        (shadowColor == AppColors.green5 || shadowColor == AppColors.green)
        ? AppColors.green
        : shadowColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22.r),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(
              color: subjectThemeColor.withValues(alpha: 0.3),
              width: 1.2.w,
            ),
            boxShadow: [
              BoxShadow(
                color: subjectThemeColor.withValues(alpha: 0.18),
                blurRadius: 12.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.elementSpacing,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PrimaryText(
                        title,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColors.black,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (description.isNotEmpty) ...[
                        SizedBox(height: 3.h),
                        PrimaryText(
                          description,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.gray5,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      SizedBox(height: 8.h),
                      // Scale down instead of overflowing on narrow cards.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Row(
                          children: List<Widget>.generate(starCount, (index) {
                            return Padding(
                              padding: EdgeInsets.only(left: 3.w),
                              child: Icon(
                                Icons.star_rounded,
                                color: index < earnedStars
                                    ? AppColors.yellow3
                                    : AppColors.ghostWhite4,
                                size: 19.sp,
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.elementSpacing),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ActionButton(
                      label: actionLabel,
                      isCompleted: isCompleted,
                      baseColor: subjectThemeColor,
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.stars_rounded,
                          color: AppColors.yellow3,
                          size: 17.sp,
                        ),
                        SizedBox(width: 3.w),
                        PrimaryText(
                          points,
                          color: AppColors.yellow3,
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w900,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final bool isCompleted;
  final Color baseColor;

  const _ActionButton({
    required this.label,
    required this.isCompleted,
    required this.baseColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isCompleted
              ? [AppColors.green5, AppColors.green]
              : [baseColor, baseColor.withValues(alpha: 0.7)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: (isCompleted ? AppColors.green : baseColor).withValues(
              alpha: 0.22,
            ),
            blurRadius: 4.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCompleted ? Icons.check_circle_outline : Icons.play_circle_fill,
            color: AppColors.white,
            size: 15.sp,
          ),
          SizedBox(width: 5.w),
          PrimaryText(
            label,
            color: AppColors.white,
            fontWeight: FontWeight.w900,
            fontSize: 13.sp,
          ),
        ],
      ),
    );
  }
}
