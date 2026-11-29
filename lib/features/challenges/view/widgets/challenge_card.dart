import '../../../../core/imports/common_imports.dart';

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
    final Color subjectThemeColor = (shadowColor == AppColors.green5 || shadowColor == AppColors.green)
        ? AppColors.green
        : shadowColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28.r),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(28.r),
            border: Border.all(
              color: subjectThemeColor.withValues(alpha: 0.3),
              width: 1.5.w,
            ),
            boxShadow: [
              BoxShadow(
                color: subjectThemeColor.withValues(alpha: 0.22),
                blurRadius: 18.r,
                offset: Offset(0, 8.h),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PrimaryText(
                        title,
                        fontSize: 16.5.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColors.black,
                      ),
                      if (description.isNotEmpty) ...[
                        SizedBox(height: 4.h),
                        PrimaryText(
                          description,
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.gray5,
                        ),
                      ],
                      SizedBox(height: 12.h),
                      Row(
                        children: List<Widget>.generate(starCount, (index) {
                          return Padding(
                            padding: EdgeInsets.only(left: 4.w),
                            child: Icon(
                              Icons.star_rounded,
                              color: index < earnedStars
                                  ? AppColors.yellow3
                                  : AppColors.ghostWhite4,
                              size: 25.sp,
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _ActionButton(
                      label: actionLabel,
                      isCompleted: isCompleted,
                      baseColor: subjectThemeColor,
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.stars_rounded,
                          color: AppColors.yellow3,
                          size: 21.sp,
                        ),
                        SizedBox(width: 4.w),
                        PrimaryText(
                          points,
                          color: AppColors.yellow3,
                          fontSize: 15.5.sp,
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
    required this.baseColor
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isCompleted
              ? [AppColors.green5, AppColors.green]
              : [baseColor, baseColor.withValues(alpha: 0.7)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: (isCompleted ? AppColors.green : baseColor).withValues(alpha: 0.3),
            blurRadius: 6.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCompleted ? Icons.check_circle_outline : Icons.play_circle_fill,
            color: AppColors.white,
            size: 18.sp,
          ),
          SizedBox(width: 6.w),
          PrimaryText(
            label,
            color: AppColors.white,
            fontWeight: FontWeight.w900,
            fontSize: 15.sp,
          ),
        ],
      ),
    );
  }
}