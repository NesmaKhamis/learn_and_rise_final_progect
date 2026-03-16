import '../../../../core/imports/common_imports.dart';

class MathQuestionCard extends StatelessWidget {
  const MathQuestionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 40.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.orange10,
          width: 4.w,
        ),
        boxShadow: [
          BoxShadow(
            color:AppColors.orange10.withValues(alpha: 0.4),
            blurRadius: 1.r,
            spreadRadius: 1.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          '15 + 12 = ؟',
          style: TextStyle(
            fontSize: 40.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
            letterSpacing: -1,
          ),
        ),
      ),
    );
  }
}