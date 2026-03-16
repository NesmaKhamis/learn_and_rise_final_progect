import '../../../../core/imports/common_imports.dart';

class ChallengeCard extends StatelessWidget {
  final String title;
  final String points;
  final Color shadowColor;

  const ChallengeCard({
    super.key,
    required this.title,
    required this.points,
    required this.shadowColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 13.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(45.r),
        border: Border.all(color:  AppColors.ghostWhite, width: 1.5.w),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.35),
            blurRadius: 15.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PrimaryText(
            title,
            fontSize: 15.sp,
            fontWeight: FontWeight.w900,
            color: AppColors.black,
          ),
           Spacer(),
           Column(
             children: [
               Container(
                 padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 10.h),
                 decoration: BoxDecoration(
                   color:  AppColors.yellow2,
                   borderRadius: BorderRadius.circular(25.r),
                 ),
                 child: PrimaryText(
                   'ابدأ التحدي',
                   color: AppColors.white,
                   fontWeight: FontWeight.w900,
                   fontSize: 15.sp,
                 ),
               ),
               AppSizes.h10,
               Row(
                 mainAxisAlignment: MainAxisAlignment.start,
                 children: [
                   Icon(Icons.star_rounded, color:  AppColors.yellow3, size: 28.sp),
                   AppSizes.h5,
                   PrimaryText(
                     points,
                     color:  AppColors.yellow3,
                     fontSize: 15.sp,
                     fontWeight: FontWeight.w900,
                   ),
                 ],
               ),
             ],
           )
        ],
      ),
    );
  }
}