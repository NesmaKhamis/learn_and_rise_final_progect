import '../../../../core/imports/common_imports.dart';
import 'package:percent_indicator/percent_indicator.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140.h,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        gradient: const LinearGradient(
          colors: [Color(0xFFFDB94B), Color(0xFFD48B16)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange3.withValues(alpha: 0.3),
            blurRadius: 15.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 20.w,
            top: 25.h,
            bottom: 25.h,
            left: 130.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تقدمك الإجمالي',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                PrimaryText(
                  '60% مكتمل',
                    color: AppColors.white,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,

                ),
                const Spacer(),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return LinearPercentIndicator(
                      padding: EdgeInsets.zero,
                      width: constraints.maxWidth,
                      lineHeight: 10.h,
                      percent: 0.6,
                      barRadius: Radius.circular(10.r),
                      backgroundColor: Colors.black.withValues(alpha: 0.1),
                      progressColor: AppColors.white,
                      animation: true,
                      animationDuration: 1000,
                      isRTL: true,
                    );
                  },
                ),
              ],
            ),
          ),
          Positioned(
            left: -5.w,
            bottom: 10.h,
            child: Image.asset(
              AppImagesConstants.kidsReading,
              height: 155.h,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}