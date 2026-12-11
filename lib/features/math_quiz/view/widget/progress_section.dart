import '../../../../core/imports/common_imports.dart';

class ProgressSection extends StatelessWidget {
  const ProgressSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: LinearPercentIndicator(
            lineHeight: 14.h,
            percent: 0.6,
            padding: EdgeInsets.zero,
            backgroundColor: AppColors.ghostWhite,
            progressColor: AppColors.orange10,
            barRadius: Radius.circular(12.r),
            animation: true,
            animationDuration: 1000,
            isRTL: true,
          ),
        ),
        SizedBox(width: 16.w),
        Text(
          '6/10',
          style: TextStyle(
            fontSize: 32.sp,
            fontWeight: FontWeight.w900,
            color: AppColors.orange10,
          ),
        ),
      ],
    );
  }
}
