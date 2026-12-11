import 'package:percent_indicator/circular_percent_indicator.dart';

import '../../../../core/imports/common_imports.dart';

class TimerWidget extends StatelessWidget {
  const TimerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return CircularPercentIndicator(
      radius: 80.r,
      lineWidth: 12.w,
      percent: 0.45,

      center: Text(
        '46 ثانية',
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontSize: 26.sp,
          fontWeight: FontWeight.w900,
          color: AppColors.black,
        ),
      ),
      circularStrokeCap: CircularStrokeCap.round,
      backgroundColor: AppColors.ghostWhite,
      progressColor: AppColors.orange10,
      animation: true,
      animateFromLastPercent: true,
      reverse: true,
    );
  }
}
