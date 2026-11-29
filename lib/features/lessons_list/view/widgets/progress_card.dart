import '../../../../core/imports/common_imports.dart';
import '../../../../data/models/models.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    this.subject,
    this.totalLessons = 0,
  });

  final Subject? subject;
  final int totalLessons;

  // 🎯 دالة مخصصة لجلب اللون الرئيسي بناءً على المادة
  Color get _cardThemeColor {
    final String subjectId = subject?.id.toLowerCase() ?? '';

    if (subjectId.contains('math') || subjectId.contains('رياضيات')) {
      return AppColors.blue3;
    } else if (subjectId.contains('arabic') || subjectId.contains('عربي')) {
      return AppColors.green2;
    } else if (subjectId.contains('science') || subjectId.contains('علوم')) {
      return AppColors.yellow4;
    } else if (subjectId.contains('english') || subjectId.contains('إنجليزي') || subjectId.contains('انجليزي')) {
      return AppColors.brown1;
    }
    return AppColors.blue3; // اللون الافتراضي
  }

  @override
  Widget build(BuildContext context) {
    double progressPercent = 0.0;
    String percentText = '0% مكتمل';
    int completedCount = 0;

    final String subjectId = subject?.id.toLowerCase() ?? '';

    if (subjectId.contains('arabic')) {
      progressPercent = 0.50;
      percentText = '50% مكتمل';
      completedCount = (totalLessons * 0.5).floor();
    } else if (subjectId.contains('math')) {
      progressPercent = 0.60;
      percentText = '60% مكتمل';
      completedCount = (totalLessons * 0.6).floor();
    } else {
      progressPercent = 0.00;
      percentText = '0% مكتمل';
      completedCount = (totalLessons * 0.3).floor();
    }

    final Color mainColor = _cardThemeColor;

    return Container(
      height: 140.h,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        gradient: LinearGradient(
          colors: [
            mainColor,
            mainColor.withOpacity(0.85),
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        boxShadow: [
          BoxShadow(
            color: mainColor.withOpacity(0.35),
            blurRadius: 15.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 20.w,
            top: 25.h,
            left: 130.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تقدمك في ${subject?.title ?? 'المادة'}',
                  style: TextStyle(color: Colors.white, fontSize: 14.sp),
                ),
                SizedBox(height: 5.h),
                PrimaryText(
                  percentText,
                  color: AppColors.white,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                ),
                SizedBox(height: 5.h),
                Text(
                  '$completedCount من $totalLessons درس مكتمل',
                  style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                ),
                SizedBox(height: 12.h),
                // الشريط المتحرك
                LinearPercentIndicator(
                  padding: EdgeInsets.zero,
                  width: 170.w,
                  lineHeight: 10.h,
                  percent: progressPercent,
                  barRadius: Radius.circular(10.r),
                  backgroundColor: Colors.white.withOpacity(0.25),
                  progressColor: AppColors.white,
                  animation: true,
                  animationDuration: 1500,
                  animateFromLastPercent: true,
                  isRTL: true,
                ),
              ],
            ),
          ),
          Positioned(
            left: -5.w,
            bottom: 0,
            child: Image.asset(
              subjectId.contains('math')
                  ? AppImagesConstants.grade2
                  : AppImagesConstants.kidsReading,
              height: 150.h,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}